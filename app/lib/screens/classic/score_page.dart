import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/classic/four_part_brain.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/page_body.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The points of the round that just ended: a small brain fills up in the
/// colour of its area.
class ScorePage extends ConsumerStatefulWidget {
  const new({required this.rounds, required this.onNext, super.key});

  /// The rounds so far, with the newest at the end.
  final List<ClassicRound> rounds;
  final VoidCallback onNext;

  @override
  ConsumerState<ScorePage> createState() => _ScorePageState();
}

class _ScorePageState extends ConsumerState<ScorePage>
    with SingleTickerProviderStateMixin {
  static const double _fillAt = 380;
  static const double _fillMs = 900;

  final ValueNotifier<double> _ms = ValueNotifier(0);
  late final Ticker _ticker;
  bool _isFull = false;

  ClassicRound get _round => widget.rounds.last;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ticker.isActive) return;
    if (lessMotionOf(context)) {
      _ms.value = _fillAt + _fillMs;
      _isFull = true;
    } else {
      _ticker.start();
    }
  }

  void _tick(Duration time) {
    _ms.value = time.inMicroseconds / 1000;
    if (_isFull || _ms.value < _fillAt + _fillMs * 0.6) return;
    setState(() => _isFull = true);
    if (_round.score > 0) ref.read(feedbackProvider).lightUp(4);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _ms.dispose();
    super.dispose();
  }

  BrainMoment _moment() {
    final score = _round.score;
    final t = partOf(_ms.value, _fillAt, _fillAt + _fillMs);
    final fill = score / ClassicRound.fullScore * const Springy(9).transform(t);
    return BrainMoment(
      fill: {for (final area in Area.values) area: fill},
      total: (score * Curves.easeOutCubic.transform(t)).round(),
      crack: 0,
      seconds: _ms.value / 1000,
    );
  }

  String get _praise => switch (_round.score) {
    >= 850 => 'Superb!',
    >= 700 => 'Great round!',
    >= 500 => 'Well done!',
    >= 250 => 'Good start!',
    _ => 'It gets easier with practice',
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final exercise = _round.exercise;
    final area = exercise.area;
    final next = widget.rounds.length < Exercise.values.length
        ? Exercise.values[widget.rounds.length]
        : null;
    return PageBody(
      children: [
        const SizedBox(height: 8),
        _RoundDots(widget.rounds),
        const PageGap(),
        Text(
          exercise.title,
          textAlign: TextAlign.center,
          style: text.titleLarge!.copyWith(color: area.colour),
        ),
        const SizedBox(height: 4),
        FourPartBrain(
          moments: _ms,
          moment: _moment,
          colour: area.colour,
          label: '${_round.score} of ${ClassicRound.fullScore} points',
        ),
        AnimatedOpacity(
          opacity: _isFull ? 1 : 0,
          duration: const Duration(milliseconds: 180),
          child: Pop(
            trigger: _isFull ? true : null,
            child: Text(
              _praise,
              textAlign: TextAlign.center,
              style: text.headlineMedium,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          roundCount(_round),
          textAlign: TextAlign.center,
          style: text.bodyLarge,
        ),
        const SizedBox(height: 4),
        Text(
          [
            'Each round gives up to 1,000 points',
            if (widget.rounds.length > 1)
              'You have ${withComma(ClassicBrain(widget.rounds).total)} so far',
          ].join('\n'),
          textAlign: TextAlign.center,
          style: text.bodyMedium!.copyWith(color: Palette.quietText),
        ),
        const PageGap(),
        BigButton(
          label: next == null ? 'See your brain' : 'Next: ${next.title}',
          colour: next?.area.colour ?? Colors.white,
          onPressed: widget.onNext,
        ),
      ],
    );
  }
}

/// The four rounds of the day, filled when they are over.
class _RoundDots extends StatelessWidget {
  const new(this.rounds);

  final List<ClassicRound> rounds;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${rounds.length} of ${Exercise.values.length} rounds done',
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        for (final (place, exercise) in Exercise.values.indexed)
          Container(
            width: 44,
            height: 8,
            decoration: BoxDecoration(
              color: place < rounds.length
                  ? exercise.area.colour
                  : Palette.unlit,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    ),
  );
}
