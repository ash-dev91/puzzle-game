import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/data/sounds.dart';
import 'package:brain_crown/drawing/classic/cards_view.dart';
import 'package:brain_crown/drawing/classic/windows_view.dart';
import 'package:brain_crown/drawing/shapes.dart';
import 'package:brain_crown/flow/round_clock.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/tap_spot.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A house whose windows can be tapped once it is dark.
class WindowsBoard extends ConsumerStatefulWidget {
  const new({
    required this.task,
    required this.clock,
    required this.onAnswer,
    super.key,
  });

  final WindowsTask task;
  final RoundClock clock;
  final ValueChanged<bool> onAnswer;

  @override
  ConsumerState<WindowsBoard> createState() => _WindowsBoardState();
}

class _WindowsBoardState extends ConsumerState<WindowsBoard> {
  final Map<int, double> _found = {};
  int? _missed;

  bool get _isOver =>
      _missed != null || _found.length == widget.task.lit.length;

  void _tap(int place) {
    if (widget.task.lit.contains(place)) {
      setState(() => _found[place] = widget.clock.taskMs.value);
      // Every find is one note higher.
      ref.read(feedbackProvider).lightUp((_found.length - 1).clamp(0, 5));
      if (_isOver) widget.onAnswer(true);
    } else {
      setState(() => _missed = place);
      widget.onAnswer(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final isOpen = widget.clock.phase == RoundPhase.answer && !_isOver;
    return LayoutBuilder(
      builder: (context, limits) => Stack(
        fit: StackFit.expand,
        children: [
          WindowsView(
            task: task,
            taskMs: widget.clock.taskMs,
            feedbackMs: widget.clock.feedbackMs,
            // A copy, so that the picture sees the change.
            found: {..._found},
            missed: _missed,
            isOver: _isOver,
          ),
          for (var place = 0; place < task.side * task.side; place++)
            Positioned.fromRect(
              rect: WindowsView.windowOf(
                task.side,
                place,
                limits.biggest,
              ).inflate(3),
              child: TapSpot(
                label:
                    'Window ${place % task.side + 1} '
                    'on floor ${task.side - place ~/ task.side}',
                onTap: isOpen && !_found.containsKey(place)
                    ? () => _tap(place)
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}

/// Cards that turn over one by one, with a key for each shape below them.
class ShapesBoard extends ConsumerStatefulWidget {
  const new({
    required this.task,
    required this.clock,
    required this.onAnswer,
    super.key,
  });

  final ShapesTask task;
  final RoundClock clock;
  final ValueChanged<bool> onAnswer;

  @override
  ConsumerState<ShapesBoard> createState() => _ShapesBoardState();
}

class _ShapesBoardState extends ConsumerState<ShapesBoard> {
  /// When each card was found.
  final List<double> _found = [];
  Shape? _mistake;

  /// The card that turned over last.
  int? _shown;

  List<Shape> get _sequence => widget.task.sequence;

  bool get _isOver => _mistake != null || _found.length == _sequence.length;

  @override
  void initState() {
    super.initState();
    widget.clock.taskMs.addListener(_playNotes);
  }

  @override
  void dispose() {
    widget.clock.taskMs.removeListener(_playNotes);
    super.dispose();
  }

  /// Every shape has its own note.
  void _playNotes() {
    final shown = widget.task.shownAt(widget.clock.taskMs.value);
    if (shown == _shown) return;
    _shown = shown;
    if (shown == null) return;
    ref.read(feedbackProvider).play(Sound.ofShape(_sequence[shown]));
  }

  void _tap(Shape shape) {
    if (shape != _sequence[_found.length]) {
      setState(() => _mistake = shape);
      return widget.onAnswer(false);
    }
    ref.read(feedbackProvider).shapeTap(shape);
    setState(() => _found.add(widget.clock.taskMs.value));
    if (_isOver) widget.onAnswer(true);
  }

  @override
  Widget build(BuildContext context) {
    final isOpen = widget.clock.phase == RoundPhase.answer && !_isOver;
    return Column(
      spacing: 14,
      children: [
        Expanded(
          child: CardsView(
            task: widget.task,
            taskMs: widget.clock.taskMs,
            feedbackMs: widget.clock.feedbackMs,
            // A copy, so that the picture sees the change.
            found: [..._found],
            isOver: _isOver,
          ),
        ),
        for (var row = 0; row < 2; row++)
          SizedBox(
            height: 84,
            child: Row(
              spacing: 12,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final shape in Shape.values.skip(row * 3).take(3))
                  Expanded(child: _key(shape, isOpen: isOpen)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _key(Shape shape, {required bool isOpen}) {
    final mark = shape == _mistake
        ? KeyMark.wrong
        : _mistake != null && shape == _sequence[_found.length]
        ? KeyMark.right
        : KeyMark.none;
    return AnswerKey(
      label: shape.name,
      area: Area.memory,
      radius: 22,
      mark: mark,
      onTap: isOpen ? () => _tap(shape) : null,
      child: (ink) => ShapeIcon(
        shape,
        size: 54,
        colour: mark == KeyMark.none ? shape.colour : ink,
      ),
    );
  }
}
