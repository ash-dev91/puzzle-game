import 'package:brain_crown/drawing/classic/clocks_view.dart';
import 'package:brain_crown/drawing/classic/receipt_view.dart';
import 'package:brain_crown/flow/round_clock.dart';
import 'package:brain_crown/widgets/keypad.dart';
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

  /// The answer counts as soon as it has all its digits.
  void _type(String typed) {
    if (_wasRight != null) return;
    setState(() => _typed = typed);
    final answer = '${widget.task.answer}';
    if (typed.length < answer.length) return;
    setState(() => _wasRight = typed == answer);
    widget.onAnswer(typed == answer);
  }

  @override
  Widget build(BuildContext context) => _OverKeypad(
    typed: () => _typed,
    isOpen: widget.clock.phase == RoundPhase.answer && _wasRight == null,
    onTyped: _type,
    child: ReceiptView(
      lines: [..._printed, _line],
      taskMs: widget.clock.taskMs,
    ),
  );
}

/// Two clocks over a number pad. The pad stands still from question to
/// question.
class ClocksBoard extends StatefulWidget {
  const new({
    required this.task,
    required this.clock,
    required this.onAnswer,
    super.key,
  });

  final ClocksTask task;
  final RoundClock clock;
  final ValueChanged<bool> onAnswer;

  @override
  State<ClocksBoard> createState() => _ClocksBoardState();
}

class _ClocksBoardState extends State<ClocksBoard> {
  String _typed = '';
  bool? _wasRight;

  @override
  void didUpdateWidget(ClocksBoard old) {
    super.didUpdateWidget(old);
    if (old.task == widget.task) return;
    _typed = '';
    _wasRight = null;
  }

  /// The answer counts as soon as it has all its digits.
  void _type(String typed) {
    if (_wasRight != null) return;
    setState(() => _typed = typed);
    final answer = '${widget.task.answer}';
    if (typed.length < answer.length) return;
    setState(() => _wasRight = typed == answer);
    widget.onAnswer(typed == answer);
  }

  @override
  Widget build(BuildContext context) => _OverKeypad(
    typed: () => _typed,
    isOpen: widget.clock.phase == RoundPhase.answer && _wasRight == null,
    onTyped: _type,
    child: ClocksView(
      task: widget.task,
      taskMs: widget.clock.taskMs,
      feedbackMs: widget.clock.feedbackMs,
      typed: _typed,
      wasRight: _wasRight,
    ),
  );
}

/// A picture with a number pad below it, which leaves more room for the
/// picture on a small phone.
class _OverKeypad extends StatelessWidget {
  const new({
    required this.typed,
    required this.isOpen,
    required this.onTyped,
    required this.child,
  });

  final ValueGetter<String> typed;
  final bool isOpen;
  final ValueChanged<String> onTyped;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, limits) => Column(
      spacing: 16,
      children: [
        Expanded(child: child),
        SizedBox(
          height: (limits.maxHeight * 0.52).clamp(200, 290),
          child: Keypad(
            area: Area.calculation,
            typed: typed,
            mostDigits: 3,
            isOpen: isOpen,
            onTyped: onTyped,
          ),
        ),
      ],
    ),
  );
}
