import 'dart:math';
import 'dart:ui' as ui;

import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/drawing/label.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A night sky in which stars light up one after another and fade together.
/// After the answer they come back, and each one gets its number.
class StarsView extends StatelessWidget {
  const new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    this.isOver = false,
    super.key,
  });

  final StarsTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;

  /// Whether the answer is on show.
  final bool isOver;

  /// How long it takes to count all stars after the answer.
  static int countMs(StarsTask task) =>
      _StarsPainter._countEachMs * task.stars.length + 300;

  @override
  Widget build(BuildContext context) => MetalRim(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _StarsPainter(
          task: task,
          taskMs: taskMs,
          feedbackMs: feedbackMs,
          isOver: isOver,
        ),
      ),
    ),
  );
}

/// A star with round tips and a radius of 1.
final Path _star = () {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final way = Offset.fromDirection(-pi / 2 + i * pi / 5, i.isEven ? 0.9 : .5);
    i == 0 ? path.moveTo(way.dx, way.dy) : path.lineTo(way.dx, way.dy);
  }
  return path..close();
}();

class _StarsPainter extends CustomPainter {
  new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    required this.isOver,
  }) : super(repaint: Listenable.merge([taskMs, feedbackMs]));

  final StarsTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;
  final bool isOver;

  static const _yellow = Color(0xFFFFD75E);
  static const double _edge = 8;
  static const double _land = 34;
  static const _countEachMs = 60;
  static const double _fadeMs = 180;

  /// The stars from top to bottom, so that they are easy to count along.
  late final List<SkySpot> _counted = [...task.stars]
    ..sort((a, b) {
      final row = (a.y ~/ 170).compareTo(b.y ~/ 170);
      return row == 0 ? a.x.compareTo(b.x) : row;
    });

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
          ..shader = ui.Gradient.linear(
            room.topCenter,
            room.bottomCenter,
            const [Color(0xFF131A40), Color(0xFF2C3E7A)],
          ),
      );
    _paintLand(canvas, size);
    final sky = Rect.fromLTRB(
      _edge,
      _edge,
      size.width - _edge,
      size.height - _land,
    );
    // It stays clear of its neighbours, however tall the sky is.
    final radius = min(sky.width / 5, sky.height / 6) * 0.31;
    final fade = isOver
        ? 1.0
        : 1 - partOf(taskMs.value, task.showMs - _fadeMs, task.showMs * 1.0);
    final spots = isOver ? _counted : task.stars;
    if (fade > 0) {
      for (final (i, spot) in task.planets.indexed) {
        final seen = isOver ? 0.4 : fade * partOf(taskMs.value, 40, 240);
        _paintPlanet(canvas, _placeOf(spot, sky), radius, i, seen);
      }
      for (final (i, spot) in spots.indexed) {
        _paintStar(canvas, _placeOf(spot, sky), radius, i, spot, fade);
      }
    }
    canvas.restore();
  }

  static Offset _placeOf(SkySpot spot, Rect sky) =>
      sky.topLeft +
      Offset(spot.x * sky.width / 1000, spot.y * sky.height / 1000);

  void _paintStar(
    Canvas canvas,
    Offset place,
    double radius,
    int order,
    SkySpot spot,
    double fade,
  ) {
    final since = isOver
        ? feedbackMs.value - _countEachMs * order
        : taskMs.value - StarsTask.popMs * order;
    if (since <= 0) return;
    final pop = const Springy(9).transform(partOf(since, 0, 300));
    final beat = sin(since / 190 + order * 1.9);
    final own = radius * (isOver ? 1 : spot.size / 100);
    final yellow = Paint()..color = _yellow.withValues(alpha: fade);
    canvas
      ..save()
      ..translate(place.dx, place.dy)
      ..drawCircle(
        Offset.zero,
        own * 1.9,
        Paint()
          ..shader = Blend.radial(Offset.zero, own * 1.9, [
            _yellow.withValues(alpha: (0.34 + 0.12 * beat) * fade),
            _yellow.withValues(alpha: 0),
          ]),
      )
      ..rotate(isOver ? 0 : 0.14 * sin(since / 430 + order))
      ..scale(max(0, own * pop * (1 + 0.06 * beat)))
      ..drawPath(_star, yellow)
      ..drawPath(
        _star,
        yellow
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.3
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
    if (isOver) {
      paintLabel(
        canvas,
        '${order + 1}',
        place + Offset(0, radius * 0.08),
        size: radius * 0.92,
        colour: Palette.ink,
      );
    }
  }

  static const _planets = [
    Color(0xFFFF8FA8),
    Color(0xFF7FE0C3),
    Color(0xFFFFA764),
    Color(0xFFB9A2FF),
  ];

  /// A ball with a ring, which nobody takes for a star.
  void _paintPlanet(
    Canvas canvas,
    Offset place,
    double radius,
    int order,
    double seen,
  ) {
    final colour = _planets[order % _planets.length];
    final body = Rect.fromCircle(center: Offset.zero, radius: radius * 0.72);
    final ring = Rect.fromCenter(
      center: Offset.zero,
      width: radius * 2.5,
      height: radius * 0.7,
    );
    final line = Paint()
      ..color = Color.lerp(colour, Colors.white, 0.6)!.withValues(alpha: seen)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.17;
    canvas
      ..save()
      ..translate(place.dx, place.dy)
      ..rotate(-0.35)
      ..drawArc(ring, pi, pi, false, line)
      ..drawOval(body, Paint()..color = colour.withValues(alpha: seen))
      ..drawArc(ring, 0, pi, false, line)
      ..restore();
  }

  /// Hills below the lowest star.
  void _paintLand(Canvas canvas, Size size) {
    final (w, h) = (size.width, size.height);
    canvas.drawPath(
      Path()
        ..moveTo(0, h - 18)
        ..quadraticBezierTo(w * 0.2, h - 38, w * 0.46, h - 16)
        ..quadraticBezierTo(w * 0.76, h - 34, w, h - 12)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = const Color(0xFF0D1229),
    );
  }

  @override
  bool shouldRepaint(_StarsPainter old) => true;
}
