import 'dart:async';

import 'package:brain_crown/data/account/accounts.dart';

/// What Google and the database hold in the tests. Several phones can use it.
class FakeCloud {
  /// The id of the account for each address.
  final Map<String, String> ids = {};

  /// The save of each account id.
  final Map<String, OnlineSave> saves = {};
  int _count = 0;

  /// How often a phone wrote a save.
  int writes = 0;

  String _idOf(String email) => ids[email] ??= 'player-${++_count}';
}

/// One phone that uses the [cloud].
class FakeAccounts implements Accounts {
  new(this.cloud, {this.pick = 'ada@example.com', this.name});

  final FakeCloud cloud;

  /// The Google account the player picks, or null if they close the page.
  String? pick;

  /// The given name in the Google account.
  final String? name;

  bool isOffline = false;

  /// Whether Google refuses this copy of the game.
  bool isStrange = false;

  /// How long Google and the database need.
  Duration delay = Duration.zero;

  /// Writes the next save, but loses the connection before the answer.
  bool losesAnswer = false;

  /// Runs while a save is on its way.
  void Function()? meanwhile;

  Account? _account;
  final _changes = StreamController<Account?>.broadcast();

  @override
  Stream<Account?> get changes async* {
    yield _account;
    yield* _changes.stream;
  }

  void _set(Account? account) {
    _account = account;
    _changes.add(account);
  }

  Future<void> _needInternet() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (isOffline) throw AccountProblem.offline;
  }

  @override
  Future<Account?> signIn() async {
    await _needInternet();
    final email = pick;
    if (isStrange) throw AccountProblem.strangeCopy;
    if (email == null) return null;
    _set(Account(id: cloud._idOf(email), email: email, name: name));
    return _account;
  }

  @override
  Future<void> signOut() async => _set(null);

  @override
  Future<bool> stillExists() async {
    await _needInternet();
    if (!cloud.ids.containsValue(_account?.id)) _set(null);
    return _account != null;
  }

  @override
  Future<bool> delete() async {
    await _needInternet();
    if (pick == null) return false;
    cloud.saves.remove(_account!.id);
    cloud.ids.remove(_account!.email);
    _set(null);
    return true;
  }

  @override
  Future<void> changeSave(
    Account account,
    Future<OnlineSave?> Function(OnlineSave? save) change,
  ) async {
    await _needInternet();
    final next = await change(cloud.saves[account.id]);
    meanwhile?.call();
    meanwhile = null;
    if (next != null) {
      cloud.saves[account.id] = next;
      cloud.writes++;
    }
    if (losesAnswer) {
      losesAnswer = false;
      throw AccountProblem.offline;
    }
  }
}
