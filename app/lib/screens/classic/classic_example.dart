import 'package:brain_crown/drawing/classic/balls_view.dart';
import 'package:brain_crown/drawing/classic/receipt_view.dart';
import 'package:brain_crown/drawing/classic/web_view.dart';
import 'package:brain_crown/drawing/classic/windows_view.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/widgets.dart';

/// A looping example of an exercise that plays itself. It stands still on the
/// answer when less motion is on.
class ClassicExample extends StatefulWidget {
  const new(this.exercise, {super.key});

  final Exercise exercise;

  @override
  State<ClassicExample> createState() => _ClassicExampleState();
}

class _ClassicExampleState extends State<ClassicExample>
    with SingleTickerProviderStateMixin {
  static const _balls = BallsTask(
    step: 1,
    balls: [
      Ball(height: 520, flightMs: 830, startMs: 200),
      Ball(height: 640, flightMs: 920, startMs: 700),
      Ball(height: 450, flightMs: 770, startMs: 0),
      Ball(height: 960, flightMs: 1130, startMs: 500),
      Ball(height: 700, flightMs: 960, startMs: 350),
    ],
  );
  static const _windows = WindowsTask(
    step: 1,
    side: 3,
    lit: [1, 5, 6],
    holdMs: 900,
  );
  static const _web = WebTask(
    step: 1,
    threads: 4,
    crossings: [0, 2, 1, 0],
    start: 0,
  );

  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: Duration(
      milliseconds: switch (widget.exercise) {
        Exercise.balls => 4600,
        Exercise.windows => 4400,
        Exercise.sums => 3600,
        Exercise.web => 3800,
      },
    ),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (lessMotionOf(context)) {
      _loop.value = 0.95;
    } else if (!_loop.isAnimating) {
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: AnimatedBuilder(
        animation: _loop,
        builder: (context, _) =>
            _at(_loop.value * _loop.duration!.inMilliseconds),
      ),
    ),
  );

  /// The example after [ms].
  Widget _at(double ms) {
    /// The question's own time, which stops when the answer comes at [answer].
    AlwaysStoppedAnimation<double> asked(double answer) =>
        AlwaysStoppedAnimation(ms < answer ? ms : answer);
    AlwaysStoppedAnimation<double> answered(double answer) =>
        AlwaysStoppedAnimation(ms < answer ? 0 : ms - answer);
    switch (widget.exercise) {
      case Exercise.balls:
        const answer = 3000.0;
        return BallsView(
          task: _balls,
          taskMs: asked(answer),
          feedbackMs: answered(answer),
          isOver: ms >= answer,
          chosen: ms >= answer ? _balls.answer : null,
        );
      case Exercise.windows:
        final taps = {
          for (final (i, place) in _windows.lit.indexed)
            place: _windows.showMs + 450.0 * (i + 1),
        };
        final answer = taps.values.last;
        return WindowsView(
          task: _windows,
          taskMs: asked(answer),
          feedbackMs: answered(answer),
          found: {
            for (final MapEntry(key: place, value: at) in taps.entries)
              if (ms >= at) place: at,
          },
          isOver: ms >= answer,
        );
      case Exercise.sums:
        const half = 1800.0;
        final isSecond = ms >= half;
        final since = isSecond ? ms - half : ms;
        ReceiptLine line(String sum, int answer, double since) => ReceiptLine(
          sum: sum,
          answer: answer,
          typed: '$answer'.substring(
            0,
            ((since - 700) / 250).ceil().clamp(0, '$answer'.length),
          ),
          wasRight: since < 1100 ? null : true,
        );
        return ReceiptView(
          lines: [
            if (isSecond) line('7 + 8', 15, half) else line('3 × 4', 12, half),
            if (isSecond)
              line('3 × 4', 12, since)
            else
              line('7 + 8', 15, since),
          ],
          taskMs: AlwaysStoppedAnimation(since),
        );
      case Exercise.web:
        const answer = 1300.0;
        return WebView(
          task: _web,
          taskMs: asked(answer),
          feedbackMs: answered(answer),
          isOver: ms >= answer,
        );
    }
  }
}
