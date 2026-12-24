import 'dart:math';

import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/coach.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/direction.dart';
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

  /// What is typed so far. Two fast taps can come before the next frame, so
  /// each one asks again.
  final ValueGetter<String> typed;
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
    void change(String Function(String typed) next) {
      ref.read(feedbackProvider).tap();
      onTyped(next(typed()));
    }

    // The keys that need something typed are off without it, and once the
    // answer shows.
    final isOff = !isOpen || typed().isEmpty;
    Widget digit(String digit) => _key(
      context,
      label: digit,
      size: 28,
      onTap: () => change(
        (typed) => typed.length == mostDigits
            ? typed
            : typed == '0' && !keepsZeros
            ? digit
            : typed + digit,
      ),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 330),
      child: Column(
        spacing: CoachSpot.isTight(context) ? 8 : 12,
        children: [
          for (final digits in const ['123', '456', '789'])
            _row([for (final one in digits.split('')) digit(one)]),
          _row([
            _key(
              context,
              label: say('Clear', 'مسح'),
              size: 18,
              onTap: isOff ? null : () => change((_) => ''),
            ),
            digit('0'),
            if (onSubmit != null)
              _key(
                context,
                label: say('OK', 'تم'),
                size: 22,
                lit: !isOff,
                onTap: isOff ? null : onSubmit,
              )
            else
              _key(
                context,
                label: say('Erase', 'حذف رقم'),
                icon: Icons.backspace_rounded,
                size: 24,
                onTap: isOff
                    ? null
                    : () => change(
                        (typed) => typed.substring(0, max(0, typed.length - 1)),
                      ),
              ),
          ]),
        ],
      ),
    );
  }

  Widget _row(List<Widget> keys) => Expanded(
    child: Row(
      spacing: 12,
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
    kind: KeyKind.slate,
    onTap: isOpen ? onTap : null,
    child: (ink) {
      final colour = onTap == null ? ink.withValues(alpha: 0.6) : ink;
      if (icon != null) return Icon(icon, size: size, color: colour);
      // Digits stand in the middle of a low key only without extra height.
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          style: plainStyle(size, colour).copyWith(
            height: 1.05,
            leadingDistribution: TextLeadingDistribution.even,
          ),
        ),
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
  Widget build(BuildContext context) => InWords(
    child: Text(
      typed.isEmpty
          ? ''
          : say('You typed $typed', 'كتبت ${leftToRight(typed)}'),
      style: plainStyle(17, Palette.ink),
    ),
  );
}
