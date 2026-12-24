import 'dart:math';

import 'package:brain_crown/drawing/classic/aliens_view.dart';
import 'package:brain_crown/drawing/classic/balls_view.dart';
import 'package:brain_crown/drawing/classic/boxes_view.dart';
import 'package:brain_crown/drawing/classic/cards_view.dart';
import 'package:brain_crown/drawing/classic/clocks_view.dart';
import 'package:brain_crown/drawing/classic/leaves_view.dart';
import 'package:brain_crown/drawing/classic/odd_view.dart';
import 'package:brain_crown/drawing/classic/phone_view.dart';
import 'package:brain_crown/drawing/classic/receipt_view.dart';
import 'package:brain_crown/drawing/classic/slider_view.dart';
import 'package:brain_crown/drawing/classic/stars_view.dart';
import 'package:brain_crown/drawing/classic/train_view.dart';
import 'package:brain_crown/drawing/classic/web_view.dart';
import 'package:brain_crown/drawing/classic/windows_view.dart';
import 'package:brain_crown/drawing/scales_view.dart';
import 'package:brain_crown/drawing/shapes.dart';
import 'package:brain_crown/drawing/spotlight_view.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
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
  static const _leaves = LeavesTask(
    step: 1,
    kinds: [LeafKind.maple, LeafKind.ginkgo],
    leaves: [
      FallingLeaf(
        kind: LeafKind.ginkgo,
        x: 250,
        startMs: 0,
        fallMs: 1900,
        swing: 60,
      ),
      FallingLeaf(
        kind: LeafKind.maple,
        x: 700,
        startMs: 300,
        fallMs: 1900,
        swing: -60,
      ),
      FallingLeaf(
        kind: LeafKind.ginkgo,
        x: 480,
        startMs: 650,
        fallMs: 1800,
        swing: 50,
      ),
      FallingLeaf(
        kind: LeafKind.ginkgo,
        x: 820,
        startMs: 1000,
        fallMs: 1800,
        swing: 60,
      ),
    ],
  );
  static const _spot = SpotlightQuestion(
    step: 1,
    limitMs: 0,
    object: HiddenObject.umbrella,
    options: [],
    turn: 0,
    radius: 24,
    stops: [(27, 30), (55, 27), (73, 48), (48, 52), (50, 74), (30, 60)],
    paceMs: 460,
  );
  static const _phone = PhoneTask(step: 1, digits: '4827', readMs: 1700);
  static const _boxes = BoxesTask(
    step: 1,
    rows: [2, 1],
    boxes: [Tint.blue, Tint.red, Tint.yellow],
    colours: [Tint.red, Tint.yellow, Tint.blue],
    lookMs: 1300,
  );
  static const _aliens = AliensTask(
    step: 1,
    sum: '3 + 4',
    numbers: [6, 7, 9],
    place: 1,
    landMs: 5200,
  );
  static const _train = TrainTask(step: 1, numbers: [2, 5], eachMs: 1000);
  static const _weights = Scales(
    Pan(shapes: [Shape.star], squares: 2),
    Pan(squares: 5),
  );
  static const _odd = [
    OddPicture(OddForm.star, Tint.blue),
    OddPicture(OddForm.star, Tint.red),
    OddPicture(OddForm.star, Tint.purple),
    OddPicture(OddForm.heart, Tint.yellow),
    OddPicture(OddForm.star, Tint.green),
  ];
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
        Exercise.leaves => 5000,
        Exercise.spot => 4600,
        Exercise.windows => 4400,
        Exercise.shapes => 5400,
        Exercise.phone => 5200,
        Exercise.boxes => 5200,
        Exercise.sums => 3600,
        Exercise.clocks => 4200,
        Exercise.aliens => 4400,
        Exercise.train => 6000,
        Exercise.web => 3800,
        Exercise.slider => 3600,
        Exercise.weights => 4200,
        Exercise.odd => 3800,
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
      case Exercise.leaves:
        final answer = _leaves.showMs + 500.0;
        return LeavesView(
          task: _leaves,
          taskMs: asked(answer),
          feedbackMs: answered(answer),
          isOver: ms >= answer,
        );
      case Exercise.spot:
        return PictureFrame(
          child: SpotlightView(
            question: _spot,
            shownMs: AlwaysStoppedAnimation(ms),
            lessMotion: lessMotionOf(context),
            isLit: ms >= 3000,
          ),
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
      case Exercise.phone:
        final first = _phone.showMs + 500.0;
        final answer = first + 300 * (_phone.digits.length - 1);
        return PhoneView(
          task: _phone,
          taskMs: asked(answer),
          feedbackMs: answered(answer),
          typed: _phone.digits.substring(
            0,
            ((ms - first) / 300 + 1).floor().clamp(0, _phone.digits.length),
          ),
          wasRight: ms < answer ? null : true,
        );
      case Exercise.boxes:
        final found = [
          for (var i = 1; i <= _boxes.boxes.length; i++)
            _boxes.showMs + 550.0 * i,
        ];
        return BoxesView(
          task: _boxes,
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
      case Exercise.aliens:
        const answer = 2500.0;
        return AliensView(
          task: _aliens,
          taskMs: asked(answer),
          feedbackMs: answered(answer),
          isOver: ms >= answer,
          chosen: ms >= answer ? _aliens.place : null,
        );
      case Exercise.train:
        final answer = _train.showMs + 900.0;
        return TrainView(
          task: _train,
          taskMs: asked(answer),
          feedbackMs: answered(answer),
          typed: ms < answer ? '' : '${_train.answer}',
          wasRight: ms < answer ? null : true,
        );
      case Exercise.weights:
        return PictureFrame(
          child: _WeightsExample(_weights, ms: ms, isOver: ms >= 2400),
        );
      case Exercise.odd:
        return _OddExample(_odd, odd: 3, ms: ms);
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

/// Scales that swing until they are level, and the weight that they show.
class _WeightsExample extends StatelessWidget {
  const new(this.scales, {required this.ms, required this.isOver});

  final Scales scales;
  final double ms;
  final bool isOver;

  @override
  Widget build(BuildContext context) {
    final style = plainStyle(30, Palette.ink);
    // From the left side down to level.
    final lean = const Springy(13).transform(partOf(ms, 100, 1500)) - 1;
    final pop = sin(pi * partOf(ms, 2400, 2700));
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 10,
      children: [
        SizedBox(width: 260, child: ScalesView(scales, lean: lean)),
        Transform.scale(
          scale: 1 + 0.2 * pop,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 10,
            children: [
              ShapeIcon(
                Shape.star,
                size: 46,
                colour: Shape.star.colour,
                hasEdge: true,
              ),
              Text(isOver ? '= 3' : '= ?', style: style),
              ShapeIcon(
                Shape.square,
                size: 40,
                colour: Shape.square.colour,
                hasEdge: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Five pictures, of which the [odd] one jumps out of line.
class _OddExample extends StatelessWidget {
  const new(this.pictures, {required this.odd, required this.ms});

  final List<OddPicture> pictures;
  final int odd;
  final double ms;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 10,
    runSpacing: 14,
    children: [
      for (final (place, picture) in pictures.indexed)
        Transform.translate(
          offset: Offset(
            0,
            place == odd
                ? -12 * const Springy(9).transform(partOf(ms, 1900, 2400))
                : 0,
          ),
          child: Opacity(
            opacity: place == odd ? 1 : 1 - 0.55 * partOf(ms, 1900, 2300),
            child: Container(
              width: 92,
              height: 92,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Palette.paper,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: place == odd && ms > 1900
                      ? Palette.right
                      : Palette.darkMetal,
                  width: place == odd && ms > 1900 ? 5 : 2,
                ),
              ),
              child: OddPictureView(picture),
            ),
          ),
        ),
    ],
  );
}
