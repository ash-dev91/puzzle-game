import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A rounded button that clicks and vibrates when tapped.
class BigButton extends ConsumerWidget {
  /// The main thing to do on a screen.
  const new({
    required this.label,
    required this.onPressed,
    this.detail,
    this.colour = Colors.white,
    this.ink = Palette.ink,
    this.minHeight = 64,
    super.key,
  });

  /// A second choice next to the main one.
  const new quiet({
    required this.label,
    required this.onPressed,
    this.detail,
    super.key,
  }) : colour = Palette.card,
       ink = Palette.text,
       minHeight = 56;

  final String label;

  /// A quieter second line.
  final String? detail;
  final VoidCallback onPressed;
  final Color colour;
  final Color ink;
  final double minHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final detail = this.detail;
    return Semantics(
      button: true,
      child: Pressable(
        depth: 0.035,
        child: Material(
          color: colour,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              ref.read(feedbackProvider).tap();
              onPressed();
            },
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: minHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: text.titleLarge!.copyWith(
                        color: ink,
                        fontSize: detail == null ? 20 : 22,
                      ),
                    ),
                    if (detail != null)
                      Text(
                        detail,
                        textAlign: TextAlign.center,
                        style: text.bodyMedium!.copyWith(color: ink),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How an answer key looks once the answer is known.
enum KeyMark { none, right, wrong }

/// One key of a number pad, or one shape to tap.
class AnswerKey extends StatelessWidget {
  const new({
    required this.label,
    required this.area,
    required this.onTap,
    required this.child,
    this.mark = KeyMark.none,
    this.lit = false,
    this.glows = false,
    this.radius = 18,
    this.popDelay = Duration.zero,
    super.key,
  });

  /// What a screen reader says.
  final String label;
  final Area area;

  /// Null while the key does nothing.
  final VoidCallback? onTap;

  /// Builds the key's face in the given colour.
  final Widget Function(Color ink) child;
  final KeyMark mark;

  /// Whether the key is filled with the area's colour.
  final bool lit;

  /// Whether the filled key also shines on what is around it.
  final bool glows;
  final double radius;

  /// How long a right key waits before it jumps.
  final Duration popDelay;

  @override
  Widget build(BuildContext context) {
    final filled = lit || mark == KeyMark.right;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: switch (mark) {
        KeyMark.none => label,
        KeyMark.right => '$label, right',
        KeyMark.wrong => '$label, wrong',
      },
      excludeSemantics: true,
      onTap: onTap,
      child: Pressable(
        enabled: onTap != null,
        depth: 0.08,
        child: Pop(
          trigger: mark == KeyMark.right ? mark : null,
          delay: popDelay,
          child: Glide(
            value: filled ? 1 : 0,
            // Filling is faster than emptying, like a lamp.
            duration: Duration(milliseconds: filled ? 70 : 160),
            builder: (context, fill) => _face(fill),
          ),
        ),
      ),
    );
  }

  /// The key while it is filled with its colour from 0 to 1.
  Widget _face(double fill) {
    final shine = glows || mark == KeyMark.right ? fill : 0.0;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          if (shine > 0)
            BoxShadow(
              color: area.colour.withValues(alpha: 0.4 * shine),
              blurRadius: 22,
            ),
        ],
      ),
      child: Material(
        color: Color.lerp(Palette.card, area.colour, fill),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: mark == KeyMark.wrong
              ? const BorderSide(color: Palette.wrong, width: 3)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: child(
              mark == KeyMark.wrong
                  ? Palette.wrong
                  : Color.lerp(Palette.text, Palette.ink, fill)!,
            ),
          ),
        ),
      ),
    );
  }
}
