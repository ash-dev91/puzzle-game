import 'dart:math';

import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/drawing/label.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/direction.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Two clocks on a wall. After the answer the hands of the first one sweep
/// round to the time of the second.
class ClocksView extends StatelessWidget {
  const new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    this.typed = '',
    this.wasRight,
    super.key,
  });

  final ClocksTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;

  /// The minutes typed so far.
  final String typed;

  /// Null while the player can still answer.
  final bool? wasRight;

  /// How long the hands need for their way.
  static const int sweepMs = 850;

  @override
  Widget build(BuildContext context) => MetalRim(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(MetalRim.radius),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearBlend(colors: [Color(0xFF4A3526), Color(0xFF2F241C)]),
        ),
        child: Column(
          children: [
            Expanded(
              child: RepaintBoundary(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _ClocksPainter(
                    task: task,
                    taskMs: taskMs,
                    feedbackMs: feedbackMs,
                    isOver: wasRight != null,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: _Answer(task.answer, typed: typed, wasRight: wasRight),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ClocksPainter extends CustomPainter {
  new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    required this.isOver,
  }) : super(repaint: Listenable.merge([taskMs, feedbackMs]));

  final ClocksTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;
  final bool isOver;

  static const double _timeSize = 26;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = min(size.width / 4 - 14, (size.height - _timeSize - 32) / 2);
    final y = (size.height - _timeSize - 10) / 2 + 2;
    final sweep = isOver
        ? Curves.easeInOutCubic.transform(
            partOf(feedbackMs.value, 80, ClocksView.sweepMs.toDouble()),
          )
        : 0.0;
    final left = Offset(size.width / 2 - radius - 14, y);
    final right = Offset(size.width / 2 + radius + 14, y);
    _paintClock(canvas, left, radius, task.start, 0, sweep: sweep);
    _paintClock(canvas, right, radius, task.end, 1);
    _paintArrow(canvas, Offset(size.width / 2, y + radius + 8 + _timeSize / 2));
    final low = Offset(0, radius + 8 + _timeSize / 2);
    for (final (spot, minutes) in [(left, task.start), (right, task.end)]) {
      paintLabel(
        canvas,
        ClocksTask.timeOf(minutes),
        spot + low,
        size: _timeSize,
        colour: Palette.text,
      );
    }
  }

  void _paintArrow(Canvas canvas, Offset middle) {
    final line = Paint()
      ..color = const Color(0xAAFFFFFF)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    final tip = middle + const Offset(11, 0);
    canvas
      ..drawLine(middle - const Offset(11, 0), tip, line)
      ..drawLine(tip, tip + const Offset(-7, -6), line)
      ..drawLine(tip, tip + const Offset(-7, 6), line);
  }

  /// The clock at [minutes]. A [sweep] from 0 to 1 moves its hands on by the
  /// answer, and leaves a shadow of them where they began.
  void _paintClock(
    Canvas canvas,
    Offset middle,
    double radius,
    int minutes,
    int order, {
    double sweep = 0,
  }) {
    // Both clocks land on the wall when a question opens.
    final landed = const Springy(8)
        .transform(partOf(taskMs.value, 60.0 * order, 60.0 * order + 380));
    canvas
      ..save()
      ..translate(middle.dx, middle.dy)
      ..scale(max(0, 0.7 + 0.3 * landed))
      ..drawCircle(
        const Offset(0, 5),
        radius,
        Paint()..color = const Color(0x66000000),
      )
      ..drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..shader = Blend.linear(Offset(0, -radius), Offset(0, radius), const [
            Color(0xFFFFCB66),
            Color(0xFFE2891B),
          ]),
      )
      ..drawCircle(
        Offset.zero,
        radius * 0.86,
        Paint()..color = const Color(0xFFFFFAEF),
      );
    final gone = task.answer * sweep;
    if (gone > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: radius * 0.86),
        minutes / 60 * 2 * pi - pi / 2,
        min(gone / 60, 1) * 2 * pi,
        true,
        Paint()..color = const Color(0x66FFB330),
      );
    }
    for (var i = 0; i < 12; i++) {
      final way = Offset.fromDirection(i * pi / 6);
      if (i % 3 == 0) continue;
      canvas.drawLine(
        way * radius * 0.74,
        way * radius * 0.8,
        Paint()
          ..color = const Color(0xFF6B5B4B)
          ..strokeWidth = radius * 0.045
          ..strokeCap = StrokeCap.round,
      );
    }
    for (var hour = 3; hour <= 12; hour += 3) {
      paintLabel(
        canvas,
        '$hour',
        Offset.fromDirection(hour * pi / 6 - pi / 2, radius * 0.66),
        size: radius * 0.24,
        colour: const Color(0xFF6B5B4B),
      );
    }
    void paintHands(double minutes, Color colour) {
      _paintHand(canvas, minutes / 720, radius * 0.42, radius * 0.115, colour);
      _paintHand(canvas, minutes / 60, radius * 0.68, radius * 0.075, colour);
    }

    if (gone > 0) paintHands(minutes.toDouble(), const Color(0x552B2033));
    paintHands(minutes + gone, _handColour);
    canvas
      ..drawCircle(Offset.zero, radius * 0.085, Paint()..color = _handColour)
      ..restore();
  }

  static const _handColour = Color(0xFF2B2033);

  void _paintHand(
    Canvas canvas,
    double turns,
    double length,
    double width,
    Color colour,
  ) {
    final way = Offset.fromDirection(turns * 2 * pi - pi / 2);
    canvas.drawLine(
      way * -length * 0.14,
      way * length,
      Paint()
        ..color = colour
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ClocksPainter old) => true;
}

/// The box for the typed minutes, or the right answer.
class _Answer extends StatelessWidget {
  const new(this.answer, {required this.typed, required this.wasRight});

  final int answer;
  final String typed;
  final bool? wasRight;

  @override
  Widget build(BuildContext context) {
    final style = plainStyle(24, Palette.text).copyWith(height: 1.1);
    final wasRight = this.wasRight;
    return SizedBox(
      height: 46,
      child: Shake(
        trigger: wasRight == false ? true : null,
        child: Pop(
          trigger: wasRight,
          child: InWords(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                spacing: 10,
                children: [
                  if (wasRight == false)
                    Text(
                      typed,
                      style: style.copyWith(
                        color: Palette.wrong,
                        decoration: TextDecoration.lineThrough,
                        decorationColor: Palette.wrong,
                        decorationThickness: 2,
                      ),
                    ),
                  Container(
                    height: 46,
                    constraints: BoxConstraints(
                      minWidth: 36 + 20.0 * '$answer'.length,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: wasRight == null
                          ? Palette.calculation.withValues(alpha: 0.2)
                          : Palette.calculation,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Palette.calculation, width: 3),
                    ),
                    child: Text(
                      wasRight == null ? typed : '$answer',
                      style: wasRight == null
                          ? style
                          : style.copyWith(color: Palette.ink),
                    ),
                  ),
                  Text(
                    say('minutes', 'دقيقة'),
                    style: style.copyWith(fontSize: 21),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
