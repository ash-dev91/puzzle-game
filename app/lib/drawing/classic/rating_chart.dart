import 'dart:math';

import 'package:brain_crown/theme.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The brain rating from day to day, as a line that never drops. The [steps]
/// where new exercises open are lines across.
class RatingChart extends StatelessWidget {
  const new({required this.ratings, required this.steps, super.key});

  /// From the oldest day to the newest, with at least one.
  final List<double> ratings;
  final List<int> steps;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.infinite,
    painter: _RatingPainter(
      ratings,
      steps,
      Theme.of(context).textTheme.bodySmall!
          .copyWith(color: Palette.quietText, fontSize: 12, height: 1),
    ),
  );
}

class _RatingPainter extends CustomPainter {
  const new(this.ratings, this.steps, this.style);

  final List<double> ratings;
  final List<int> steps;
  final TextStyle style;

  /// Room for the numbers on the right, and for the dot of the last day.
  static const double _axisWidth = 32;
  static const double _margin = 7;

  @override
  void paint(Canvas canvas, Size size) {
    // The next step is always in sight, and the ones after it are not.
    final last = ratings.last;
    final next = steps.where((one) => one > last).firstOrNull;
    final top = max(last, next ?? 0) * 1.06;
    final width = size.width - _axisWidth;
    double height(num rating) =>
        size.height - _margin - rating / top * (size.height - 2 * _margin);
    final grid = Paint()
      ..color = Palette.unlit
      ..strokeWidth = 1.5;
    for (final step in [0, ...steps]) {
      if (step > top) continue;
      final y = height(step);
      canvas.drawLine(Offset(0, y), Offset(width, y), grid);
      final label = TextPainter(
        text: TextSpan(text: '$step', style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      label
        ..paint(canvas, Offset(size.width - label.width, y - label.height / 2))
        ..dispose();
    }
    Offset place(int day) => Offset(
      ratings.length == 1
          ? width / 2
          : _margin + day * (width - 2 * _margin) / (ratings.length - 1),
      height(ratings[day]),
    );
    final line = Path()..moveTo(place(0).dx, place(0).dy);
    for (var day = 1; day < ratings.length; day++) {
      line.lineTo(place(day).dx, place(day).dy);
    }
    final end = place(ratings.length - 1);
    canvas
      ..drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = Palette.glow,
      )
      ..drawCircle(end, 7, Paint()..color = Palette.card)
      ..drawCircle(end, 5, Paint()..color = Palette.glow);
  }

  @override
  bool shouldRepaint(_RatingPainter old) =>
      old.style != style ||
      !listEquals(old.ratings, ratings) ||
      !listEquals(old.steps, steps);
}
