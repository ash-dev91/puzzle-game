import 'package:brain_crown/drawing/classic/balls_view.dart';
import 'package:brain_crown/drawing/classic/cards_view.dart';
import 'package:brain_crown/drawing/classic/clocks_view.dart';
import 'package:brain_crown/drawing/classic/receipt_view.dart';
import 'package:brain_crown/drawing/classic/slider_view.dart';
import 'package:brain_crown/drawing/classic/stars_view.dart';
import 'package:brain_crown/drawing/classic/web_view.dart';
import 'package:brain_crown/drawing/classic/windows_view.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/widgets.dart';

/// A looping example of an exercise that plays itself. It stands still on the
/// answer when less motion is on.
///
/// It is always drawn at the same size, and shrinks as a whole where there is
/// less room.
class ClassicExample extends StatefulWidget {
  const new(this.exercise, {super.key});

  final Exercise exercise;

  static const size = Size(300, 270);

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
  static const _stars = StarsTask(
    step: 1,
    stars: [
      SkySpot(x: 300, y: 250, size: 100),
      SkySpot(x: 720, y: 420, size: 86),
      SkySpot(x: 480, y: 700, size: 94),
      SkySpot(x: 120, y: 560, size: 80),
      SkySpot(x: 880, y: 180, size: 90),
    ],
    planets: [],
    holdMs: 1500,
  );
  static const _shapes = ShapesTask(
    step: 1,
    sequence: [Shape.star, Shape.heart, Shape.moon],
    eachMs: 620,
  );
  static const _clocks = ClocksTask(step: 1, start: 3 * 60, answer: 30);

  /// The tiles at the start, and the places that are tapped.
  static const _tiles = [0, 1, 2, 3, 8, 5, 6, 4, 7];
  static const _taps = [7, 8];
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
        Exercise.stars => 4600,
        Exercise.windows => 4400,
        Exercise.shapes => 5400,
        Exercise.sums => 3600,
        Exercise.clocks => 4200,
        Exercise.web => 3800,
        Exercise.slider => 3600,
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
      child: MediaQuery.withNoTextScaling(
        child: FittedBox(
          child: SizedBox.fromSize(
            size: ClassicExample.size,
            child: Center(
              child: AnimatedBuilder(
                animation: _loop,
                builder: (context, _) =>
                    _at(_loop.value * _loop.duration!.inMilliseconds),
              ),
            ),
          ),
        ),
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
      case Exercise.stars:
        final answer = _stars.showMs + 700.0;
        return StarsView(
          task: _stars,
          taskMs: asked(answer),
          feedbackMs: answered(answer),
          isOver: ms >= answer,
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
      case Exercise.shapes:
        final found = [
          for (var i = 1; i <= _shapes.sequence.length; i++)
            _shapes.showMs + 450.0 * i,
        ];
        return CardsView(
          task: _shapes,
          taskMs: asked(found.last),
          feedbackMs: answered(found.last),
          found: [
            for (final at in found)
              if (ms >= at) at,
          ],
          isOver: ms >= found.last,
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
      case Exercise.clocks:
        const answer = 1900.0;
        return ClocksView(
          task: _clocks,
          taskMs: asked(answer),
          feedbackMs: answered(answer),
          typed: '30'.substring(0, ((ms - 1100) / 400).ceil().clamp(0, 2)),
          wasRight: ms < answer ? null : true,
        );
      case Exercise.slider:
        final done = ((ms - 300) / 700).floor().clamp(0, _taps.length);
        return SliderView(
          scene: Scene.fish,
          tiles: _taps.take(done).fold(_tiles, SliderTask.after),
          isWhole: done == _taps.length,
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
