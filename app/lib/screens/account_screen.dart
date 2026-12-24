import 'package:brain_crown/data/account/accounts.dart';
import 'package:brain_crown/data/account/sync.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/ask_if_sure.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/google_button.dart';
import 'package:brain_crown/widgets/simple_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Tells the player at the bottom of the screen what went wrong.
void tellProblem(BuildContext context, AccountProblem problem) =>
    _tell(context, switch (problem) {
      AccountProblem.offline =>
        'This needs the internet. Try again when you are online.',
      AccountProblem.oldGame => _oldGame,
      AccountProblem.otherAccount =>
        'The progress on this phone belongs to another account. Use that one, '
            'or erase your data in Settings first.',
      AccountProblem.noGoogle =>
        'This phone can’t sign in with Google. The game works without an '
            'account too.',
      AccountProblem.unknown => 'That didn’t work. Please try again later.',
    });

const _oldGame =
    'A newer version of the game saved your progress. Update the game to go '
    'on with it here.';

void _tell(BuildContext context, String words) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(words)));

/// Where the player signs in and out, and deletes the account.
class AccountScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  bool _isBusy = false;

  SyncKeeper get _keeper => ref.read(syncProvider.notifier);

  /// Runs [action] unless another one still runs. It returns what to tell the
  /// player, or null.
  Future<void> _run(Future<String?> Function() action) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    try {
      final words = await action();
      if (words != null && mounted) _tell(context, words);
    } on AccountProblem catch (problem) {
      if (mounted) tellProblem(context, problem);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _signIn() => _run(
    () async => await _keeper.signIn() && ref.read(syncProvider).problem == null
        ? 'Your progress is in your account now.'
        : null,
  );

  Future<void> _signOut() async {
    final isSure = await askIfSure(
      context,
      title: 'Sign out?',
      warning:
          'Your progress stays safe in your account. This phone starts again '
          'as a new player until you sign in.',
      no: 'Stay signed in',
      yes: 'Sign out',
    );
    if (!isSure) return;
    await _run(() async {
      await _keeper.signOut();
      return 'You are signed out.';
    });
  }

  Future<void> _delete() async {
    final isSure = await askIfSure(
      context,
      title: 'Delete your account?',
      warning:
          'Your account and the progress in it will be gone for good. The '
          'progress on this phone stays. Google asks you to pick your account '
          'once more.',
      no: 'Keep my account',
      yes: 'Delete',
    );
    if (!isSure) return;
    await _run(
      () async =>
          await _keeper.deleteAccount() ? 'Your account is deleted.' : null,
    );
  }

  String _describe(SyncState sync) {
    if (sync.isBusy) return 'Saving…';
    return switch (sync.problem) {
      null when sync.savedAt != null => 'Your progress is saved.',
      null => 'Not saved yet.',
      AccountProblem.offline =>
        'You are offline. Your progress is safe on this phone and goes to '
            'your account later.',
      AccountProblem.oldGame => _oldGame,
      _ => 'Saving didn’t work. The game tries again by itself.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sync = ref.watch(syncProvider);
    final quiet = text.bodyMedium!.copyWith(color: Palette.quietText);
    return SimplePage(
      title: 'Account',
      spacing: 16,
      children: [
        if (sync.account case final account?) ...[
          InfoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Text(account.email, style: text.titleMedium),
                Semantics(
                  liveRegion: true,
                  child: Text(_describe(sync), style: quiet),
                ),
              ],
            ),
          ),
          Text(
            'Sign in with the same Google account on another phone to go on '
            'there.',
            style: quiet,
          ),
          BigButton(label: 'Save now', onPressed: _keeper.sync),
          BigButton.quiet(label: 'Sign out', onPressed: _signOut),
          TextButton(
            onPressed: _delete,
            child: Text(
              'Delete account',
              style: text.bodyLarge!.copyWith(color: Palette.wrong),
            ),
          ),
        ] else ...[
          Text(
            'Keep your brain, streak and medals safe, and go on with them on '
            'another phone.',
            style: text.bodyLarge,
          ),
          GoogleButton(onPressed: _isBusy ? null : _signIn),
          Text(
            'The game also works without an account. With one, we keep your '
            'name, email address and progress. Your settings stay on this '
            'phone.',
            style: quiet,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => context.go('/settings/privacy'),
              child: Text(
                'Privacy policy',
                style: text.bodyLarge!.copyWith(
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
