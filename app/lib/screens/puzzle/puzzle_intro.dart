import 'dart:math';

import 'package:brain_crown/drawing/area_icon.dart';
import 'package:brain_crown/drawing/candy_view.dart';
import 'package:brain_crown/drawing/flood_view.dart';
import 'package:brain_crown/drawing/lamps_view.dart';
import 'package:brain_crown/drawing/number_grid.dart';
import 'package:brain_crown/drawing/picture_pieces.dart';
import 'package:brain_crown/drawing/scales_view.dart';
import 'package:brain_crown/drawing/shapes.dart';
import 'package:brain_crown/drawing/sky_view.dart';
import 'package:brain_crown/drawing/spotlight_view.dart';
import 'package:brain_crown/drawing/untangle_view.dart';
import 'package:brain_crown/screens/puzzle/calculation_board.dart';
import 'package:brain_crown/screens/puzzle/number_board.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:brain_crown/widgets/page_body.dart';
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
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final area = puzzle.area;
    return PageBody(
      footer: BigButton(label: 'Go', colour: area.colour, onPressed: onGo),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Transform.translate(
            offset: const Offset(-12, 0),
            child: IconButton(
              onPressed: onQuit,
              tooltip: 'Back',
              iconSize: 30,
              icon: const Icon(Icons.close_rounded),
            ),
          ),
        ),
        const PageGap(),
        SizedBox(
          height: exampleHeight(context, most: 230),
          // The numbers in the picture leave room for the rest of it.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.2,
            child: PuzzleExample(puzzle),
          ),
        ),
        const PageGap(),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            AreaIcon(area, colour: area.colour),
            Flexible(
              child: Text(
                area.title,
                style: text.titleMedium!.copyWith(color: area.colour),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        OneLine(
          puzzle.title,
          style: text.headlineLarge,
          alignment: Alignment.center,
        ),
        const SizedBox(height: 12),
        Text(
          ruleOf(puzzle),
          textAlign: TextAlign.center,
          style: text.titleLarge!.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 10),
        Text(
          detail,
          textAlign: TextAlign.center,
          style: text.bodyMedium!.copyWith(color: Palette.quietText),
        ),
        const PageGap(flex: 2),
      ],
    );
  }
}

/// How high an example may be, so that the rule below it fits on a small phone
/// and with large text. Large text needs more lines, and each is higher.
double exampleHeight(BuildContext context, {required double most}) {
  final growth = max(1, MediaQuery.textScalerOf(context).scale(16) / 16);
  final bars = MediaQuery.viewPaddingOf(context).vertical;
  final screen = (MediaQuery.heightOf(context) - bars) / 780;
  return (most * screen / (growth * growth)).clamp(0.42 * most, most);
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
    Puzzle.flood => _flooding(t),
    Puzzle.candy => _sorting(t),
    Puzzle.untangle => _untangling(t),
    Puzzle.lamps => _lighting(t),
    Puzzle.sky || Puzzle.spotlight => const SizedBox.shrink(),
  };

  /// The patch in the corner takes three new colours.
  Widget _flooding(double t) {
    const y = Tint.yellow;
    const b = Tint.blue;
    const r = Tint.red;
    var tiles = const [y, b, r, y, b, y, b, r, r];
    for (final tint in const [b, r, y].take((t * 5).floor())) {
      tiles = FloodQuestion.filled(tiles, 3, tint);
    }
    return FloodView(side: 3, tiles: tiles);
  }

  /// Three moves sort two colours.
  Widget _sorting(double t) => CandyView(
    height: 3,
    tints: const [
      Tint.red,
      Tint.blue,
      Tint.blue,
      Tint.blue,
      Tint.red,
      Tint.red,
    ],
    jars: switch ((t * 5).floor()) {
      0 => const [
        [0, 1, 2],
        [3, 4, 5],
        [],
      ],
      1 => const [
        [0, 1, 2],
        [3],
        [4, 5],
      ],
      2 => const [
        [0],
        [3, 1, 2],
        [4, 5],
      ],
      _ => const [
        [],
        [3, 1, 2],
        [4, 5, 0],
      ],
    },
  );

  /// One star moves out of the way.
  Widget _untangling(double t) {
    const lines = [(0, 1), (1, 2), (2, 3), (3, 0), (1, 3)];
    final moved = Curves.easeInOut.transform(partOf(t, 0.25, 0.6));
    final spots = [
      Offset.lerp(const Offset(850, 850), const Offset(120, 480), moved)!,
      const Offset(480, 120),
      const Offset(860, 420),
      const Offset(420, 860),
    ];
    return UntangleView(
      lines: lines,
      spots: spots,
      crossed: UntangleQuestion.crossed([
        for (final spot in spots) (spot.dx.round(), spot.dy.round()),
      ], lines),
      held: moved > 0 && moved < 1 ? 0 : null,
    );
  }

  /// Two pieces turn, and then both lamps light up.
  Widget _lighting(double t) => LampsView(
    columns: 3,
    battery: 1,
    pieces: const [2, 14, 8, 2, 11, 8],
    turns: [0, 0, if (t < 0.25) 3 else 4, 0, if (t < 0.5) 3 else 4, 0],
  );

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
          style: Theme.of(context).textTheme.titleLarge,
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
                    color: i == lit ? Palette.memory : Palette.card,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Pop(
                    trigger: i == lit ? lit : null,
                    size: 0.2,
                    child: ShapeIcon(
                      shape,
                      size: 58,
                      colour: i == lit ? Palette.ink : Palette.text,
                    ),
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
