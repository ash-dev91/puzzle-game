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
    child: Container(
      height: 18,
      padding: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(
        color: context.isOnWall ? const Color(0xFFEDEDF3) : Palette.deepBoard,
        border: Border.all(
          color: context.isOnWall ? Palette.darkMetal : Palette.metal,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(5),
      ),
      alignment: AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: value.clamp(0, 1),
        heightFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colour,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    ),
  );
}
