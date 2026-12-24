import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/dates.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/direction.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// One area's daily scores from Monday to Sunday, as a line from 0% to 100%.
/// A missed day leaves a gap.
class WeekChart extends StatelessWidget {
  const new({required this.area, required this.scores, super.key});

  final Area area;

  /// Seven scores, with null for a missed day.
  final List<double?> scores;

  /// Room for the numbers before Monday.
  static const double _axisWidth = 32;
  static const double _gap = 4;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall!
        .copyWith(color: Palette.quietText, fontSize: 12, height: 1);
    return Semantics(
      label: [
        for (final (i, score) in scores.indexed)
          if (score == null)
            say('${weekdayNames[i]} missed', '${weekdayNames[i]} فائت')
          else
            say(
              '${weekdayNames[i]} ${score.round()} percent',
              '${weekdayNames[i]} ${score.round()} بالمئة',
            ),
      ].join(comma),
      excludeSemantics: true,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.4,
        child: Column(
          spacing: 6,
          children: [
            SizedBox(
              height: 64,
              child: Row(
                spacing: _gap,
                children: [
                  SizedBox(
                    width: _axisWidth,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('100', style: style),
                        Text('0', style: style),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Mirrored(
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _WeekPainter(area.colour, scores),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                const SizedBox(width: _axisWidth + _gap),
                for (final letter in weekdayLetters)
                  Expanded(
                    child: Text(
                      letter,
                      textAlign: TextAlign.center,
                      style: style,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekPainter extends CustomPainter {
  const new(this.colour, this.scores);

  final Color colour;
  final List<double?> scores;

  /// Room for a dot at 0% and at 100%.
  static const double _margin = 7;

  @override
  void paint(Canvas canvas, Size size) {
    double height(double score) =>
        size.height - _margin - score / 100 * (size.height - 2 * _margin);
    Offset place(int day, double score) =>
        Offset((day + 0.5) * size.width / scores.length, height(score));

    final grid = Paint()..color = Palette.unlit;
    for (final score in const [0.0, 50.0, 100.0]) {
      canvas.drawLine(
        Offset(0, height(score)),
        Offset(size.width, height(score)),
        grid,
      );
    }
    final line = Paint()
      ..color = colour
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var day = 1; day < scores.length; day++) {
      if ((scores[day - 1], scores[day]) case (final from?, final to?)) {
        canvas.drawLine(place(day - 1, from), place(day, to), line);
      }
    }
    for (final (day, score) in scores.indexed) {
      if (score == null) continue;
      canvas
        ..drawCircle(place(day, score), 7, Paint()..color = Palette.card)
        ..drawCircle(place(day, score), 5, Paint()..color = colour);
    }
  }

  @override
  bool shouldRepaint(_WeekPainter old) =>
      old.colour != colour || !listEquals(old.scores, scores);
}
