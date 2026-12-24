import 'package:brain_crown/data/account/accounts.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/brain_view.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/welcome_game.dart';
import 'package:brain_crown/screens/game_screen.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/page_body.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Three short pages for a new player.
class WelcomeScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

/// One page. The brain on it shows what the words say.
typedef _Page = ({
  String title,
  String words,
  Map<Area, double> light,
  Map<Area, int>? percents,
  Area? crown,
});

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  static final List<_Page> _pages = [
    (
      title: 'Twelve brain puzzles',
      words:
          'For logic, calculation, memory and visual. A new test every day, '
          'in about 3 minutes.',
      light: {for (final area in Area.values) area: 0.75},
      percents: null,
      crown: null,
    ),
    (
      title: 'Find your strongest area',
      words:
          'After each test you see your brain, and the crown lands on your '
          'best area.',
      light: lightOf(_example, Area.memory),
      percents: _example,
      crown: Area.memory,
    ),
    (
      title: 'Light up your brain',
      words:
          'It starts dark. Every test and practice adds colour, from '
          'Junior to Master to Genius.',
      light: const {
        Area.logic: 0.6,
        Area.calculation: 0.35,
        Area.memory: 0.15,
        Area.visual: 0.45,
      },
      percents: null,
      crown: null,
    ),
  ];

  static const Map<Area, int> _example = {
    Area.logic: 74,
    Area.calculation: 68,
    Area.memory: 91,
    Area.visual: 80,
  };

  int _place = 0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final page = _pages[_place];
    final isLast = _place == _pages.length - 1;
    return PopScope(
      canPop: _place == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _place--);
      },
      child: PageBody(
        children: [
          Row(
            children: [
              // Players with a new phone want their brain back first.
              if (ref.watch(accountsProvider) != null)
                TextButton(
                  onPressed: () =>
                      _finishWelcome(context, ref, then: '/settings/account'),
                  child: Text(
                    'Sign in',
                    style: text.bodyLarge!.copyWith(color: Palette.quietText),
                  ),
                ),
              const Spacer(),
              TextButton(
                onPressed: () => _finishWelcome(context, ref),
                child: Text(
                  'Skip',
                  style: text.bodyLarge!.copyWith(color: Palette.quietText),
                ),
              ),
            ],
          ),
          const PageGap(),
          LightGlide(
            light: page.light,
            wait: 0,
            builder: (context, light) => Glide(
              key: ValueKey(_place),
              from: 0,
              value: 1,
              duration: const Duration(milliseconds: 1500),
              curve: const Interval(0.3, 1),
              builder: (context, drop) => BrainView(
                light: light,
                percents: page.percents,
                leader: page.crown,
                crownDrop: page.crown == null ? null : drop,
                lessMotion: lessMotionOf(context),
                label: 'A brain with four coloured areas',
              ),
            ),
          ),
          const PageGap(),
          Semantics(
            liveRegion: true,
            child: Entrance(
              key: ValueKey(_place),
              from: const Offset(36, 0),
              child: Column(
                children: [
                  Text(
                    page.title,
                    textAlign: TextAlign.center,
                    style: text.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    page.words,
                    textAlign: TextAlign.center,
                    style: text.bodyLarge!.copyWith(color: Palette.quietText),
                  ),
                ],
              ),
            ),
          ),
          const PageGap(),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                for (var i = 0; i < _pages.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    width: i == _place ? 26 : 10,
                    height: 10,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      color: i == _place ? Palette.text : Palette.unlit,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          BigButton(
            label: isLast ? 'Try one of each' : 'Next',
            onPressed: () =>
                isLast ? context.go('/welcome/try') : setState(() => _place++),
          ),
        ],
      ),
    );
  }
}

void _finishWelcome(BuildContext context, WidgetRef ref, {String then = '/'}) {
  final settings = ref.read(settingsProvider);
  ref
      .read(settingsProvider.notifier)
      .change(settings.copyWith(isWelcomed: true));
  context.go(then);
}

/// One easy question from each area.
class WelcomeTryScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(welcomeGameProvider);
    return GameScreen(
      state: state,
      game: ref.watch(welcomeGameProvider.notifier),
      introDetail: 'One easy question to try',
      quitWarning: 'You can try every puzzle later from the home screen.',
      usesUpQuestion: false,
      exit: '/welcome',
      finished: state.stage == GameStage.finished
          ? const _Ready()
          : const SizedBox.shrink(),
    );
  }
}

class _Ready extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return PageBody(
      children: [
        const PageGap(),
        BrainView(
          light: {for (final area in Area.values) area: 0.15},
          lessMotion: lessMotionOf(context),
          label: 'Your brain, still dark',
        ),
        const PageGap(),
        Text(
          'That’s all you need',
          textAlign: TextAlign.center,
          style: text.headlineMedium,
        ),
        const SizedBox(height: 12),
        Text(
          'Your first daily test is waiting. It starts easy and gets harder.',
          textAlign: TextAlign.center,
          style: text.bodyLarge!.copyWith(color: Palette.quietText),
        ),
        const PageGap(),
        BigButton(
          label: 'Go to my brain',
          onPressed: () => _finishWelcome(context, ref),
        ),
      ],
    );
  }
}
