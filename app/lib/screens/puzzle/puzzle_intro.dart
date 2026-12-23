import 'dart:math';

import 'package:brain_crown/drawing/coach.dart';
import 'package:brain_crown/drawing/number_grid.dart';
import 'package:brain_crown/drawing/picture_pieces.dart';
import 'package:brain_crown/drawing/scales_view.dart';
import 'package:brain_crown/drawing/shapes.dart';
import 'package:brain_crown/drawing/sky_view.dart';
import 'package:brain_crown/drawing/spotlight_view.dart';
import 'package:brain_crown/screens/puzzle/calculation_board.dart';
import 'package:brain_crown/screens/puzzle/number_board.dart';
import 'package:brain_crown/screens/puzzle/puzzle_header.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The rule of a puzzle in one sentence, with a moving example.
class PuzzleIntro extends StatelessWidget {
  const new({
    required this.puzzle,
    required this.detail,
    required this.onGo,
    required this.onQuit,
    super.key,
  });

  final Puzzle puzzle;

  /// Such as `5 questions`.
  final String detail;
  final VoidCallback onGo;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) =>
      WallTheme(child: Builder(builder: _page));

  Widget _page(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: Ground(
        child: Column(
          children: [
            ChalkBar(
              title: puzzle.area.title,
              left: QuitButton(onQuit, tooltip: 'Back'),
              right: RoundBadge.area(puzzle.area),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, limits) => SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: maxContentWidth,
                        minHeight: limits.maxHeight,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
                            child: Entrance(
                              scaleFrom: 0.94,
                              child: _bubble(context, text),
                            ),
                          ),
                          _owl(text),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            MetalFooter(
              child: SizedBox(
                width: double.infinity,
                child: BigButton(label: 'Go', onPressed: onGo),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bubble(BuildContext context, TextTheme text) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      PaperCard(
        cornerSize: 22,
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            OneLine(
              puzzle.title,
              style: text.headlineLarge,
              alignment: Alignment.center,
            ),
            Text(
              ruleOf(puzzle),
              textAlign: TextAlign.center,
              style: text.bodyLarge!.copyWith(fontSize: 17),
            ),
            SizedBox(
              height: exampleHeight(context, most: 210),
              child: PictureFrame(
                colour: switch (puzzle) {
                  Puzzle.scales ||
                  Puzzle.missing ||
                  Puzzle.number => PictureFrame.cream,
                  _ => PictureFrame.night,
                },
                padding: puzzle == Puzzle.sky
                    ? EdgeInsets.zero
                    : const EdgeInsets.all(12),
                child: SizedBox.expand(child: PuzzleExample(puzzle)),
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(right: 120),
        child: Transform.translate(
          offset: const Offset(0, -1),
          child: const CustomPaint(size: Size(46, 30), painter: SpeechTail()),
        ),
      ),
    ],
  );

  Widget _owl(TextTheme text) => Padding(
    padding: const EdgeInsets.only(left: 22, right: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 40),
            child: Text(detail, style: text.titleMedium),
          ),
        ),
        const SizedBox(width: 200, child: Coach()),
      ],
    ),
  );
}

/// How high an example may be, so that the rule below it fits on a small phone
/// and with large text.
double exampleHeight(BuildContext context, {required double most}) {
  final growth = max(1, MediaQuery.textScalerOf(context).scale(16) / 16);
  final screen = MediaQuery.heightOf(context) / 844;
  return (most * screen / growth).clamp(0.55 * most, most);
}

/// A looping example of a puzzle. It stands still at a telling moment when
/// less motion is on.
class PuzzleExample extends ConsumerStatefulWidget {
  const new(this.puzzle, {super.key});

  final Puzzle puzzle;

  @override
  ConsumerState<PuzzleExample> createState() => _PuzzleExampleState();
}

