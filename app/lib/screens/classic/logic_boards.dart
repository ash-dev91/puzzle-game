import 'dart:math';

import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/classic/odd_view.dart';
import 'package:brain_crown/drawing/classic/slider_view.dart';
import 'package:brain_crown/drawing/classic/web_view.dart';
import 'package:brain_crown/drawing/scales_view.dart';
import 'package:brain_crown/drawing/scene_painter.dart';
import 'package:brain_crown/drawing/shapes.dart';
import 'package:brain_crown/flow/round_clock.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/direction.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/number_pad.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_crown/widgets/tap_spot.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The web, with a number under each thread.
class WebBoard extends StatefulWidget {
  const new({
    required this.task,
    required this.clock,
    required this.onAnswer,
    super.key,
  });

  final WebTask task;
  final RoundClock clock;
  final ValueChanged<bool> onAnswer;

  @override
  State<WebBoard> createState() => _WebBoardState();
}

class _WebBoardState extends State<WebBoard> {
  int? _chosen;

  void _choose(int thread) {
    setState(() => _chosen = thread);
    widget.onAnswer(thread == widget.task.answer);
  }

  KeyMark _markOf(int thread) {
    if (_chosen == null) return KeyMark.none;
    if (thread == widget.task.answer) return KeyMark.right;
    return thread == _chosen ? KeyMark.wrong : KeyMark.none;
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final isOpen = widget.clock.phase == RoundPhase.answer && _chosen == null;
    return Column(
      spacing: 8,
      children: [
        Expanded(
          child: WebView(
            task: task,
            taskMs: widget.clock.taskMs,
            feedbackMs: widget.clock.feedbackMs,
            isOver: _chosen != null,
          ),
        ),
        SizedBox(
          height: 64,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var thread = 0; thread < task.threads; thread++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: AnswerKey(
                      label: '${thread + 1}',
                      area: Area.logic,
                      mark: _markOf(thread),
                      // It jumps when the spider arrives.
                      popDelay: Duration(milliseconds: WebView.runMs(task)),
                      onTap: isOpen ? () => _choose(thread) : null,
                      child: (ink) =>
                          Text('${thread + 1}', style: plainStyle(24, ink)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Tiles that slide after a tap, or under a finger. A picture that is too
/// hard can be skipped, which counts as wrong.
class SliderBoard extends ConsumerStatefulWidget {
  const new({
    required this.task,
    required this.clock,
    required this.onAnswer,
    super.key,
  });

  final SliderTask task;
  final RoundClock clock;
  final ValueChanged<bool> onAnswer;

  @override
  ConsumerState<SliderBoard> createState() => _SliderBoardState();
}

class _SliderBoardState extends ConsumerState<SliderBoard> {
  static const int _side = SliderTask.side;

  /// A finger that moved less than this was only a tap, in tiles.
  static const _tapReach = 0.12;

  /// From here on a tile that is let go slides on by itself, in tiles.
  static const _enough = 0.35;

  late List<int> _tiles = widget.task.tiles;
  bool _isOver = false;

  /// The place where the finger took hold of a tile that can slide.
  int? _grip;
  Offset _gripAt = Offset.zero;

  /// How far the finger has moved that tile towards the hole, from 0 to 1.
  double _pull = 0;

  bool get _isOpen => widget.clock.phase == RoundPhase.answer && !_isOver;

  /// The way from [place] to the hole, one tile long.
  Offset _wayFrom(int place) {
    final hole = _tiles.indexOf(SliderTask.hole);
    return Offset(
      (hole % _side - place % _side).sign.toDouble(),
      (hole ~/ _side - place ~/ _side).sign.toDouble(),
    );
  }

  /// The tiles that move when the one at [place] slides.
  Set<int> _pushedFrom(int place) {
    final after = SliderTask.after(_tiles, place);
    return {
      for (final (at, tile) in _tiles.indexed)
        if (after[at] != tile && tile != SliderTask.hole) tile,
    };
  }

  void _slide(int place) {
    ref.read(feedbackProvider).tap();
    setState(() {
      _tiles = SliderTask.after(_tiles, place);
      _isOver = SliderTask.isSolved(_tiles);
    });
    if (_isOver) widget.onAnswer(true);
  }

  void _skip() {
    setState(() => _isOver = true);
    widget.onAnswer(false);
  }

  /// The place at [position], or null on the frame.
  int? _placeAt(Offset position, Size size) {
    final frame = SliderView.frameOf(size);
    final tile = (size.width - 2 * frame) / _side;
    final column = ((position.dx - frame) / tile).floor();
    final row = ((position.dy - frame) / tile).floor();
    final isInside = column >= 0 && column < _side && row >= 0 && row < _side;
    return isInside ? row * _side + column : null;
  }

  void _take(Offset position, Size size) {
    final place = _placeAt(position, size);
    if (!_isOpen || place == null || !SliderTask.canSlide(_tiles, place)) {
      return;
    }
    setState(() {
      _grip = place;
      _gripAt = position;
      _pull = 0;
    });
  }

  void _drag(Offset position, Size size) {
    if (_grip case final grip? when _isOpen) {
      final way = _wayFrom(grip);
      final moved = (position - _gripAt) / (size.width / _side);
      setState(
        () => _pull = (moved.dx * way.dx + moved.dy * way.dy).clamp(0, 1),
      );
    }
  }

  void _letGo({bool slides = true}) {
    final (grip, pull) = (_grip, _pull);
    if (grip == null) return;
    setState(() {
      _grip = null;
      _pull = 0;
    });
    if (!_isOpen || !slides) return;
    if (pull < _tapReach || pull > _enough) _slide(grip);
  }

  static const double _smallGoal = 80;
  static const double _largeGoal = 168;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, limits) {
      const gap = 18.0;
      final goal = (limits.maxHeight - limits.maxWidth - gap).clamp(
        _smallGoal,
        _largeGoal,
      );
      final tray = min(limits.maxWidth, limits.maxHeight - gap - goal);
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: gap,
        children: [
          SizedBox(height: goal, child: _goal(context)),
          SizedBox.square(dimension: tray, child: _tray(Size.square(tray))),
        ],
      );
    },
  );

  /// The finished picture, and a way out.
  Widget _goal(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 20,
    children: [
      Semantics(
        image: true,
        label: finishedPicture(widget.task.scene),
        child: AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CustomPaint(painter: ScenePainter(widget.task.scene)),
          ),
        ),
      ),
      SizedBox(
        width: 130,
        height: 56,
        child: AnswerKey(
          label: say('Skip', 'تخطٍّ'),
          area: Area.logic,
          onTap: _isOpen ? _skip : null,
          child: (ink) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              Text(
                say('Skip', 'تخطٍّ'),
                style: Theme.of(context).textTheme.titleMedium!
                    .copyWith(color: ink),
              ),
              Icon(Icons.skip_next_rounded, color: ink),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _tray(Size size) {
    final grip = _grip;
    return Listener(
      onPointerDown: (finger) => _take(finger.localPosition, size),
      onPointerMove: (finger) => _drag(finger.localPosition, size),
      onPointerUp: (_) => _letGo(),
      onPointerCancel: (_) => _letGo(slides: false),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Pop(
            trigger: _isOver && SliderTask.isSolved(_tiles) ? true : null,
            size: 0.05,
            child: SliderView(
              scene: widget.task.scene,
              tiles: _isOver ? SliderTask.solved : _tiles,
              isWhole: _isOver,
              pulled: grip == null ? const {} : _pushedFrom(grip),
              pull: grip == null ? Offset.zero : _wayFrom(grip) * _pull,
            ),
          ),
          _spokenPlaces(),
        ],
      ),
    );
  }

  /// What a screen reader says and taps.
  Widget _spokenPlaces() => GridView.count(
    crossAxisCount: _side,
    padding: EdgeInsets.zero,
    physics: const NeverScrollableScrollPhysics(),
    children: [
      for (final (place, tile) in _tiles.indexed)
        if (tile == SliderTask.hole)
          Semantics(
            label: say(
              'Place ${place + 1} is empty',
              'المكان ${place + 1} فارغ',
            ),
          )
        else
          Semantics(
            button: true,
            enabled: _isOpen && SliderTask.canSlide(_tiles, place),
            label: say(
              'Place ${place + 1} has tile ${tile + 1}',
              'في المكان ${place + 1} القطعة ${tile + 1}',
            ),
            onTap: _isOpen && SliderTask.canSlide(_tiles, place)
                ? () => _slide(place)
                : null,
          ),
    ],
  );
}

/// Level scales, the shape that is asked for and its weight to choose.
class WeightsBoard extends StatefulWidget {
  const new({
    required this.task,
    required this.clock,
    required this.onAnswer,
    super.key,
  });

  final WeightsTask task;
  final RoundClock clock;
  final ValueChanged<bool> onAnswer;

  @override
  State<WeightsBoard> createState() => _WeightsBoardState();
}

class _WeightsBoardState extends State<WeightsBoard> {
  bool _isOver = false;

  void _answer(bool right) {
    setState(() => _isOver = true);
    widget.onAnswer(right);
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    return Column(
      spacing: 12,
      children: [
        Expanded(
          child: PictureFrame(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Column(
              children: [
                for (final scales in task.scales)
                  Expanded(child: Center(child: SwingingScales(scales))),
              ],
            ),
          ),
        ),
        _Weight(task, isShown: _isOver),
        NumberPad(
          area: Area.logic,
          answer: task.answer,
          isOpen: widget.clock.phase == RoundPhase.answer && !_isOver,
          isOver: _isOver,
          onAnswer: _answer,
        ),
      ],
    );
  }
}

/// The shape that is asked for. After the answer it has its weight, next to
/// the weights that lead to it.
class _Weight extends StatelessWidget {
  const new(this.task, {required this.isShown});

  final WeightsTask task;
  final bool isShown;

  @override
  Widget build(BuildContext context) {
    final style = plainStyle(28, Palette.ink);
    return Semantics(
      label: isShown
          ? [
              for (final MapEntry(key: shape, value: weight)
                  in task.weights.entries)
                say(
                  'One ${shape.name} weighs $weight',
                  'وزن ال${shape.title} $weight',
                ),
            ].join(comma)
          : say(
              'How much does one ${task.asked.name} weigh?',
              'كم وزن ال${task.asked.title}؟',
            ),
      excludeSemantics: true,
      child: PaperCard(
        hasCorners: false,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
        child: SizedBox(
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                if (isShown)
                  for (final MapEntry(key: shape, value: weight)
                      in task.weights.entries)
                    if (shape != task.asked) ...[
                      ShapeIcon(
                        shape,
                        size: 34,
                        colour: shape.colour,
                        hasEdge: true,
                      ),
                      Text(
                        '= $weight',
                        style: plainStyle(20, Palette.quietInk),
                      ),
                      const SizedBox(width: 4),
                    ],
                ShapeIcon(
                  task.asked,
                  size: 46,
                  colour: task.asked.colour,
                  hasEdge: true,
                ),
                Text('=', style: style),
                Pop(
                  trigger: isShown ? true : null,
                  size: 0.3,
                  child: Text(isShown ? '${task.answer}' : '?', style: style),
                ),
                ShapeIcon(
                  Shape.square,
                  size: 40,
                  colour: Shape.square.colour,
                  hasEdge: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Five pictures, of which one breaks the rule. It jumps out of line after
/// the answer, with the rule below.
class OddBoard extends StatefulWidget {
  const new({
    required this.task,
    required this.clock,
    required this.onAnswer,
    super.key,
  });

  final OddTask task;
  final RoundClock clock;
  final ValueChanged<bool> onAnswer;

  @override
  State<OddBoard> createState() => _OddBoardState();
}

class _OddBoardState extends State<OddBoard> {
  static const double _gap = 12;

  /// Room for the rule below the pictures.
  static const double _ruleHeight = 64;

  /// Where the pictures stand on a high board, and on a low one.
  static const _tall = [
    [0, 1],
    [2],
    [3, 4],
  ];
  static const _wide = [
    [0, 1, 2],
    [3, 4],
  ];

  int? _chosen;

  void _choose(int place) {
    setState(() => _chosen = place);
    widget.onAnswer(place == widget.task.answer);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, limits) {
      double sideOf(List<List<int>> rows) => min(
        (limits.maxWidth - _gap * (rows.first.length - 1)) / rows.first.length,
        (limits.maxHeight - _ruleHeight - _gap * rows.length) / rows.length,
      );
      final rows = sideOf(_tall) > sideOf(_wide) ? _tall : _wide;
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: _gap,
        children: [
          for (final places in rows)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: _gap,
              children: [
                for (final place in places)
                  SizedBox.square(dimension: sideOf(rows), child: _card(place)),
              ],
            ),
          SizedBox(
            height: _ruleHeight,
            child: _chosen == null
                ? null
                : Entrance(
                    delay: const Duration(milliseconds: 200),
                    duration: const Duration(milliseconds: 260),
                    child: Center(child: _Rule(widget.task)),
                  ),
          ),
        ],
      );
    },
  );

  Widget _card(int place) {
    final task = widget.task;
    final picture = task.pictures[place];
    final isOpen = widget.clock.phase == RoundPhase.answer && _chosen == null;
    final isOver = _chosen != null;
    final isOdd = place == task.answer;
    return Entrance(
      delay: Duration(milliseconds: 60 * place),
      duration: const Duration(milliseconds: 300),
      from: Offset.zero,
      scaleFrom: 0.6,
      curve: const Springy(8),
      child: Shake(
        trigger: place == _chosen && !isOdd ? true : null,
        child: Glide(
          value: isOver ? 1 : 0,
          duration: const Duration(milliseconds: 520),
          curve: Curves.linear,
          builder: (context, t) => Transform.translate(
            offset: Offset(0, isOdd ? -14 * const Springy(9).transform(t) : 0),
            child: Transform.rotate(
              angle: isOdd ? 0.16 * sin(3 * pi * t) * (1 - t) : 0,
              child: Opacity(
                opacity: isOdd || place == _chosen ? 1 : 1 - 0.55 * t,
                child: TapSpot(
                  label: OddPictureView.describe(picture),
                  onTap: isOpen ? () => _choose(place) : null,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Palette.paper,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: !isOver
                            ? Palette.darkMetal
                            : isOdd
                            ? Palette.right
                            : place == _chosen
                            ? Palette.wrongOnPaper
                            : Palette.darkMetal,
                        width: isOver && (isOdd || place == _chosen) ? 5 : 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF8E8FA6),
                          offset: Offset(0, isOdd ? 3 + 9 * t : 3),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: OddPictureView(picture),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Why the odd picture doesn't belong.
class _Rule extends StatelessWidget {
  const new(this.task);

  final OddTask task;

  String get _words {
    final odd = task.pictures[task.answer];
    return switch (task.rule) {
      OddRule.shape => say(
        'The other four have the same shape',
        'للأربعة الأخرى الشكل نفسه',
      ),
      OddRule.colour => say(
        'The other four have the same colour',
        'للأربعة الأخرى اللون نفسه',
      ),
      OddRule.turned => say(
        'It is a mirror picture of the others',
        'هو صورة معكوسة للأشكال الأخرى',
      ),
      OddRule.pairs => say(
        'The other ${odd.form.name}s are ${_twinOf(odd).tint.name}',
        '${odd.form.plural} الأخرى ${_twinOf(odd).tint.ofMany}',
      ),
      OddRule.dots => say(
        'It has ${odd.dots} dots and ${odd.form.corners} corners',
        'عدد نقاطه ${odd.dots} وعدد زواياه ${odd.form.corners}',
      ),
      OddRule.mirrored => say(
        'It is a mirror picture of the other ${odd.tint.name} ones',
        'هو صورة معكوسة للأشكال ال${odd.tint.ofMany} الأخرى',
      ),
    };
  }

  /// Another picture with the same shape as the [odd] one.
  OddPicture _twinOf(OddPicture odd) => task.pictures.firstWhere(
    (one) => one.form == odd.form && one.tint != odd.tint,
  );

  @override
  Widget build(BuildContext context) => PaperCard(
    hasCorners: false,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
    child: InWords(
      child: Text(
        _words,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
          color: Palette.ink,
          fontWeight: FontWeight.w500,
          height: 1.2,
        ),
      ),
    ),
  );
}
