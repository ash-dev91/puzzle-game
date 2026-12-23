import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/brain_view.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/trial_game.dart';
import 'package:brain_crown/screens/game_screen.dart';
import 'package:brain_crown/screens/puzzle/puzzle_header.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/page_body.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class TrialScreen extends ConsumerWidget {
  const new(this.area, {super.key});

  final Area area;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(trialGameProvider(area));
    final game = ref.watch(trialGameProvider(area).notifier);
    return GameScreen(
      state: state,
      game: game,
      introDetail: '${game.trial.target.title} trial: ${trialRule(game.trial)}',
      quitWarning: 'A trial that you stop counts as failed.',
      usesUpQuestion: false,
      exit: '/area/${area.key}',
      finished: state.stage != GameStage.finished
          ? const SizedBox.shrink()
          : game.isPassed
          ? LevelUp(
              area: area,
              level: game.trial.target,
              marks: game.marks,
              overallBefore: game.overallBefore,
            )
          : TrialFailed(area: area, trial: game.trial, marks: game.marks),
    );
  }
}

/// The new title, while the area glows up.
class LevelUp extends ConsumerStatefulWidget {
  const new({
    required this.area,
    required this.level,
    required this.marks,
    required this.overallBefore,
    super.key,
  });

  final Area area;

  /// The new level of [area].
  final Level level;
  final List<bool> marks;
  final Level overallBefore;

  @override
  ConsumerState<LevelUp> createState() => _LevelUpState();
}

class _LevelUpState extends ConsumerState<LevelUp>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    ref.read(feedbackProvider).crown();
    if (lessMotionOf(context, ref)) {
      _glow.value = 1;
    } else {
      _glow.forward();
    }
  }

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final area = widget.area;
    final progress = ref.watch(progressProvider);
    final overall = progress.level;
    return PageBody(
      children: [
        const SizedBox(height: 8),
        Center(child: AnswerDots(widget.marks, colour: area.colour, size: 28)),
        const PageGap(),
        AnimatedBuilder(
          animation: _glow,
          builder: (context, _) {
            final glow = Curves.easeOutBack.transform(_glow.value);
            return Transform.scale(
              scale: 0.9 + 0.1 * glow,
              child: BrainView(
                light: {
                  for (final one in progress.areas.values)
                    one.area: one.area == area
                        ? (0.3 + 0.7 * glow).clamp(0, 1).toDouble()
                        : 0.15 + 0.35 * one.growth / 100,
                },
                leader: area,
                crownDrop: Curves.easeInCubic.transform(_glow.value),
                lessMotion: lessMotionOf(context, ref),
                label: 'Your brain, with ${area.title} glowing brightly',
              ),
            );
          },
        ),
        const PageGap(),
        Text(
          '${area.title} ${widget.level.title}',
          textAlign: TextAlign.center,
          style: text.headlineLarge!.copyWith(color: area.colour),
        ),
        const SizedBox(height: 10),
        Text(
          'You passed the trial. ${area.title} can now fill up to '
          '${widget.level.ceiling.round()}%.',
          textAlign: TextAlign.center,
          style: text.bodyLarge,
        ),
        if (overall != widget.overallBefore) ...[
          const SizedBox(height: 10),
          Text(
            'You are now a ${overall.title} overall.',
            textAlign: TextAlign.center,
            style: text.titleMedium,
          ),
        ],
        const PageGap(),
        BigButton(
          label: 'Continue',
          colour: area.colour,
          onPressed: () => context.go('/area/${area.key}'),
        ),
      ],
    );
  }
}

class TrialFailed extends StatelessWidget {
  const new({
    required this.area,
    required this.trial,
    required this.marks,
    super.key,
  });

  final Area area;
  final Trial trial;
  final List<bool> marks;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final rightCount = marks.where((right) => right).length;
    return PageBody(
      children: [
        const PageGap(),
        Center(child: AnswerDots(marks, colour: area.colour, size: 40)),
        const SizedBox(height: 26),
        Text(
          'Not this time',
          textAlign: TextAlign.center,
          style: text.headlineLarge,
        ),
        const SizedBox(height: 12),
        Text(
          '$rightCount of ${Trial.length} right. The ${trial.target.title} '
          'trial needs ${Trial.rightNeeded}.',
          textAlign: TextAlign.center,
          style: text.bodyLarge,
        ),
        const SizedBox(height: 8),
        Text(
          'It opens again after one more practice or daily test.',
          textAlign: TextAlign.center,
          style: text.bodyLarge!.copyWith(color: Palette.quietText),
        ),
        const PageGap(),
        BigButton(
          label: 'Practise now',
          colour: area.colour,
          onPressed: () => context.go('/area/${area.key}/practice'),
        ),
        const SizedBox(height: 10),
        BigButton.quiet(
          label: 'Back to ${area.title}',
          onPressed: () => context.go('/area/${area.key}'),
        ),
      ],
    );
  }
}