class _PuzzleExampleState extends ConsumerState<PuzzleExample>
    with SingleTickerProviderStateMixin {
  /// Where the still picture is taken.
  static const _stillAt = 0.72;

  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.puzzle == Puzzle.sky ? 5200 : 4000),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (lessMotionOf(context)) {
      _loop.value = _stillAt;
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
    child: Center(
      child: switch (widget.puzzle) {
        Puzzle.sky => _ExampleSky(_loop),
        Puzzle.spotlight => _ExampleSpotlight(_loop),
        final puzzle => AnimatedBuilder(
          animation: _loop,
          builder: (context, _) => _still(puzzle, _loop.value),
        ),
      },
    ),
  );

  Widget _still(Puzzle puzzle, double t) => switch (puzzle) {
    Puzzle.scales => _weighing(t),
    Puzzle.picture => PicturePieces(
      scene: Scene.balloon,
      columns: 2,
      pieces: t < 0.4 ? const [0, 3, 2, 1] : const [0, 1, 2, 3],
      selected: t > 0.2 && t < 0.4 ? 1 : null,
    ),
    Puzzle.missing => FittedBox(
      child: SumView(
        tokens: const ['4', '+', CalculationQuestion.unknown, '=', '10'],
        gap: t > 0.45 ? '6' : '',
      ),
    ),
    Puzzle.path => _crossing(t),
    Puzzle.shapes => _FlashingShapes(t),
    Puzzle.number => FittedBox(
      child: t < 0.4
          ? const NumberLine('482915')
          : NumberLine(
              '482915'.substring(0, ((t - 0.4) * 14).floor().clamp(0, 6)),
              count: 6,
            ),
    ),
    Puzzle.sky || Puzzle.spotlight => const SizedBox.shrink(),
  };

  /// The path grows to the corner, and then the sum shows.
  Widget _crossing(double t) {
    const path = [0, 1, 4, 5];
    final length = (t * 6).floor().clamp(1, path.length);
    return Column(
      spacing: 12,
      children: [
        Expanded(
          child: NumberGrid(
            columns: 3,
            numbers: const [2, 4, 5, 3, 1, 6],
            path: path.sublist(0, length),
          ),
        ),
        OneLine(
          length == path.length ? '2 + 4 + 1 + 6 = 13' : 'Target 13',
          style: plainStyle(20, Palette.text),
          alignment: Alignment.center,
        ),
      ],
    );
  }

  /// Squares are added until they balance the circle.
  Widget _weighing(double t) {
    final squares = (t * 5).floor().clamp(0, 3);
    return Glide(
      value: squares / 3 - 1,
      duration: const Duration(milliseconds: 700),
      curve: const Springy(12),
      builder: (context, lean) => ScalesView(
        Scales(const Pan(shapes: [Shape.circle]), Pan(squares: squares)),
        lean: lean,
      ),
    );
  }
}

class _FlashingShapes extends StatelessWidget {
  const new(this.t);

  final double t;

  static const List<Shape> _shapes = [Shape.circle, Shape.star, Shape.heart];

  @override
  Widget build(BuildContext context) {
    final beat = t * 5;
    final lit = beat % 1 < 0.75 ? beat.floor() : -1;
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 12,
        children: [
          for (final (i, shape) in _shapes.indexed)
            Flexible(
              child: AspectRatio(
                aspectRatio: 1,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 90),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == lit ? Palette.memory : Palette.paper,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Pop(
                    trigger: i == lit ? lit : null,
                    size: 0.2,
                    child: ShapeIcon(shape, size: 58, colour: Palette.ink),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ExampleSky extends StatefulWidget {
  const new(this.loop);

  final Animation<double> loop;

  @override
  State<_ExampleSky> createState() => _ExampleSkyState();
}

class _ExampleSkyState extends State<_ExampleSky> {
  static const _question = VisualQuestion(
    step: 1,
    kinds: [FlyerKind.bird],
    colour: null,
    onlyLeft: false,
    askedAfter: false,
    crossMs: 3600,
    flyers: [
      Flyer(
        kind: FlyerKind.bird,
        colour: FlyerColour.plain,
        goesLeft: false,
        lane: 1,
        startMs: 0,
      ),
      Flyer(
        kind: FlyerKind.balloon,
        colour: FlyerColour.plain,
        goesLeft: false,
        lane: 3,
        startMs: 500,
      ),
      Flyer(
        kind: FlyerKind.bird,
        colour: FlyerColour.plain,
        goesLeft: false,
        lane: 5,
        startMs: 900,
      ),
      Flyer(
        kind: FlyerKind.bird,
        colour: FlyerColour.plain,
        goesLeft: false,
        lane: 2,
        startMs: 1500,
      ),
    ],
  );

  final ValueNotifier<int> _clock = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    widget.loop.addListener(_follow);
    _follow();
  }

  void _follow() => _clock.value = (widget.loop.value * 5200).round();

  @override
  void dispose() {
    widget.loop.removeListener(_follow);
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SkyView(question: _question, clock: _clock, lessMotion: false);
}

class _ExampleSpotlight extends StatefulWidget {
  const new(this.loop);

  final Animation<double> loop;

  @override
  State<_ExampleSpotlight> createState() => _ExampleSpotlightState();
}

class _ExampleSpotlightState extends State<_ExampleSpotlight> {
  static const _question = SpotlightQuestion(
    step: 1,
    limitMs: 4000,
    object: HiddenObject.rocket,
    options: [HiddenObject.rocket],
    turn: 0,
    radius: 22,
    stops: [(50, 24), (68, 45), (50, 60), (30, 72), (34, 45)],
    paceMs: 800,
  );

  final ValueNotifier<int> _clock = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    widget.loop.addListener(_follow);
    _follow();
  }

  void _follow() => _clock.value = (widget.loop.value * 4000).round();

  @override
  void dispose() {
    widget.loop.removeListener(_follow);
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SpotlightView(
    question: _question,
    shownMs: _clock,
    lessMotion: false,
    isLit: false,
  );
}
