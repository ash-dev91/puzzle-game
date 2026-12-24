import 'package:brain_crown/flow/question_clock.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/keypad.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// A sum with a gap, and a keypad to fill it.
class CalculationBoard extends StatefulWidget {
  const new({
    required this.question,
    required this.phase,
    required this.onAnswer,
    required this.ask,
    super.key,
  });

  final CalculationQuestion question;
  final QuestionPhase phase;
  final ValueChanged<bool> onAnswer;

  /// What to do now.
  final Widget ask;

  @override
  State<CalculationBoard> createState() => _CalculationBoardState();
}

class _CalculationBoardState extends State<CalculationBoard> {
  static const _mostDigits = 3;

  String _typed = '';

  bool get _isOpen => widget.phase == QuestionPhase.answer;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 12,
    children: [
      widget.ask,
      Expanded(
        child: Calculator(
          display: SumView(
            tokens: widget.question.tokens,
            gap: _isOpen ? _typed : '${widget.question.answer}',
            isSolved: widget.phase == QuestionPhase.feedback,
          ),
          below: TypedBefore(
            _isOpen || _typed == '${widget.question.answer}' ? '' : _typed,
          ),
          keys: Keypad(
            area: Area.calculation,
            typed: () => _typed,
            mostDigits: _mostDigits,
            isOpen: _isOpen,
            onTyped: (typed) => setState(() => _typed = typed),
            onSubmit: () =>
                widget.onAnswer(int.parse(_typed) == widget.question.answer),
          ),
        ),
      ),
    ],
  );
}

/// The sum, with [gap] or a question mark in the box.
class SumView extends StatelessWidget {
  const new({
    required this.tokens,
    required this.gap,
    this.isSolved = false,
    super.key,
  });

  final List<String> tokens;
  final String gap;

  /// Whether [gap] is the answer, after the question.
  final bool isSolved;

  static final _isNumber = RegExp(r'^\d+$');

  @override
  Widget build(BuildContext context) {
    final style = plainStyle(38, Palette.ink);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        for (final token in tokens)
          if (token == CalculationQuestion.unknown)
            Pop(
              trigger: (gap, isSolved),
              size: isSolved ? 0.2 : 0.08,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                constraints: const BoxConstraints(minWidth: 68, minHeight: 72),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Palette.calculation.withValues(
                    alpha: isSolved ? 1 : 0,
                  ),
                  border: Border.all(color: Palette.calculation, width: 4),
                ),
                child: Text(
                  gap.isEmpty ? '?' : gap,
                  style: style.copyWith(
                    color: isSolved ? Palette.ink : const Color(0xFFC4345A),
                  ),
                  semanticsLabel: gap.isEmpty
                      ? say('missing number', 'العدد الناقص')
                      : null,
                ),
              ),
            )
          else
            Text(
              token,
              style: _isNumber.hasMatch(token)
                  ? style
                  : style.copyWith(color: Palette.quietInk),
            ),
      ],
    );
  }
}
