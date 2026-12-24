import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/data/sounds.dart';
import 'package:brain_crown/drawing/classic/boxes_view.dart';
import 'package:brain_crown/drawing/classic/cards_view.dart';
import 'package:brain_crown/drawing/classic/phone_view.dart';
import 'package:brain_crown/drawing/classic/windows_view.dart';
import 'package:brain_crown/drawing/shapes.dart';
import 'package:brain_crown/flow/round_clock.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/classic/typed_board.dart';
import 'package:brain_crown/theme.dart';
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
                label: say(
                  'Window ${place % task.side + 1} '
                      'on floor ${task.side - place ~/ task.side}',
                  'النافذة ${place % task.side + 1} '
                      'في الطابق ${task.side - place ~/ task.side}',
                ),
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
      label: shape.title,
      area: Area.memory,
      mark: mark,
      onTap: isOpen ? () => _tap(shape) : null,
      child: (ink) => ShapeIcon(
        shape,
        size: 54,
        colour: mark == KeyMark.none ? shape.onPaper : ink,
      ),
    );
  }
}

/// A phone that rings while its number shows, over a number pad.
class PhoneBoard extends ConsumerStatefulWidget {
  const new({
    required this.task,
    required this.clock,
    required this.onAnswer,
    super.key,
  });

  final PhoneTask task;
  final RoundClock clock;
  final ValueChanged<bool> onAnswer;

  @override
  ConsumerState<PhoneBoard> createState() => _PhoneBoardState();
}

class _PhoneBoardState extends ConsumerState<PhoneBoard> {
  /// How often the phone rang for this number.
  int _rings = 0;

  @override
  void initState() {
    super.initState();
    widget.clock.taskMs.addListener(_ring);
  }

  @override
  void didUpdateWidget(PhoneBoard old) {
    super.didUpdateWidget(old);
    if (old.task != widget.task) _rings = 0;
  }

  @override
  void dispose() {
    widget.clock.taskMs.removeListener(_ring);
    super.dispose();
  }

  void _ring() {
    final now = widget.clock.taskMs.value;
    // A last ring would run on into the dark.
    final isLate = now > widget.task.showMs - PhoneView.ringMs / 2;
    if (isLate || now < _rings * PhoneView.ringMs) return;
    _rings++;
    ref.read(feedbackProvider).play(Sound.ring);
  }

  @override
  Widget build(BuildContext context) => TypedBoard(
    task: widget.task,
    answer: widget.task.digits,
    keepsZeros: true,
    clock: widget.clock,
    onAnswer: widget.onAnswer,
    picture: (typed, wasRight) => PhoneView(
      task: widget.task,
      taskMs: widget.clock.taskMs,
      feedbackMs: widget.clock.feedbackMs,
      typed: typed,
      wasRight: wasRight,
    ),
  );
}

/// A stack of boxes to build again, with a key for each colour below it.
class BoxesBoard extends ConsumerStatefulWidget {
  const new({
    required this.task,
    required this.clock,
    required this.onAnswer,
    super.key,
  });

  final BoxesTask task;
  final RoundClock clock;
  final ValueChanged<bool> onAnswer;

  @override
  ConsumerState<BoxesBoard> createState() => _BoxesBoardState();
}

class _BoxesBoardState extends ConsumerState<BoxesBoard> {
  /// When each box was found.
  final List<double> _found = [];
  Tint? _mistake;

  List<Tint> get _boxes => widget.task.boxes;

  bool get _isOver => _mistake != null || _found.length == _boxes.length;

  void _tap(Tint tint) {
    if (tint != _boxes[_found.length]) {
      setState(() => _mistake = tint);
      return widget.onAnswer(false);
    }
    ref.read(feedbackProvider).thud();
    setState(() => _found.add(widget.clock.taskMs.value));
    if (_isOver) widget.onAnswer(true);
  }

  KeyMark _markOf(Tint tint) {
    if (_mistake == null) return KeyMark.none;
    if (tint == _mistake) return KeyMark.wrong;
    return tint == _boxes[_found.length] ? KeyMark.right : KeyMark.none;
  }

  @override
  Widget build(BuildContext context) {
    final isOpen = widget.clock.phase == RoundPhase.answer && !_isOver;
    return Column(
      spacing: 14,
      children: [
        Expanded(
          child: BoxesView(
            task: widget.task,
            taskMs: widget.clock.taskMs,
            feedbackMs: widget.clock.feedbackMs,
            // A copy, so that the picture sees the change.
            found: [..._found],
            mistake: _mistake,
            isOver: _isOver,
          ),
        ),
        SizedBox(
          height: 76,
          child: Row(
            spacing: widget.task.colours.length > 4 ? 7 : 12,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final tint in widget.task.colours)
                Expanded(
                  child: AnswerKey(
                    label: tint.title,
                    area: Area.memory,
                    mark: _markOf(tint),
                    onTap: isOpen ? () => _tap(tint) : null,
                    child: (_) => Padding(
                      padding: const EdgeInsets.all(6),
                      child: FittedBox(child: BoxIcon(tint, size: 50)),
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
