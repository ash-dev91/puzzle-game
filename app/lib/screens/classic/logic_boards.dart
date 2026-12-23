import 'dart:math';

import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/classic/slider_view.dart';
import 'package:brain_crown/drawing/classic/web_view.dart';
import 'package:brain_crown/drawing/scene_painter.dart';
import 'package:brain_crown/flow/round_clock.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/motion.dart';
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
                      child: (ink) => Text(
                        '${thread + 1}',
                        style: Theme.of(context).textTheme.titleLarge!
                            .copyWith(fontSize: 26, color: ink),
                      ),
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
        label: 'The finished picture, ${widget.task.scene.name}',
        child: AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CustomPaint(painter: ScenePainter(widget.task.scene)),
          ),
        ),
      ),
      SizedBox(
        width: 130,
        height: 56,
        child: AnswerKey(
          label: 'Skip',
          area: Area.logic,
          onTap: _isOpen ? _skip : null,
          child: (ink) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              Text(
                'Skip',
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
          Semantics(label: 'Place ${place + 1} is empty')
        else
          Semantics(
            button: true,
            enabled: _isOpen && SliderTask.canSlide(_tiles, place),
            label: 'Place ${place + 1} has tile ${tile + 1}',
            onTap: _isOpen && SliderTask.canSlide(_tiles, place)
                ? () => _slide(place)
                : null,
          ),
    ],
  );
}
