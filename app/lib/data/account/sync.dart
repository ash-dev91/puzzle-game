import 'dart:async';
import 'dart:math';

import 'package:brain_crown/data/account/accounts.dart';
import 'package:brain_crown/data/account/merge.dart';
import 'package:brain_crown/data/account/progress_text.dart';
import 'package:brain_crown/data/account/sync_memory.dart';
import 'package:brain_crown/data/database.dart';
import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

/// What the player sees of their account.
@immutable
class SyncState {
  const new({this.account, this.isBusy = false, this.savedAt, this.problem});

  /// Who is signed in, or null.
  final Account? account;

  /// Whether the phone and the account are being put together now.
  final bool isBusy;

  /// When that last worked, since the game was opened.
  final DateTime? savedAt;

  /// Why it didn't work the last time.
  final AccountProblem? problem;
}

/// Whether a game is on screen. Progress from the account must not change
/// under it.
final isPlayingProvider = Provider<bool Function()>(
  (ref) =>
      () => false,
);

final syncProvider = NotifierProvider<SyncKeeper, SyncState>(SyncKeeper.new);

/// Keeps the progress on this phone and in the account the same.
class SyncKeeper extends Notifier<SyncState> {
  static final _log = Logger('Sync');

  /// Several changes in a row go out together.
  static const _pause = Duration(seconds: 5);

  Timer? _timer;

  /// Whether something waits until no game is on screen.
  bool _isWaiting = false;

  /// Actions run one after another.
  Future<void> _last = Future.value();

  Accounts get _accounts => ref.read(accountsProvider)!;
  AppDatabase get _database => ref.read(databaseProvider);
  ProgressKeeper get _keeper => ref.read(progressProvider.notifier);

  @override
  SyncState build() {
    final accounts = ref.watch(accountsProvider);
    if (accounts == null) return const SyncState();
    final changes = accounts.changes.listen(
      _meet,
      onError: (Object error) => _log.warning('No accounts now', error),
    );
    ref
      ..onDispose(changes.cancel)
      ..onDispose(() => _timer?.cancel())
      ..listen(progressProvider, (_, _) => _syncSoon());
    return const SyncState();
  }

  /// Notes who is signed in, also after Firebase itself signed them out.
  void _meet(Account? account) {
    if (account?.id == state.account?.id) return;
    state = SyncState(account: account);
    if (account != null) unawaited(sync());
  }

  void _syncSoon() {
    if (state.account == null) return;
    _timer?.cancel();
    _timer = Timer(_pause, () {
      if (ref.read(isPlayingProvider)()) {
        _isWaiting = true;
      } else {
        unawaited(sync());
      }
    });
  }

  /// Goes on after a game with what had to wait for it.
  void resume() {
    if (_isWaiting && !ref.read(isPlayingProvider)()) unawaited(sync());
  }

  /// Puts the phone and the account together. Problems end up in the state.
  Future<void> sync() async {
    if (state.account == null) return;
    try {
      await _oneByOne(_sync);
    } on AccountProblem {
      // The state has it.
    }
  }

  /// Signs in and moves the progress of this phone into the account. Returns
  /// false if the player changed their mind.
  Future<bool> signIn() => _oneByOne(() async {
    final account = await _accounts.signIn();
    if (account == null) return false;
    final memory = await _database.loadSync();
    if (memory != null && memory.account != account.id) {
      if (memory.email != account.email) {
        await _accounts.signOut();
        state = const SyncState();
        throw AccountProblem.otherAccount;
      }
      await _database.saveSync(null);
    }
    state = SyncState(account: account);
    // The player is signed in, even if the internet is gone by now.
    try {
      await _sync();
    } on AccountProblem {
      // The state has it.
    }
    // A name that the player typed or once chose stays.
    if (account.name case final name?
        when ref.read(progressProvider).name == null) {
      _keeper.rename(name);
    }
    return true;
  });

  /// Saves everything in the account one last time. Then the phone starts
  /// again, so that somebody else can use it.
  Future<void> signOut() => _oneByOne(() async {
    await _sync();
    await _accounts.signOut();
    state = const SyncState();
    await _keeper.startAgain();
  });

  /// Deletes the account. The progress stays on this phone. Returns false if
  /// the player changed their mind.
  Future<bool> deleteAccount() => _oneByOne(() async {
    if (!await _accounts.delete()) return false;
    state = const SyncState();
    await _database.saveSync(null);
    return true;
  });

