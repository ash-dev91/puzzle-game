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
  Exercise.leaves: outline(
    'M5 19C4 9 9 4 20 4 20 15 15 20 5 19zM3 21.500L13.500 10.500',
  ),
  Exercise.spot: outline(
    'M12 3v2M4.500 7l1.700 1M19.500 7l-1.700 1M7 15h10M8.500 19h7',
  )..addOval(Rect.fromCircle(center: const Offset(12, 11), radius: 3.6)),
  Exercise.windows: outline(
    'M4 21V9l8-6 8 6v12zM8.500 10.500h2v2h-2zM13.500 10.500h2v2h-2z '
    'M10 21v-4h4v4',
  ),
  Exercise.shapes: outline(
    'M3 6h9v14H3zM15 5l6 1.500-3 13-3-.700M7.500 10l2.500 3-2.500 3L5 13z',
  ),
  Exercise.phone: outline(
    'M7.500 7h9v14.500h-9zM14.500 7V3M10 10.500h4M10 14.500h.100 '
    'M14 14.500h.100M10 18h.100M14 18h.100',
  ),
  Exercise.boxes: outline(
    'M4 12.500h8V20.500H4zM12 12.500h8V20.500h-8zM8 4h8v8.500H8z',
  ),
  Exercise.sums: outline(
    'M7 4v7M3.500 7.500h7M14 7.500h6.500M4.500 15l5 5M9.500 15l-5 5 '
    'M14 15.800h6.500M14 19.200h6.500',
  ),
  Exercise.clocks: outline('M12 7v5l3.500 2')
    ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 9)),
  Exercise.aliens: outline(
    'M7.500 12C7.500 4.500 16.500 4.500 16.500 12M2.500 15 '
    'C2.500 10.500 21.500 10.500 21.500 15 21.500 19 2.500 19 2.500 15z '
    'M7 18.500L5.500 21.500M17 18.500l1.500 3',
  ),
  Exercise.train: outline('M3 9h10V4h7v13H3zM6 9V5.500')
    ..addOval(Rect.fromCircle(center: const Offset(7, 18.500), radius: 2.2))
    ..addOval(Rect.fromCircle(center: const Offset(16, 18.500), radius: 2.2)),
  Exercise.web: outline('M5 3v18M12 3v18M19 3v18M5 8h7M12 12h7M5 16h7'),
  Exercise.slider: outline(
    'M4 4h7v7H4zM13.500 4h6.500v7h-6.500zM4 13.500h7V20H4z',
  ),
  Exercise.weights: outline(
    'M12 4v16M8 20.500h8M4 7h16M4 7L1.500 14h5zM20 7l-2.500 7h5z',
  ),
  Exercise.odd: outline(
    'M4 4h6.500v6.500H4zM13.500 13.500H20V20h-6.500zM4 13.500h6.500V20H4z',
  )..addOval(Rect.fromCircle(center: const Offset(17, 7.2), radius: 3.6)),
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
