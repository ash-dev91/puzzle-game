import 'package:brain_crown/drawing/classic/aliens_view.dart';
import 'package:brain_crown/drawing/classic/receipt_view.dart';
import 'package:brain_crown/flow/round_clock.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/classic/typed_board.dart';
import 'package:brain_crown/widgets/tap_spot.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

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
        wasRight: _wasRight,
      ),
    );
    _typed = '';
    _wasRight = null;
  }

  void _type(String typed) {
    if (_wasRight != null) return;
    setState(() => _typed = typed);
    final answer = '${widget.task.answer}';
    if (typed.length < answer.length) return;
    setState(() => _wasRight = typed == answer);
    widget.onAnswer(typed == answer);
  }

  @override
  Widget build(BuildContext context) => OverKeypad(
    area: Area.calculation,
    typed: () => _typed,
    isOpen: widget.clock.phase == RoundPhase.answer && _wasRight == null,
    onTyped: _type,
    child: ReceiptView(
      lines: [..._printed, _line],
      taskMs: widget.clock.taskMs,
    ),
  );
}

/// Aliens on their way down, each in a lane to tap. The question is lost when
/// they land.
class AliensBoard extends StatefulWidget {
  const new({
    required this.task,
    required this.clock,
    required this.onAnswer,
    super.key,
  });

  final AliensTask task;
  final RoundClock clock;

  /// Also gets the place on the screen where the right alien is.
  final void Function(bool right, Offset winner) onAnswer;

  @override
  State<AliensBoard> createState() => _AliensBoardState();
}

class _AliensBoardState extends State<AliensBoard> {
  int? _chosen;
  bool _isOver = false;

  double get _now => widget.clock.taskMs.value;

  @override
  void initState() {
    super.initState();
    widget.clock.taskMs.addListener(_land);
  }

  @override
  void dispose() {
    widget.clock.taskMs.removeListener(_land);
    super.dispose();
  }

  void _land() {
    if (!_isOver && _now >= widget.task.landMs) _end(null);
  }

  void _end(int? chosen) {
    setState(() {
      _chosen = chosen;
      _isOver = true;
    });
    final board = context.findRenderObject()! as RenderBox;
    widget.onAnswer(
      chosen == widget.task.place,
      board.localToGlobal(AliensView.winnerOf(widget.task, board.size, _now)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final isOpen = widget.clock.phase == RoundPhase.answer && !_isOver;
    return Stack(
      fit: StackFit.expand,
      children: [
        Semantics(
          label: say(
            'The sum is ${task.sum}',
            'العملية هي ${leftToRight(task.sum)}',
          ),
          child: AliensView(
            task: task,
            taskMs: widget.clock.taskMs,
            feedbackMs: widget.clock.feedbackMs,
            isOver: _isOver,
            chosen: _chosen,
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (place, number) in task.numbers.indexed)
              Expanded(
                child: TapSpot(
                  label: say('Alien with $number', 'الفضائي صاحب $number'),
                  onTap: isOpen ? () => _end(place) : null,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
