import 'package:brain_crown/data/account/accounts.dart';
import 'package:brain_crown/data/account/sync.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/coach.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/account_screen.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/google_button.dart';
import 'package:brain_crown/widgets/name_field.dart';
import 'package:brain_crown/widgets/page_body.dart';
import 'package:brain_crown/widgets/professor_says.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The last welcome page. The professor asks a new player for a name, or takes
/// it from their Google account.
class NameScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends ConsumerState<NameScreen> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Goes home with the typed name, or without one if there is none.
  void _finish() {
    if (_name.text.trim().isNotEmpty) {
      ref.read(progressProvider.notifier).rename(_name.text);
    }
    final settings = ref.read(settingsProvider);
    ref
        .read(settingsProvider.notifier)
        .change(settings.copyWith(isWelcomed: true));
    context.go('/');
  }

  Future<void> _signIn() async {
    FocusScope.of(context).unfocus();
    try {
      final isIn = await signInWithGoogle(ref);
      if (!mounted) return;
      if (!isIn) return tellNotSignedIn(context);
      tellSignedIn(context, ref.read(syncProvider));
      _finish();
    } on AccountProblem catch (problem) {
      if (mounted) tellProblem(context, problem);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final hasAccounts = ref.watch(accountsProvider) != null;
    return PageBody(
      children: [
        const PageGap(),
        ProfessorSays(
          mood: Mood.happy,
          child: Text(
            say('What should I call you?', 'بماذا أناديك؟'),
            textAlign: TextAlign.center,
            style: text.titleLarge!.copyWith(color: Palette.ink),
          ),
        ),
        const PageGap(),
        NameField(controller: _name, onDone: _finish),
        const SizedBox(height: 16),
        ListenableBuilder(
          listenable: _name,
          builder: (context, _) => BigButton(
            label: _name.text.trim().isEmpty
                ? say('Go on without a name', 'المتابعة بلا اسم')
                : say('That’s me', 'هذا أنا'),
            onPressed: _finish,
          ),
        ),
        if (hasAccounts) ...[
          const SizedBox(height: 28),
          Text(
            say(
              'Or sign in. That takes your name from Google and keeps your '
                  'progress safe.',
              'أو سجّل الدخول. نأخذ اسمك من Google ويبقى تقدّمك محفوظًا.',
            ),
            textAlign: TextAlign.center,
            style: text.bodyMedium!.copyWith(color: Palette.quietText),
          ),
          const SizedBox(height: 12),
          GoogleButton(onPressed: _signIn),
        ],
        const PageGap(),
      ],
    );
  }
}
