import 'dart:math';
import 'dart:ui' as ui;

import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/drawing/label.dart';
import 'package:brain_crown/drawing/shaded_ball.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Five balls that bounce, each in its own lane. After the answer they stop
/// at their highest points, next to a line at the winner.
class BallsView extends StatelessWidget {
  const new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    this.isOver = false,
    this.chosen,
    super.key,
  });

  final BallsTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;

  /// Whether the answer is on show.
  final bool isOver;

  /// The ball the player tapped.
  final int? chosen;

  /// Where the middle of the highest ball comes to rest, on a view of [size].
  static Offset winnerOf(BallsTask task, Size size) {
    final lane = size.width / task.balls.length;
    final radius = _BallsPainter.radiusOf(lane, size);
    final ground = _BallsPainter.groundOf(size);
    final height = task.balls[task.answer].height / 1000;
    return Offset(
      lane * (task.answer + 0.5),
      ground - _BallsPainter.riseOf(height, ground, radius) - radius,
    );
  }

  @override
  Widget build(BuildContext context) => MetalRim(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _BallsPainter(
          task: task,
          taskMs: taskMs,
          feedbackMs: feedbackMs,
          isOver: isOver,
          chosen: chosen,
        ),
      ),
    ),
  );
}

class _BallsPainter extends CustomPainter {
  new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    required this.isOver,
    required this.chosen,
  }) : super(repaint: Listenable.merge([taskMs, feedbackMs]));

  final BallsTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;
  final bool isOver;
  final int? chosen;

  static const List<ui.Color> _colours = [
    Palette.calculation,
    Palette.memory,
    Palette.logic,
    Color(0xFFC9A7FF),
    Color(0xFFFF8A65),
  ];
  static const double _top = 16;
  static const double _floorHeight = 40;

  /// Around the winner, and around a wrong choice.
  static const double _ringWidth = 5;

  /// How far a ball may swing past its highest point.
  static const double _overshoot = 0.02;

  static double radiusOf(double lane, Size size) =>
      min(lane * 0.4, size.height * 0.1);

  /// The balls land a little in front of the wall.
  static double groundOf(Size size) => size.height - _floorHeight * 0.7;

  /// How far up the lower edge of a ball at [height] is.
  static double riseOf(double height, double ground, double radius) =>
      height * (ground - 2 * radius - _top);

  @override
  void paint(Canvas canvas, Size size) {
    final room = Offset.zero & size;
    canvas
      ..save()
      ..clipRRect(
        RRect.fromRectAndRadius(room, const Radius.circular(MetalRim.radius)),
      )
      ..drawRect(
        room,
        Paint()
          ..shader = Blend.linear(room.topCenter, room.bottomCenter, const [
            Color(0xFF263C66),
            Color(0xFF1D2040),
          ]),
      );
    final lane = size.width / task.balls.length;
    final floor = size.height - _floorHeight;
    final radius = radiusOf(lane, size);
    for (var i = 1; i < task.balls.length; i++) {
      canvas.drawLine(
        Offset(lane * i, 0),
        Offset(lane * i, floor),
        Paint()
          ..color = const Color(0x14FFFFFF)
          ..strokeWidth = 2,
      );
    }
    canvas
      ..drawRect(
        Rect.fromLTRB(0, floor, size.width, size.height),
        Paint()..color = const Color(0xFF3B568C),
      )
      ..drawRect(
        Rect.fromLTRB(0, floor, size.width, floor + 4),
        Paint()..color = const Color(0xFF5C7DBE),
      );
    final ground = groundOf(size);
    if (isOver) _paintLine(canvas, size, ground, radius);
    for (var i = 0; i < task.balls.length; i++) {
      _paintBall(canvas, i, lane, ground, radius);
    }
    canvas.restore();
  }

  /// A dashed line at the top of the highest ball.
  void _paintLine(Canvas canvas, Size size, double ground, double radius) {
    final highest = task.balls[task.answer].height / 1000;
    final y = ground - riseOf(highest, ground, radius) - 2 * radius;
    final reach = Curves.easeOutCubic.transform(
      partOf(feedbackMs.value, 160, 460),
    );
    final paint = Paint()
      ..color = const Color(0xCCFFFFFF)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    // From the winner to both sides.
    final middle = size.width * (task.answer + 0.5) / task.balls.length;
    for (var x = 6.0; x < size.width; x += 16) {
      if ((x - middle).abs() > reach * size.width) continue;
      canvas.drawLine(Offset(x, y), Offset(x + 7, y), paint);
    }
  }

  void _paintBall(
    Canvas canvas,
    int place,
    double laneWidth,
    double ground,
    double radius,
  ) {
    final x = laneWidth * (place + 0.5);
    final ball = task.balls[place];
    final ms = taskMs.value;
    final flight = ball.flightAt(ms);
    // From 1 as it leaves the floor to 0 at the top.
    final speed = flight == null ? 1.0 : (1 - 2 * flight).abs();
    final squash = sin(pi * ball.restAt(ms));
    var height = ball.heightAt(ms);
    var tall = 1 + 0.1 * speed * speed - 0.42 * squash;
    if (isOver) {
      final settled = const Springy(10)
          .transform(partOf(feedbackMs.value, 0, 480));
      final top = ball.height / 1000;
      height = min(height + (top - height) * settled, top + _overshoot);
      tall += (1 - tall) * min(1, settled);
    }
    final isWinner = place == task.answer;
    final faded = isOver && !isWinner && place != chosen;
    final alpha = faded ? 1 - 0.6 * partOf(feedbackMs.value, 0, 220) : 1.0;
    // It never grows out of its lane, because the wall would cut it off.
    final growth = min(0.16, laneWidth / 2 / (radius + _ringWidth) - 1);
    final pop = isOver && isWinner
        ? 1 + growth * sin(pi * partOf(feedbackMs.value, 120, 460))
        : 1.0;
    // The shadow gets small and faint as the ball goes up.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x, ground + 2),
        width: radius * (2 - height),
        height: radius * (0.5 - 0.24 * height),
      ),
      Paint()..color = Color.fromRGBO(10, 12, 30, 0.5 - 0.32 * height),
    );
    final y = ground - riseOf(height, ground, radius) - radius * tall;
    // A wrong choice shakes its head.
    final since = partOf(feedbackMs.value, 0, 420);
    final shake = isOver && place == chosen && !isWinner
        ? 8 * sin(6 * pi * since) * (1 - since)
        : 0.0;
    canvas
      ..save()
      ..translate(x + shake, y)
      ..scale(pop * (2 - tall) / 2 + pop / 2, pop * tall);
    if (isOver && (isWinner || place == chosen)) {
      canvas.drawCircle(
        Offset.zero,
        radius + _ringWidth,
        Paint()..color = isWinner ? Colors.white : Palette.wrong,
      );
    }
    final colour = _colours[place % _colours.length];
    paintBall(canvas, Offset.zero, radius, colour, alpha: alpha);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-radius * 0.36, -radius * 0.56),
        width: radius * 0.5,
        height: radius * 0.28,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.6 * alpha),
    );
    paintLabel(
      canvas,
      '${place + 1}',
      Offset(0, radius * 0.08),
      size: radius,
      colour: Palette.ink.withValues(alpha: faded ? 0.5 : 1),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BallsPainter old) => true;
}
