import 'package:flutter/widgets.dart';

/// A part of a picture that answers to a finger as soon as it touches.
class TapSpot extends StatelessWidget {
  const new({required this.label, required this.onTap, this.child, super.key});

  /// What a screen reader says.
  final String label;

  /// Null while a tap does nothing.
  final VoidCallback? onTap;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final onTap = this.onTap;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapDown: onTap == null ? null : (_) => onTap(),
        child: child ?? const SizedBox.expand(),
      ),
    );
  }
}
