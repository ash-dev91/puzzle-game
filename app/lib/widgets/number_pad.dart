import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// The one-tap pad from 1 to 12 in Logic and Visual.
class NumberPad extends StatefulWidget {
  const new({
    required this.area,
    required this.answer,
    required this.isOpen,
    required this.isOver,
    required this.onAnswer,
    super.key,
  });

  final Area area;
  final int answer;

  /// Whether the player may answer now.
  final bool isOpen;

  /// Whether the right answer is on show.
  final bool isOver;

  final ValueChanged<bool> onAnswer;

  @override
  State<NumberPad> createState() => _NumberPadState();
}

class _NumberPadState extends State<NumberPad> {
  int? _chosen;

  void _choose(int number) {
    setState(() => _chosen = number);
    widget.onAnswer(number == widget.answer);
  }

  KeyMark _markOf(int number) {
    if (!widget.isOver) return KeyMark.none;
    if (number == widget.answer) return KeyMark.right;
    return number == _chosen ? KeyMark.wrong : KeyMark.none;
  }

  Widget _key(int number) => Expanded(
    child: AnswerKey(
      label: '$number',
      area: widget.area,
      mark: _markOf(number),
      onTap: widget.isOpen ? () => _choose(number) : null,
      child: (ink) => Text(
        '$number',
        style: Theme.of(context).textTheme.titleLarge!
            .copyWith(fontSize: 24, color: ink),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: widget.isOpen || widget.isOver ? 1 : 0.45,
    duration: const Duration(milliseconds: 150),
    child: Column(
      spacing: 6,
      children: [
        for (final first in const [1, 7])
          SizedBox(
            height: 58,
            child: Row(
              spacing: 6,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var number = first; number < first + 6; number++)
                  _key(number),
              ],
            ),
          ),
      ],
    ),
  );
}
