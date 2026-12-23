import 'package:brain_crown/flow/question_clock.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/keypad.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// A number to read, and then a keypad to type it from memory.
class NumberBoard extends StatefulWidget {
  const new({
    required this.question,
    required this.phase,
    required this.onAnswer,
    super.key,
  });

  final NumberQuestion question;
  final QuestionPhase phase;
  final ValueChanged<bool> onAnswer;

  @override
  State<NumberBoard> createState() => _NumberBoardState();
}

class _NumberBoardState extends State<NumberBoard> {
  String _typed = '';

  @override
  Widget build(BuildContext context) {
    final question = widget.question;
    final isShown = widget.phase == QuestionPhase.show;
    final isOpen = widget.phase == QuestionPhase.answer;
    return Column(
      spacing: 16,
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Entrance(
                  key: ValueKey(widget.phase),
                  duration: const Duration(milliseconds: 260),
                  from: Offset.zero,
                  scaleFrom: 0.8,
                  curve: const Springy(),
                  child: Pop(
                    trigger: _typed,
                    size: 0.05,
                    child: switch (widget.phase) {
                      QuestionPhase.show => NumberLine(question.digits),
                      QuestionPhase.answer => NumberLine(
                        _typed,
                        count: question.digits.length,
                      ),
                      QuestionPhase.feedback => NumberLine(
                        question.answer,
                        typed: _typed,
                      ),
                    },
                  ),
                ),
              ),
              TypedBefore(
                isShown || isOpen || _typed == question.answer
                    ? ''
                    : NumberQuestion.grouped(_typed),
              ),
            ],
          ),
        ),
        Flexible(
          flex: 3,
          child: AnimatedOpacity(
            opacity: isShown ? 0.45 : 1,
            duration: const Duration(milliseconds: 150),
            child: Keypad(
              area: Area.memory,
              typed: () => _typed,
              mostDigits: question.digits.length,
              isOpen: isOpen,
              keepsZeros: true,
              onTyped: (typed) => setState(() => _typed = typed),
              onSubmit: () => widget.onAnswer(_typed == question.answer),
            ),
          ),
        ),
      ],
    );
  }
}

/// A number in short groups, like a phone number. Places that are still empty
/// up to [count] show as dots.
class NumberLine extends StatelessWidget {
  const new(this.digits, {this.count, this.typed, super.key});

  final String digits;
  final int? count;

  /// What the player typed. Digits that differ from it stand out.
  final String? typed;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.headlineLarge!
        .copyWith(fontSize: 46, letterSpacing: 2);
    final length = count ?? digits.length;
    final places = NumberQuestion.grouped(digits.padRight(length, '·'));
    var place = 0;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text.rich(
        TextSpan(
          children: [
            for (final letter in places.split(''))
              if (letter == ' ')
                const TextSpan(text: ' ')
              else
                TextSpan(text: letter, style: _styleAt(place++)),
          ],
        ),
        style: style,
        semanticsLabel: digits.isEmpty
            ? 'Nothing typed yet'
            : digits.split('').join(' '),
      ),
    );
  }

  TextStyle _styleAt(int place) {
    if (place >= digits.length) return const TextStyle(color: Palette.unlit);
    final typed = this.typed;
    if (typed == null) return const TextStyle();
    final isRight = place < typed.length && typed[place] == digits[place];
    return TextStyle(color: isRight ? Palette.text : Palette.memory);
  }
}
