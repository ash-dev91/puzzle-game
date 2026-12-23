import 'package:brain_crown/drawing/outline.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Line drawings in a box of 24 by 24.
final Map<Exercise, Path> _paths = {
  Exercise.balls: outline('M4 21h16')
    ..addOval(Rect.fromCircle(center: const Offset(6, 16), radius: 2.6))
    ..addOval(Rect.fromCircle(center: const Offset(12, 6), radius: 3.4))
    ..addOval(Rect.fromCircle(center: const Offset(18, 13.5), radius: 2.6)),
  Exercise.stars: outline(
    'M10 3l2.200 4.700 5 .600-3.700 3.500 1 5L10 14.300 5.500 16.800l1-5 '
    'L2.800 8.300l5-.600zM18.500 15v6M15.500 18h6',
  ),
  Exercise.windows: outline(
    'M4 21V9l8-6 8 6v12zM8.500 10.500h2v2h-2zM13.500 10.500h2v2h-2z '
    'M10 21v-4h4v4',
  ),
  Exercise.shapes: outline(
    'M3 6h9v14H3zM15 5l6 1.500-3 13-3-.700M7.500 10l2.500 3-2.500 3L5 13z',
  ),
  Exercise.sums: outline(
    'M7 4v7M3.500 7.500h7M14 7.500h6.500M4.500 15l5 5M9.500 15l-5 5 '
    'M14 15.800h6.500M14 19.200h6.500',
  ),
  Exercise.clocks: outline('M12 7v5l3.500 2')
    ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 9)),
  Exercise.web: outline('M5 3v18M12 3v18M19 3v18M5 8h7M12 12h7M5 16h7'),
  Exercise.slider: outline(
    'M4 4h7v7H4zM13.500 4h6.500v7h-6.500zM4 13.500h7V20H4z',
  ),
};

/// The small line drawing that stands for an exercise.
class ExerciseIcon extends StatelessWidget {
  const new(this.exercise, {required this.colour, this.size = 24, super.key});

  final Exercise exercise;
  final Color colour;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _ExerciseIconPainter(exercise, colour),
  );
}

class _ExerciseIconPainter extends CustomPainter {
  const new(this.exercise, this.colour);

  final Exercise exercise;
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.shortestSide / 24)
      ..drawPath(
        _paths[exercise]!,
        Paint()
          ..color = colour
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.1
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_ExerciseIconPainter old) =>
      old.exercise != exercise || old.colour != colour;
}
