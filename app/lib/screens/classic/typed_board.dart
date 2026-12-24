import 'package:brain_crown/flow/round_clock.dart';
import 'package:brain_crown/widgets/keypad.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// A picture over a number pad. The answer counts as soon as it has all its
/// digits. The pad stands still from question to question.
class TypedBoard extends StatefulWidget {
  const new({
    required this.task,
    required this.answer,
    required this.clock,
    required this.onAnswer,
    required this.picture,
    this.keepsZeros = false,
    super.key,
  });

  final ClassicTask task;

  /// What the player should type.
  final String answer;
  final RoundClock clock;
  final ValueChanged<bool> onAnswer;

  /// Whether a zero at the start stays, as in a phone number.
  final bool keepsZeros;

  /// Builds the picture with what is typed so far, and with whether that was
  /// right, which is null while the player can still answer.
  final Widget Function(String typed, bool? wasRight) picture;

  @override
  State<TypedBoard> createState() => _TypedBoardState();
}

class _TypedBoardState extends State<TypedBoard> {
  String _typed = '';
  bool? _wasRight;

  @override
  void didUpdateWidget(TypedBoard old) {
    super.didUpdateWidget(old);
    if (old.task == widget.task) return;
    _typed = '';
    _wasRight = null;
  }

  void _type(String typed) {
    if (_wasRight != null) return;
    setState(() => _typed = typed);
    if (typed.length < widget.answer.length) return;
    setState(() => _wasRight = typed == widget.answer);
    widget.onAnswer(typed == widget.answer);
  }

  @override
  Widget build(BuildContext context) => OverKeypad(
    area: widget.task.exercise.area,
    typed: () => _typed,
    mostDigits: widget.answer.length,
    keepsZeros: widget.keepsZeros,
    isOpen: widget.clock.phase == RoundPhase.answer && _wasRight == null,
    onTyped: _type,
    child: widget.picture(_typed, _wasRight),
  );
}

/// A picture with a number pad below it, which leaves more room for the
/// picture on a small phone.
class OverKeypad extends StatelessWidget {
  const new({
    required this.area,
    required this.typed,
    required this.isOpen,
    required this.onTyped,
    required this.child,
    this.mostDigits = 3,
    this.keepsZeros = false,
    super.key,
  });

  final Area area;
  final ValueGetter<String> typed;
  final int mostDigits;
  final bool keepsZeros;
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
            area: area,
            typed: typed,
            mostDigits: mostDigits,
            keepsZeros: keepsZeros,
            isOpen: isOpen,
            onTyped: onTyped,
          ),
        ),
      ],
    ),
  );
}
