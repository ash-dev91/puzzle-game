import 'package:brain_crown/drawing/outline.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

final Map<Area, Path> _paths = {
  Area.logic: outline('M12 4v16M7 20h10M4 8h16M4 8l-2 6h4zM20 8l-2 6h4z'),
  Area.calculation: outline(
    'M4 8h7M7.500 4.500v7M14 8h6M4 17h7M14 15h6M14 19h6',
  ),
  Area.memory: outline(
    'M4 4h7v7H4zM13 13h7v7h-7zM17 4v7M13.500 7.500h7M4 16.500h7',
  ),
  Area.visual: outline('M2 12c5-8 15-8 20 0-5 8-15 8-20 0z')
    ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 3)),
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
