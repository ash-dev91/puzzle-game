import 'package:brain_crown/drawing/outline.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Shapes are drawn in a box of this size.
const double shapeBox = 40;

final Map<Shape, Path> _paths = {
  Shape.circle: Path()
    ..addOval(Rect.fromCircle(center: const Offset(20, 20), radius: 15)),
  Shape.triangle: outline('M20 5l16 29H4z'),
  Shape.square: Path()
    ..addRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(6, 6, 28, 28),
        const Radius.circular(4),
      ),
    ),
  Shape.star: outline(
    'M20 3l5 11 12 1.500-9 8 2.500 12L20 29.500 9.500 35.500 12 23.500 '
    'l-9-8L15 14z',
  ),
  Shape.heart: outline('M20 35C-4 18 9 1 20 11 31 1 44 18 20 35z'),
  Shape.moon: outline('M26 4C8 5 4 24 16 33c7 5 15 3 19-3C20 30 16 14 26 4z'),
};

extension ShapeLook on Shape {
  /// Colours in Logic, where each shape keeps the same one.
  Color get colour => switch (this) {
    Shape.circle => Palette.calculation,
    Shape.triangle => Palette.memory,
    Shape.square => Palette.text,
    Shape.star => Palette.visual,
    Shape.heart => const Color(0xFFFF8A65),
    Shape.moon => const Color(0xFFC9A7FF),
  };

  String get title => say(name, switch (this) {
    Shape.circle => 'دائرة',
    Shape.triangle => 'مثلث',
    Shape.square => 'مربع',
    Shape.star => 'نجمة',
    Shape.heart => 'قلب',
    Shape.moon => 'هلال',
  });
}

/// Draws [shape] in the square at [topLeft] with sides of [size].
void paintShape(
  Canvas canvas,
  Shape shape, {
  required Offset topLeft,
  required double size,
  required Color colour,
  bool hasEdge = false,
}) {
  canvas
    ..save()
    ..translate(topLeft.dx, topLeft.dy)
    ..scale(size / shapeBox)
    ..drawPath(_paths[shape]!, Paint()..color = colour);
  if (hasEdge) {
    canvas.drawPath(
      _paths[shape]!,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..color = Palette.ink,
    );
  }
  canvas.restore();
}

class ShapeIcon extends StatelessWidget {
  const new(
    this.shape, {
    required this.size,
    required this.colour,
    this.hasEdge = false,
    super.key,
  });

  final Shape shape;
  final double size;
  final Color colour;

  /// Whether a dark line goes around it.
  final bool hasEdge;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _ShapePainter(shape, colour, hasEdge: hasEdge),
  );
}

class _ShapePainter extends CustomPainter {
  const new(this.shape, this.colour, {required this.hasEdge});

  final Shape shape;
  final Color colour;
  final bool hasEdge;

  @override
  void paint(Canvas canvas, Size size) => paintShape(
    canvas,
    shape,
    topLeft: Offset.zero,
    size: size.shortestSide,
    colour: colour,
    hasEdge: hasEdge,
  );

  @override
  bool shouldRepaint(_ShapePainter old) =>
      old.shape != shape || old.colour != colour;
}
