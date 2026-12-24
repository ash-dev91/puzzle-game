import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/brain_view.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/welcome_game.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/game_screen.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/language_choice.dart';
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
  static List<_Page> get _pages => [
    (
      title: say('Twelve brain puzzles', 'اثنا عشر لغزًا للعقل'),
      words: say(
        'For logic, calculation, memory and visual. A new test every day, '
            'in about 3 minutes.',
        'في المنطق والحساب والذاكرة والملاحظة. اختبار جديد كل يوم '
            'في نحو 3 دقائق.',
      ),
      light: {for (final area in Area.values) area: 0.75},
      percents: null,
      crown: null,
    ),
    (
      title: say('Find your strongest area', 'اكتشف أقوى مجالاتك'),
      words: say(
        'After each test you see your brain, and the crown lands on your '
            'best area.',
        'بعد كل اختبار ترى عقلك، ويحطّ التاج على أفضل مجالاتك.',
      ),
      light: lightOf(_example, Area.memory),
      percents: _example,
      crown: Area.memory,
    ),
    (
      title: say('Light up your brain', 'أضئ عقلك'),
      words: say(
        'It starts dark. Every test and practice adds colour, from '
            'Junior to Master to Genius.',
        'يبدأ مظلمًا. كل اختبار وتدريب يضيف إليه لونًا، '
            'من مبتدئ إلى خبير إلى عبقري.',
      ),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const LanguageButton(),
              TextButton(
                onPressed: () => _finishWelcome(context, ref),
                child: Text(
                  say('Skip', 'تخطٍّ'),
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
                label: say(
                  'A brain with four coloured areas',
                  'عقل بأربعة مجالات ملوّنة',
                ),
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
            label: isLast
                ? say('Try one of each', 'جرّب واحدًا من كل نوع')
                : say('Next', 'التالي'),
            onPressed: () =>
                isLast ? context.go('/welcome/try') : setState(() => _place++),
          ),
        ],
      ),
    );
  }
}

void _finishWelcome(BuildContext context, WidgetRef ref) {
  final settings = ref.read(settingsProvider);
  ref
      .read(settingsProvider.notifier)
      .change(settings.copyWith(isWelcomed: true));
  context.go('/');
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
      introDetail: say('One easy question to try', 'سؤال سهل واحد للتجربة'),
      quitWarning: say(
        'You can try every puzzle later from the home screen.',
        'يمكنك تجربة كل الألغاز لاحقًا من الصفحة الرئيسية.',
      ),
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
          label: say('Your brain, still dark', 'عقلك، ما زال مظلمًا'),
        ),
        const PageGap(),
        Text(
          say('That’s all you need', 'هذا كل ما تحتاجه'),
          textAlign: TextAlign.center,
          style: text.headlineMedium,
        ),
        const SizedBox(height: 12),
        Text(
          say(
            'Your first daily test is waiting. It starts easy and gets harder.',
            'اختبارك اليومي الأول بانتظارك. يبدأ سهلًا ثم يزداد صعوبة.',
          ),
          textAlign: TextAlign.center,
          style: text.bodyLarge!.copyWith(color: Palette.quietText),
        ),
        const PageGap(),
        BigButton(
          label: say('Go to my brain', 'إلى عقلي'),
          onPressed: () => _finishWelcome(context, ref),
        ),
      ],
    );
  }
}
