import 'package:brain_crown/data/account/accounts.dart';
import 'package:brain_crown/data/account/copy_code.dart';
import 'package:brain_crown/data/account/sync.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/ask_if_sure.dart';
import 'package:brain_crown/widgets/busy.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/google_button.dart';
import 'package:brain_crown/widgets/simple_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Tells the player at the bottom of the screen what went wrong.
void tellProblem(BuildContext context, AccountProblem problem) {
  if (problem == AccountProblem.strangeCopy) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        // Long enough to take a picture of the code.
        duration: Duration(seconds: 20),
        content: _StrangeCopy(),
      ),
    );
  } else {
    _tell(context, _describeProblem(problem));
  }
}

String _describeProblem(AccountProblem problem) => switch (problem) {
  AccountProblem.offline => say(
    'This needs the internet. Try again when you are online.',
    'يحتاج هذا إلى الإنترنت. حاول مجددًا عندما تكون متصلًا.',
  ),
  AccountProblem.oldGame => _oldGame,
  AccountProblem.otherAccount => say(
    'The progress on this phone belongs to another account. Use that '
        'one, or erase your data in Settings first.',
    'التقدّم على هذا الهاتف يخص حسابًا آخر. استخدم ذلك الحساب، '
        'أو امسح بياناتك من الإعدادات أولًا.',
  ),
  AccountProblem.noGoogle => say(
    'This phone can’t sign in with Google. The game works without an '
        'account too.',
    'لا يستطيع هذا الهاتف تسجيل الدخول عبر Google. '
        'تعمل اللعبة بلا حساب أيضًا.',
  ),
  AccountProblem.strangeCopy => _strangeCopy,
  AccountProblem.unknown => say(
    'That didn’t work. Please try again later.',
    'لم ينجح ذلك. حاول مجددًا لاحقًا.',
  ),
};

String get _strangeCopy => say(
  'Google doesn’t know this copy of the game yet, so you can’t sign in. '
      'Your progress is safe on this phone.',
  'لا تعرف Google هذه النسخة من اللعبة بعد، لذلك لا يمكنك تسجيل الدخول. '
      'تقدّمك محفوظ على هذا الهاتف.',
);

/// Shows the code that has to be added to Firebase.
class _StrangeCopy extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final code = ref.watch(copyCodeProvider).value;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(_strangeCopy),
        if (code != null) Text(code, textDirection: TextDirection.ltr),
      ],
    );
  }
}

/// Tells the player that nobody is signed in after they closed Google's page.
void tellNotSignedIn(BuildContext context) => _tell(
  context,
  say(
    'You are not signed in. Google’s page closed before it was done.',
    'لم تسجّل الدخول. أُغلقت صفحة Google قبل أن تنتهي.',
  ),
);

/// Tells the player that the sign-in worked.
void tellSignedIn(BuildContext context, SyncState sync) => _tell(
  context,
  sync.problem == null
      ? say(
          'You are signed in. Your progress is in your account now.',
          'سجّلت الدخول. تقدّمك محفوظ في حسابك الآن.',
        )
      : say('You are signed in.', 'سجّلت الدخول.'),
);

/// Signs in, and shows that it is running. Returns false if the player changed
/// their mind.
Future<bool> signInWithGoogle(WidgetRef ref) => ref
    .read(busyProvider.notifier)
    .during(
      say('Signing in…', 'نسجّل دخولك…'),
      ref.read(syncProvider.notifier).signIn,
    );

String get _oldGame => say(
  'A newer version of the game saved your progress. Update the game to go '
      'on with it here.',
  'حفظت نسخة أحدث من اللعبة تقدّمك. حدّث اللعبة لتتابع به هنا.',
);

void _tell(BuildContext context, String words) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(words)));

