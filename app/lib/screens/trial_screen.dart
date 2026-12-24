import 'dart:math';

import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/brain_view.dart';
import 'package:brain_crown/drawing/coach.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/trial_game.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/game_screen.dart';
import 'package:brain_crown/screens/puzzle/puzzle_header.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/confetti.dart';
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
      introDetail: say(
        '${game.trial.target.title} trial: ${trialRule(game.trial)}',
        '${trialName(game.trial)}: ${trialRule(game.trial)}',
      ),
      quitWarning: say(
        'A trial that you stop counts as failed.',
        'يُحسب الاختبار الذي توقفه فاشلًا.',
      ),
      usesUpQuestion: false,
      exit: '/practise/${area.key}',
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
    with TickerProviderStateMixin {
  // The show, in milliseconds: the area lights up, and then the crown drops.
  static const double _glowAt = 350;
  static const double _glowMs = 700;
  static const double _crownAt = 1150;
  static const double _crownMs = 1000;
  static const double _landedAt = _crownAt + BrainView.crownLandsAt * _crownMs;
  static const double _totalMs = _landedAt + 900;

  late final AnimationController _show = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _totalMs.round()),
  )..addListener(_celebrate);
  late final AnimationController _confetti = AnimationController(
    vsync: this,
    duration: Confetti.length,
  );
  bool _isLanded = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (lessMotionOf(context)) {
      _isLanded = true;
      _show.value = 1;
      ref.read(feedbackProvider).crown();
    } else {
      _show.forward();
    }
  }

  double get _ms => _show.value * _totalMs;

  void _celebrate() {
    if (_isLanded || _ms < _landedAt) return;
    _isLanded = true;
    ref.read(feedbackProvider).crown();
    _confetti.forward();
  }

  @override
  void dispose() {
    _show.dispose();
    _confetti.dispose();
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
        Center(child: AnswerDots(widget.marks, colour: area.chalk, size: 28)),
        const PageGap(),
        Confetti(
          time: _confetti,
          leader: area,
          brain: AnimatedBuilder(
            animation: _show,
            builder: (context, _) => _brain(context, progress),
          ),
        ),
        const PageGap(),
        _afterLanding(
          0,
          Text(
            say(
              '${area.title} ${widget.level.title}',
              '${area.title}: ${widget.level.title}',
            ),
            textAlign: TextAlign.center,
            style: text.headlineLarge!.copyWith(color: area.chalk),
          ),
          pops: true,
        ),
        const SizedBox(height: 10),
        _afterLanding(
          160,
          Text(
            say(
              'You passed the trial. ${area.title} can now fill up to '
                  '${widget.level.ceiling.round()}%.',
              'نجحت في الاختبار. الحد الجديد للنور في ${area.title}: '
                  '${percent(widget.level.ceiling)}.',
            ),
            textAlign: TextAlign.center,
            style: text.bodyLarge,
          ),
        ),
        const SizedBox(height: 10),
        _afterLanding(
          260,
          overall != widget.overallBefore
              ? Text(
                  say(
                    'You are now a ${overall.title} overall.',
                    'مستواك العام الآن: ${overall.title}.',
                  ),
                  textAlign: TextAlign.center,
                  style: text.titleMedium,
                )
              : Text(
                  say(
                    'Your overall level is the one you reach in three areas.',
                    'مستواك العام هو المستوى الذي تبلغه في ثلاثة مجالات.',
                  ),
                  textAlign: TextAlign.center,
                  style: text.bodyMedium!.copyWith(color: Palette.quietText),
                ),
        ),
        const PageGap(),
        _afterLanding(
          380,
          BigButton(
            label: say('Continue', 'متابعة'),
            colour: area.colour,
            onPressed: () => context.go('/practise/${area.key}'),
          ),
        ),
      ],
    );
  }

  /// Brings [child] in when the crown has landed for [after] milliseconds.
  Widget _afterLanding(double after, Widget child, {bool pops = false}) =>
      AnimatedBuilder(
        animation: _show,
        child: child,
        builder: (context, child) {
          final start = _landedAt + after;
          final t = partOf(_ms, start, start + 520);
          final curve = pops ? const Springy(9) : Curves.easeOutCubic;
          return Arriving(
            amount: curve.transform(t),
            opacity: partOf(t, 0, 0.4),
            scaleFrom: pops ? 0.6 : 1,
            child: child!,
          );
        },
      );

  Widget _brain(BuildContext context, Progress progress) {
    final t = partOf(_ms, _glowAt, _glowAt + _glowMs);
    final glow = Curves.easeOutCubic.transform(t);
    final flash = min(1, t * 8) * (1 - t) * (1 - t);
    final held = partOf(_ms, _crownAt - 150, _landedAt);
    return Transform.scale(
      scale: 1 + 0.05 * flash - (held < 1 ? 0.035 * held : 0),
      child: BrainView(
        light: {
          for (final one in progress.areas.values)
            one.area: one.area == widget.area
                ? 0.3 + 0.7 * glow
                : 0.15 + 0.35 * one.growth / 100,
        },
        leader: widget.area,
        crownDrop: partOf(_ms, _crownAt, _crownAt + _crownMs),
        flashes: {widget.area: flash},
        lessMotion: lessMotionOf(context),
        label: say(
          'Your brain, with ${widget.area.title} glowing brightly',
          'عقلك، ومجال ${widget.area.title} يتوهّج',
        ),
      ),
    );
  }
}

class TrialFailed extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final rightCount = marks.where((right) => right).length;
    return PageBody(
      footer: BigButton(
        label: say('Back to ${area.title}', 'العودة إلى ${area.title}'),
        colour: area.colour,
        onPressed: () => context.go('/practise/${area.key}'),
      ),
      children: [
        const PageGap(),
        const CoachSpot(mood: Mood.sorry),
        const SizedBox(height: 26),
        Center(child: AnswerDots(marks, colour: area.chalk, size: 40)),
        const SizedBox(height: 26),
        Text(
          calling(
            ref.watch(progressProvider).name,
            say('Not this time', 'ليس هذه المرة'),
          ),
          textAlign: TextAlign.center,
          style: text.headlineLarge,
        ),
        const SizedBox(height: 12),
        Text(
          say(
            '$rightCount of ${Trial.length} right. The ${trial.target.title} '
                'trial needs ${Trial.rightNeeded}.',
            '$rightCount من ${Trial.length} صحيحة. المطلوب '
                '${Trial.rightNeeded} للترقية إلى ${trial.target.title}.',
          ),
          textAlign: TextAlign.center,
          style: text.bodyLarge,
        ),
        const SizedBox(height: 8),
        Text(
          say(
            'It opens again after one more practice or daily test.',
            'يُفتح مرة أخرى بعد تدريب واحد أو اختبار يومي.',
          ),
          textAlign: TextAlign.center,
          style: text.bodyLarge!.copyWith(color: Palette.quietText),
        ),
        const PageGap(),
      ],
    );
  }
}
