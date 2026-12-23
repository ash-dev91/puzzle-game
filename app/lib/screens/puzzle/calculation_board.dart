import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/flow/question_clock.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A sum with a gap, and a keypad to fill it.
class CalculationBoard extends ConsumerStatefulWidget {
  const new({
    required this.question,
    required this.phase,
    required this.onAnswer,
    super.key,
  });

  final CalculationQuestion question;
  final QuestionPhase phase;
  final ValueChanged<bool> onAnswer;

  @override
  ConsumerState<CalculationBoard> createState() => _CalculationBoardState();
}

class _CalculationBoardState extends ConsumerState<CalculationBoard> {
  static const _mostDigits = 3;

  String _typed = '';

  bool get _isOpen => widget.phase == QuestionPhase.answer;

  void _type(String digit) {
    ref.read(feedbackProvider).tap();
    if (_typed.length == _mostDigits) return;
    setState(() => _typed = _typed == '0' ? digit : _typed + digit);
  }

  void _clear() {
    ref.read(feedbackProvider).tap();
    setState(() => _typed = '');
  }

  void _submit() =>
      widget.onAnswer(int.parse(_typed) == widget.question.answer);

  @override
  Widget build(BuildContext context) => Column(
    spacing: 16,
    children: [
      Expanded(
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SumView(
              tokens: widget.question.tokens,
              gap: _isOpen ? _typed : '${widget.question.answer}',
            ),
          ),
        ),
      ),
      Flexible(
        flex: 3,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 330),
          child: Column(
            spacing: 10,
            children: [
              for (final digits in const ['123', '456', '789'])
                _row([for (final digit in digits.split('')) _digit(digit)]),
              _row([
                _key(
                  label: 'Clear',
                  size: 18,
                  onTap: _typed.isEmpty ? null : _clear,
                ),
                _digit('0'),
                _key(
                  label: 'OK',
                  size: 22,
                  lit: _typed.isNotEmpty,
                  onTap: _typed.isEmpty ? null : _submit,
                ),
              ]),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _row(List<Widget> keys) => Expanded(
    child: Row(
      spacing: 10,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final key in keys) Expanded(child: key)],
    ),
  );

  Widget _digit(String digit) =>
      _key(label: digit, size: 28, onTap: () => _type(digit));

  Widget _key({
    required String label,
    required double size,
    required VoidCallback? onTap,
    bool lit = false,
  }) => AnswerKey(
    label: label,
    area: Area.calculation,
    lit: lit,
    radius: 20,
    onTap: _isOpen ? onTap : null,
    child: (ink) => Text(
      label,
      style: Theme.of(context).textTheme.titleLarge!.copyWith(
        fontSize: size,
        color: onTap == null ? Palette.quietText : ink,
      ),
    ),
  );
}

/// The sum, with [gap] or a question mark in the box.
class SumView extends StatelessWidget {
  const new({required this.tokens, required this.gap, super.key});

  final List<String> tokens;
  final String gap;

  static final _isNumber = RegExp(r'^\d+$');

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.headlineLarge!
        .copyWith(fontSize: 38);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        for (final token in tokens)
          if (token == CalculationQuestion.unknown)
            Container(
              constraints: const BoxConstraints(minWidth: 68, minHeight: 72),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Palette.calculation, width: 4),
              ),
              child: Text(
                gap.isEmpty ? '?' : gap,
                style: style.copyWith(color: Palette.calculation),
                semanticsLabel: gap.isEmpty ? 'missing number' : null,
              ),
            )
          else
            Text(
              token,
              style: _isNumber.hasMatch(token)
                  ? style
                  : style.copyWith(color: Palette.quietText),
            ),
      ],
    );
  }
}