/// Where the player signs in and out, and deletes the account.
class AccountScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  SyncKeeper get _keeper => ref.read(syncProvider.notifier);

  /// Shows [words] while [action] runs. It returns what to tell the player
  /// then, or null.
  Future<void> _run(String words, Future<String?> Function() action) async {
    try {
      final news = await ref.read(busyProvider.notifier).during(words, action);
      if (news != null && mounted) _tell(context, news);
    } on AccountProblem catch (problem) {
      if (mounted) tellProblem(context, problem);
    }
  }

  Future<void> _signIn() async {
    try {
      final isIn = await signInWithGoogle(ref);
      if (!mounted) return;
      if (isIn) {
        tellSignedIn(context, ref.read(syncProvider));
      } else {
        tellNotSignedIn(context);
      }
    } on AccountProblem catch (problem) {
      if (mounted) tellProblem(context, problem);
    }
  }

  Future<void> _save() => _run(_saving, () async {
    await _keeper.sync();
    // The card on the page explains a problem.
    return mounted && ref.read(syncProvider).problem == null ? _saved : null;
  });

  Future<void> _signOut() async {
    final isSure = await askIfSure(
      context,
      title: say('Sign out?', 'تسجيل الخروج؟'),
      warning: say(
        'Your progress stays safe in your account. This phone starts again '
            'as a new player until you sign in.',
        'يبقى تقدّمك محفوظًا في حسابك. يبدأ هذا الهاتف من جديد كلاعب '
            'جديد إلى أن تسجّل الدخول.',
      ),
      no: say('Stay signed in', 'البقاء مسجّلًا'),
      yes: say('Sign out', 'تسجيل الخروج'),
    );
    if (!isSure) return;
    await _run(say('Signing out…', 'نسجّل خروجك…'), () async {
      await _keeper.signOut();
      return say('You are signed out.', 'سجّلت الخروج.');
    });
  }

  Future<void> _delete() async {
    final isSure = await askIfSure(
      context,
      title: say('Delete your account?', 'حذف حسابك؟'),
      warning: say(
        'Your account and the progress in it will be gone for good. The '
            'progress on this phone stays. Google asks you to pick your '
            'account once more.',
        'سيزول حسابك والتقدّم المحفوظ فيه نهائيًا. يبقى التقدّم على هذا '
            'الهاتف. سيطلب منك Google اختيار حسابك مرة أخرى.',
      ),
      no: say('Keep my account', 'أبقِ حسابي'),
      yes: say('Delete', 'احذف'),
    );
    if (!isSure) return;
    await _run(
      say('Deleting your account…', 'نحذف حسابك…'),
      () async => await _keeper.deleteAccount()
          ? say('Your account is deleted.', 'حُذف حسابك.')
          : say('Nothing was deleted.', 'لم يُحذف شيء.'),
    );
  }

  String get _saving => say('Saving…', 'نحفظ…');

  String get _saved => say('Your progress is saved.', 'تقدّمك محفوظ.');

  String _describe(SyncState sync) {
    if (sync.isBusy) return _saving;
    return switch (sync.problem) {
      null when sync.savedAt != null => _saved,
      null => say('Not saved yet.', 'لم يُحفظ بعد.'),
      AccountProblem.offline => say(
        'You are offline. Your progress is safe on this phone and goes to '
            'your account later.',
        'أنت غير متصل. تقدّمك محفوظ على هذا الهاتف وسينتقل إلى حسابك '
            'لاحقًا.',
      ),
      AccountProblem.oldGame => _oldGame,
      _ => say(
        'Saving didn’t work. The game tries again by itself.',
        'لم ينجح الحفظ. ستحاول اللعبة مجددًا بنفسها.',
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sync = ref.watch(syncProvider);
    final quiet = text.bodyMedium!.copyWith(color: Palette.quietText);
    return SimplePage(
      title: say('Account', 'الحساب'),
      spacing: 16,
      children: [
        if (sync.account case final account?) ...[
          InfoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Text(account.email, style: text.titleMedium),
                Row(
                  spacing: 10,
                  children: [
                    if (sync.isBusy) const Spinner(size: 18),
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(_describe(sync), style: quiet),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            say(
              'Sign in with the same Google account on another phone to go on '
                  'there.',
              'سجّل الدخول بحساب Google نفسه على هاتف آخر لتتابع هناك.',
            ),
            style: quiet,
          ),
          BigButton(label: say('Save now', 'احفظ الآن'), onPressed: _save),
          BigButton.quiet(
            label: say('Sign out', 'تسجيل الخروج'),
            onPressed: _signOut,
          ),
          TextButton(
            onPressed: _delete,
            child: Text(
              say('Delete account', 'حذف الحساب'),
              style: text.bodyLarge!.copyWith(color: Palette.wrong),
            ),
          ),
        ] else ...[
          Text(
            say(
              'Keep your brain, streak and medals safe, and go on with them on '
                  'another phone.',
              'احفظ عقلك وأيامك المتتالية وميدالياتك، وتابع بها على هاتف آخر.',
            ),
            style: text.bodyLarge,
          ),
          GoogleButton(onPressed: _signIn),
          Text(
            say(
              'The game also works without an account. With one, we keep your '
                  'name, email address and progress. Your settings stay on '
                  'this phone.',
              'تعمل اللعبة بلا حساب أيضًا. مع الحساب نحفظ اسمك وبريدك '
                  'الإلكتروني وتقدّمك. تبقى إعداداتك على هذا الهاتف.',
            ),
            style: quiet,
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => context.go('/settings/privacy'),
              child: Text(
                say('Privacy policy', 'سياسة الخصوصية'),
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
