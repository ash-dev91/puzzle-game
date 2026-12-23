import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Numbers to choose from, on one row for a few and on two for more. One tap
/// is the whole answer.
class NumberRow extends StatelessWidget {
  const new({
    required this.area,
    required this.numbers,
    required this.answer,
    required this.chosen,
    required this.onChosen,
    super.key,
  });

  final Area area;
  final List<int> numbers;
  final int answer;

  /// What the player tapped, or null while they think.
  final int? chosen;

  /// Null while a tap does nothing.
  final ValueChanged<int>? onChosen;

  KeyMark _markOf(int number) {
    if (chosen == null) return KeyMark.none;
    if (number == answer) return KeyMark.right;
    return number == chosen ? KeyMark.wrong : KeyMark.none;
  }

  @override
  Widget build(BuildContext context) {
    final perRow = numbers.length > 6 ? numbers.length ~/ 2 : numbers.length;
    final style = Theme.of(context).textTheme.titleLarge!
        .copyWith(fontSize: 26);
    return Column(
      spacing: 8,
      children: [
        for (var first = 0; first < numbers.length; first += perRow)
          SizedBox(
            height: 60,
            child: Row(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final number in numbers.skip(first).take(perRow))
                  Expanded(
                    child: AnswerKey(
                      label: '$number',
                      area: area,
                      mark: _markOf(number),
                      onTap: onChosen == null ? null : () => onChosen!(number),
                      child: (ink) =>
                          Text('$number', style: style.copyWith(color: ink)),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
