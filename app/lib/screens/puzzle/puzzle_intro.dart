import 'package:brain_crown/drawing/area_icon.dart';
import 'package:brain_crown/drawing/scales_view.dart';
import 'package:brain_crown/drawing/shapes.dart';
import 'package:brain_crown/drawing/sky_view.dart';
import 'package:brain_crown/screens/puzzle/calculation_board.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/page_body.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The rule of a puzzle in one sentence, with a moving example.
class PuzzleIntro extends StatelessWidget {
  const new({
    required this.area,
    required this.detail,
    required this.onGo,
    required this.onQuit,
    super.key,
  });

  final Area area;

  /// Such as `5 questions`.
  final String detail;
  final VoidCallback onGo;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PageBody(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Transform.translate(
            offset: const Offset(-12, 0),
            child: IconButton(
              onPressed: onQuit,
              tooltip: 'Back to home',
              iconSize: 30,
              icon: const Icon(Icons.close_rounded),
            ),
          ),
        ),
        const PageGap(),
        SizedBox(height: 230, child: PuzzleExample(area)),
        const PageGap(),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 10,
          children: [
            AreaIcon(area, colour: area.colour, size: 32),
            Flexible(
              child: Text(
                area.title,
                style: text.headlineLarge!.copyWith(color: area.colour),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          ruleOf(area),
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
        BigButton(label: 'Go', colour: area.colour, onPressed: onGo),
      ],
    );
  }
}

/// A looping example of a puzzle. It stands still at a telling moment when
/// less motion is on.
class PuzzleExample extends ConsumerStatefulWidget {
  const new(this.area, {super.key});

  final Area area;

  @override
  ConsumerState<PuzzleExample> createState() => _PuzzleExampleState();
}

class _PuzzleExampleState extends ConsumerState<PuzzleExample>
    with SingleTickerProviderStateMixin {
  /// Where the still picture is taken.
  static const _stillAt = 0.72;

  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.area == Area.visual ? 5200 : 4000),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (lessMotionOf(context, ref)) {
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
    child: switch (widget.area) {
      Area.logic => AnimatedBuilder(
        animation: _loop,
        builder: (context, _) => Center(child: _weighing(_loop.value)),
      ),
      Area.calculation => AnimatedBuilder(
        animation: _loop,
        builder: (context, _) => Center(
          child: FittedBox(
            child: SumView(
              tokens: const ['4', '+', CalculationQuestion.unknown, '=', '10'],
              gap: _loop.value > 0.45 ? '6' : '',
            ),
          ),
        ),
      ),
      Area.memory => AnimatedBuilder(
        animation: _loop,
        builder: (context, _) => _FlashingShapes(_loop.value),
      ),
      Area.visual => _ExampleSky(_loop),
    },
  );

  /// Squares are added until they balance the circle.
  Widget _weighing(double t) {
    final squares = (t * 5).floor().clamp(0, 3);
    return ScalesView(
      Scales(const Pan(shapes: [Shape.circle]), Pan(squares: squares)),
      lean: squares / 3 - 1,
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
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: i == lit ? Palette.memory : Palette.card,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Center(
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