  /// Erases everything on this phone and in the account. Other phones follow
  /// when they meet the account the next time.
  Future<void> eraseAll() => _oneByOne(() async {
    final account = state.account;
    SyncMemory? memory;
    if (account != null) {
      final progress = ProgressText.write(Progress.fresh());
      final save = _saveOf(progress, id: _newId());
      await _accounts.changeSave(account, (_) async => save);
      memory = SyncMemory(
        account: account.id,
        email: account.email,
        saveId: save.id,
        base: progress,
      );
    }
    await _keeper.eraseAll();
    if (memory != null) await _database.saveSync(memory);
  });

  Future<T> _oneByOne<T>(Future<T> Function() action) {
    final result = _last.then((_) => action());
    _last = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<void> _sync() async {
    final account = state.account;
    if (account == null) return;
    _timer?.cancel();
    state = SyncState(
      account: account,
      isBusy: true,
      savedAt: state.savedAt,
      problem: state.problem,
    );
    try {
      await _exchange(account);
      if (state.account?.id != account.id) return;
      state = SyncState(account: account, savedAt: ref.read(clockProvider)());
    } on AccountProblem catch (problem) {
      if (state.account?.id == account.id) {
        state = SyncState(
          account: account,
          savedAt: state.savedAt,
          problem: problem,
        );
      }
      rethrow;
    }
  }

  Future<void> _exchange(Account account) async {
    final memory =
        await _database.loadSync() ??
        SyncMemory(account: account.id, email: account.email);
    if (memory.account != account.id) throw AccountProblem.otherAccount;
    final from = ProgressText.write(ref.read(progressProvider));

    late OnlineSave met;
    late bool isErased;
    var isGone = false;
    AccountProblem? problem;
    await _accounts.changeSave(account, (online) async {
      problem = null;
      isErased = false;
      if (online == null) {
        met = _saveOf(from, id: memory.saveId ?? _newId());
        // A save that is gone means that another phone deleted the account.
        if (memory.saveId != null && !await _accounts.stillExists()) {
          isGone = true;
          problem = AccountProblem.unknown;
          return null;
        }
      } else if (online.version > ProgressText.version) {
        problem = AccountProblem.oldGame;
        return null;
      } else if (memory.saveId != null && memory.saveId != online.id) {
        isErased = true;
        met = online;
        return null;
      } else {
        final hasArrived = memory.sent == online.progress;
        final base = hasArrived ? memory.sentFrom : memory.base;
        final merged = mergeProgress(
          base: base == null ? null : ProgressText.read(base),
          local: ProgressText.read(from),
          online: ProgressText.read(online.progress),
        );
        met = _saveOf(ProgressText.write(merged), id: online.id);
        if (met.progress == online.progress) return null;
      }
      await _database.saveSync(
        SyncMemory(
          account: account.id,
          email: account.email,
          saveId: memory.saveId,
          base: memory.base,
          sentFrom: from,
          sent: met.progress,
        ),
      );
      return met;
    });
    if (problem case final problem?) {
      if (isGone) await _database.saveSync(null);
      throw problem;
    }
    await _takeOver(account, met, from: from, isErased: isErased);
  }

  /// Brings what [met] holds to this phone, together with what was played
  /// meanwhile.
  Future<void> _takeOver(
    Account account,
    OnlineSave met, {
    required String from,
    required bool isErased,
  }) async {
    final now = ref.read(progressProvider);
    final nowText = ProgressText.write(now);
    final hasNews = isErased || met.progress != nowText;
    if (hasNews && ref.read(isPlayingProvider)()) {
      _isWaiting = true;
      return;
    }
    _isWaiting = false;
    final memory = SyncMemory(
      account: account.id,
      email: account.email,
      saveId: met.id,
      base: met.progress,
    );
    if (!hasNews) {
      await _database.saveSync(memory);
      return;
    }
    final online = ProgressText.read(met.progress);
    if (isErased) {
      await _keeper.startAgain();
      await _keeper.takeOver(online, memory);
      return;
    }
    await _keeper.takeOver(
      mergeProgress(base: ProgressText.read(from), local: now, online: online),
      memory,
    );
  }

  static OnlineSave _saveOf(String progress, {required String id}) =>
      OnlineSave(id: id, version: ProgressText.version, progress: progress);

  static String _newId() {
    final random = Random.secure();
    return [
      for (var i = 0; i < 4; i++)
        random.nextInt(1 << 32).toRadixString(16).padLeft(8, '0'),
    ].join();
  }
}
