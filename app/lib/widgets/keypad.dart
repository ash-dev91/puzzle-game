import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The digits 0 to 9, with Clear and OK or Erase.
class Keypad extends ConsumerWidget {
  const new({
    required this.area,
    required this.typed,
    required this.mostDigits,
    required this.isOpen,
    required this.onTyped,
    this.onSubmit,
    this.keepsZeros = false,
    super.key,
  });

  final Area area;

  /// What is typed so far.
  final String typed;
  final int mostDigits;

  /// Whether the player may type now.
  final bool isOpen;
  final ValueChanged<String> onTyped;

  /// What OK does. Without this the pad has a key to erase one digit instead,
  /// for a game that checks the answer by itself.
  final VoidCallback? onSubmit;

  /// Whether a zero at the start stays, as in a phone number.
  final bool keepsZeros;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void change(String typed) {
      ref.read(feedbackProvider).tap();
      onTyped(typed);
    }

    Widget digit(String digit) => _key(
      context,
      label: digit,
      size: 28,
      onTap: () => change(
        typed.length == mostDigits
            ? typed
            : typed == '0' && !keepsZeros
            ? digit
            : typed + digit,
      ),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 330),
      child: Column(
        spacing: 10,
        children: [
          for (final digits in const ['123', '456', '789'])
            _row([for (final one in digits.split('')) digit(one)]),
          _row([
            _key(
              context,
              label: 'Clear',
              size: 18,
              onTap: typed.isEmpty ? null : () => change(''),
            ),
            digit('0'),
            if (onSubmit != null)
              _key(
                context,
                label: 'OK',
                size: 22,
                lit: typed.isNotEmpty,
                onTap: typed.isEmpty ? null : onSubmit,
              )
            else
              _key(
                context,
                label: 'Erase',
                icon: Icons.backspace_rounded,
                size: 24,
                onTap: typed.isEmpty
                    ? null
                    : () => change(typed.substring(0, typed.length - 1)),
              ),
          ]),
        ],
      ),
    );
  }

  Widget _row(List<Widget> keys) => Expanded(
    child: Row(
      spacing: 10,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final key in keys) Expanded(child: key)],
    ),
  );

  Widget _key(
    BuildContext context, {
    required String label,
    required double size,
    required VoidCallback? onTap,
    IconData? icon,
    bool lit = false,
  }) => AnswerKey(
    label: label,
    area: area,
    lit: lit,
    radius: 20,
    onTap: isOpen ? onTap : null,
    child: (ink) {
      final colour = onTap == null ? Palette.quietText : ink;
      if (icon != null) return Icon(icon, size: size, color: colour);
      return Text(
        label,
        style: Theme.of(context).textTheme.titleLarge!
            .copyWith(fontSize: size, color: colour),
      );
    },
  );
}

/// What the player typed, below the right answer. It always takes the same
/// room, so that nothing moves when it shows.
class TypedBefore extends StatelessWidget {
  const new(this.typed, {super.key});

  /// Empty while there is nothing to show.
  final String typed;

  @override
  Widget build(BuildContext context) => Text(
    typed.isEmpty ? '' : 'You typed $typed',
    style: Theme.of(context).textTheme.titleMedium!
        .copyWith(color: Palette.quietText),
  );
}
