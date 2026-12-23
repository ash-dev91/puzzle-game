import 'package:brain_crown/theme.dart';
import 'package:material_ui/material_ui.dart';

/// A rounded bar filled from 0 to 1.
class Bar extends StatelessWidget {
  const new({
    required this.value,
    required this.colour,
    required this.label,
    super.key,
  });

  final double value;
  final Color colour;

  /// What a screen reader says.
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: ColoredBox(
        color: Palette.unlit,
        child: SizedBox(
          height: 16,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: value.clamp(0, 1),
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colour,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
