import 'package:brain_crown/drawing/outline.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

final Map<Area, Path> _paths = {
  Area.logic: outline(
    'M5 8H9.500C8 3 15 3 13.500 8H18.500V12.500C22.500 11 22.500 17.500 18.500 '
    '16V20.500H5V16C9 17.500 9 11 5 12.500Z',
  ),
  Area.calculation: outline(
    'M4 8h7M7.500 4.500v7M14 8h6M4.500 14.500l5.500 5.500 '
    'M10 14.500l-5.500 5.500 '
    'M14 15h6M14 19h6',
  ),
  Area.memory: outline(
    'M12 7C9.500 5 6 5 3 6.500V18C6 16.500 9.500 16.500 12 18.500 '
    'C14.500 16.500 18 16.500 21 18V6.500C18 5 14.500 5 12 7ZM12 7V18.500',
  ),
  Area.visual: outline(
    'M2 12C6 5.500 18 5.500 22 12C18 18.500 6 18.500 2 12Z '
    'M15 12A3 3 0 1 1 9 12A3 3 0 1 1 15 12Z',
  ),
};

/// The small line drawing that stands for an area.
class AreaIcon extends StatelessWidget {
  const new(this.area, {required this.colour, this.size = 24, super.key});

  final Area area;
  final Color colour;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _AreaIconPainter(area, colour),
  );
}

class _AreaIconPainter extends CustomPainter {
  const new(this.area, this.colour);

  final Area area;
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.shortestSide / 24)
      ..drawPath(
        _paths[area]!,
        Paint()
          ..color = colour
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_AreaIconPainter old) =>
      old.area != area || old.colour != colour;
}
