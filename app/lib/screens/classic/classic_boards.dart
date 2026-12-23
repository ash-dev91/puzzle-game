import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/classic/balls_view.dart';
import 'package:brain_crown/drawing/classic/receipt_view.dart';
import 'package:brain_crown/drawing/classic/web_view.dart';
import 'package:brain_crown/drawing/classic/windows_view.dart';
import 'package:brain_crown/flow/round_clock.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/keypad.dart';
import 'package:brain_crown/widgets/tap_spot.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// How long the answer to [task] stays on screen, in milliseconds.
int feedbackLengthOf(ClassicTask task, {required bool right}) => switch (task) {
  SumTask() => right ? 420 : 1300,
  BallsTask() => right ? 850 : 1600,
  WindowsTask() => right ? 850 : 1700,
  // The spider needs time for its way.
  final WebTask task => WebView.runMs(task) + (right ? 300 : 900),
  _ => throw ArgumentError.value(task, 'task'),
};

/// Five lanes to tap, over the balls.
class BallsBoard extends StatefulWidget {
  const new({
    required this.task,
    required this.clock,
    required this.onAnswer,
    super.key,
  });

  final BallsTask task;
  final RoundClock clock;

  /// Also gets the place on the screen where the highest ball stops.
  final void Function(bool right, Offset winner) onAnswer;

  @override
  State<BallsBoard> createState() => _BallsBoardState();
}

class _BallsBoardState extends State<BallsBoard> {
  int? _chosen;

  void _choose(int place) {
    setState(() => _chosen = place);
    final board = context.findRenderObject()! as RenderBox;
    widget.onAnswer(
      place == widget.task.answer,
      board.localToGlobal(BallsView.winnerOf(widget.task, board.size)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final isOpen = widget.clock.phase == RoundPhase.answer && _chosen == null;
    return Stack(
      fit: StackFit.expand,
      children: [
        BallsView(
          task: task,
          taskMs: widget.clock.taskMs,
          feedbackMs: widget.clock.feedbackMs,
          isOver: _chosen != null,
          chosen: _chosen,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var place = 0; place < task.balls.length; place++)
              Expanded(
                child: TapSpot(
                  label: 'Ball ${place + 1}',
                  onTap: isOpen ? () => _choose(place) : null,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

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

/// A till that prints sums, over a number pad. It stays from question to
/// question, so that the pad stands still.
class SumsBoard extends StatefulWidget {
  const new({
    required this.task,
    required this.clock,
    required this.onAnswer,
    super.key,
  });

  final SumTask task;
  final RoundClock clock;
  final ValueChanged<bool> onAnswer;

  @override
  State<SumsBoard> createState() => _SumsBoardState();
}

class _SumsBoardState extends State<SumsBoard> {
  final List<ReceiptLine> _printed = [];
  String _typed = '';
  bool? _wasRight;

  ReceiptLine get _line => ReceiptLine(
    sum: widget.task.sum,
    answer: widget.task.answer,
    typed: _typed,
    wasRight: _wasRight,
  );

  @override
  void didUpdateWidget(SumsBoard old) {
    super.didUpdateWidget(old);
    if (old.task == widget.task) return;
    _printed.add(
      ReceiptLine(
        sum: old.task.sum,
        answer: old.task.answer,
        typed: _typed,
        // A sum that was swapped after a break has no answer.
        wasRight: _wasRight ?? false,
      ),
    );
    _typed = '';
    _wasRight = null;
  }

  /// The answer counts as soon as it has all its digits.
  void _type(String typed) {
    setState(() => _typed = typed);
    final answer = '${widget.task.answer}';
    if (typed.length < answer.length) return;
    setState(() => _wasRight = typed == answer);
    widget.onAnswer(typed == answer);
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: 16,
    children: [
      Expanded(
        child: ReceiptView(
          lines: [..._printed, _line],
          taskMs: widget.clock.taskMs,
        ),
      ),
      SizedBox(
        height: 290,
        child: Keypad(
          area: Area.calculation,
          typed: _typed,
          mostDigits: 3,
          isOpen: widget.clock.phase == RoundPhase.answer && _wasRight == null,
          onTyped: _type,
        ),
      ),
    ],
  );
}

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
