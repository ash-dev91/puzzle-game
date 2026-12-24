import 'dart:math';

import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/drawing/label.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Flying saucers that carry numbers down to a field, below a sign with the
/// sum. After the answer the right one shines, and the others fly off.
class AliensView extends StatelessWidget {
  const new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    this.isOver = false,
    this.chosen,
    super.key,
  });

  final AliensTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;

  /// Whether the answer is on show.
  final bool isOver;

  /// The alien the player tapped, or null when none was tapped in time.
  final int? chosen;

  /// Where the right saucer is after [ms], on a view of [size].
  static Offset winnerOf(AliensTask task, Size size, double ms) =>
      _Sky(task, size).placeOf(task.place, ms);

  @override
  Widget build(BuildContext context) => MetalRim(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _AliensPainter(
          task: task,
          taskMs: taskMs,
          feedbackMs: feedbackMs,
          isOver: isOver,
          chosen: chosen,
          isStill: lessMotionOf(context),
        ),
      ),
    ),
  );
}

/// Where everything is.
class _Sky {
  new(this.task, this.size)
    : lane = size.width / task.numbers.length,
      width = min(size.width / task.numbers.length * 0.86, size.height * 0.36),
      ground = size.height - 30,
      signHeight = (size.height * 0.2).clamp(46, 72);

  final AliensTask task;
  final Size size;
  final double lane;

  /// The width of a saucer.
  final double width;
  final double ground;
  final double signHeight;

  /// The middle of the saucer at [place] after [ms]. They start at different
  /// heights and all land at the same time.
  Offset placeOf(int place, double ms) {
    final start = signHeight + 14 + width * (0.55 + 0.14 * ((place * 2) % 5));
    final end = ground - width * 0.24;
    final way = partOf(ms, 0, task.landMs.toDouble());
    // They come out from behind the sign first.
    final enter = Curves.easeOutBack.transform(
      partOf(ms, 40.0 * place, 340 + 40.0 * place),
    );
    final y = start + (end - start) * way;
    return Offset(lane * (place + 0.5), y - (1 - enter) * (y + width));
  }
}

class _AliensPainter extends CustomPainter {
  new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    required this.isOver,
    required this.chosen,
    required this.isStill,
  }) : super(repaint: Listenable.merge([taskMs, feedbackMs]));

  final AliensTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;
  final bool isOver;
  final int? chosen;
  final bool isStill;

  static const List<Color> _colours = [
    Color(0xFFFF8FA8),
    Color(0xFF6FC3FF),
    Color(0xFFFFC95C),
    Color(0xFFB79BFF),
    Color(0xFF63D9A5),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final room = Offset.zero & size;
    final sky = _Sky(task, size);
    canvas
      ..save()
      ..clipRRect(
        RRect.fromRectAndRadius(room, const Radius.circular(MetalRim.radius)),
      )
      ..drawRect(
        room,
        Paint()
          ..shader = Blend.linear(room.topCenter, room.bottomCenter, const [
            Color(0xFF17153B),
            Color(0xFF4C3A86),
          ]),
      );
    _paintStars(canvas, size);
    _paintField(canvas, sky);
    for (var place = 0; place < task.numbers.length; place++) {
      if (place != task.place) _paintSaucer(canvas, sky, place);
    }
    _paintSaucer(canvas, sky, task.place);
    _paintSign(canvas, sky);
    canvas.restore();
  }

  void _paintStars(Canvas canvas, Size size) {
    final random = Random(11);
    for (var i = 0; i < 30; i++) {
      final beat = sin((taskMs.value + feedbackMs.value) / 600 + i * 2.1);
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height * 0.85,
        ),
        0.8 + random.nextDouble() * 1.3,
        Paint()..color = Colors.white.withValues(alpha: 0.4 + 0.3 * beat),
      );
    }
  }

  /// A field with a landing place below every saucer.
  void _paintField(Canvas canvas, _Sky sky) {
    final Size(:width, :height) = sky.size;
    canvas
      ..drawPath(
        Path()
          ..moveTo(0, sky.ground - 6)
          ..quadraticBezierTo(
            width * 0.3,
            sky.ground - 20,
            width * 0.6,
            sky.ground - 6,
          )
          ..quadraticBezierTo(
            width * 0.85,
            sky.ground - 16,
            width,
            sky.ground - 8,
          )
          ..lineTo(width, height)
          ..lineTo(0, height)
          ..close(),
        Paint()..color = const Color(0xFF2B6E57),
      )
      ..drawRect(
        Rect.fromLTRB(0, sky.ground + 4, width, height),
        Paint()..color = const Color(0xFF3C8A68),
      );
    // The closer they come, the faster it blinks.
    final left = 1 - partOf(taskMs.value, 0, task.landMs.toDouble());
    final beat = 0.5 + 0.5 * sin(taskMs.value / (60 + 190 * left));
    for (var place = 0; place < task.numbers.length; place++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(sky.lane * (place + 0.5), sky.ground + 11),
          width: sky.width * 0.8,
          height: 13,
        ),
        Paint()
          ..color = Color.lerp(
            const Color(0xFF2B6E57),
            const Color(0xFFFFE08A),
            isStill || isOver ? 0.3 : 0.15 + 0.6 * beat * (1 - left),
          )!,
      );
    }
  }

  void _paintSaucer(Canvas canvas, _Sky sky, int place) {
    final width = sky.width;
    final now = taskMs.value;
    final since = feedbackMs.value;
    final isRight = place == task.place;
    final isChosen = place == chosen;
    var middle = sky.placeOf(place, now);
    if (!isStill) {
      middle += Offset(
        width * 0.04 * sin(now / 260 + place * 2),
        width * 0.025 * sin(now / 170 + place),
      );
    }
    var tilt = isStill ? 0.0 : 0.09 * sin(now / 260 + place * 2 + 1);
    var scale = 1.0;
    var alpha = 1.0;
    if (isOver) {
      if (isRight) {
        scale = 1 + 0.12 * sin(pi * partOf(since, 60, 420));
      } else if (isChosen) {
        final t = partOf(since, 0, 420);
        middle += Offset(8 * sin(6 * pi * t) * (1 - t), 0);
        alpha = 1 - 0.45 * partOf(since, 420, 620);
      } else {
        // Nobody wants them, so they fly home.
        final t = Curves.easeIn.transform(
          partOf(since, 90.0 + 50 * place, 560.0 + 50 * place),
        );
        if (isStill) {
          alpha = 1 - 0.7 * t;
        } else {
          middle -= Offset(0, (middle.dy + width) * t);
          tilt += 0.25 * t;
        }
      }
    }
    canvas
      ..save()
      ..translate(middle.dx, middle.dy)
      ..rotate(tilt)
      ..scale(scale * width / 100);
    _paintShip(
      canvas,
      _colours[place % _colours.length],
      '${task.numbers[place]}',
      place,
      alpha: alpha,
      ring: !isOver
          ? null
          : isRight
          ? Palette.right
          : isChosen
          ? Palette.wrongOnPaper
          : null,
      isHappy: isOver && isRight && isChosen,
    );
    canvas.restore();
  }

  /// A saucer that is 100 wide, with its middle at the origin.
  void _paintShip(
    Canvas canvas,
    Color colour,
    String number,
    int place, {
    required double alpha,
    required Color? ring,
    required bool isHappy,
  }) {
    Paint fill(Color colour) =>
        Paint()..color = colour.withValues(alpha: colour.a * alpha);
    final dark = Color.lerp(colour, Palette.ink, 0.5)!;
    const body = Rect.fromLTRB(-48, -16, 48, 28);
    const glass = Rect.fromLTRB(-23, -47, 23, 2);
    final blink = (feedbackMs.value > 0 ? 0 : taskMs.value) / 160 + place;
    // The legs, the glass and who sits behind it.
    for (final x in const [-24.0, 24.0]) {
      canvas.drawLine(
        Offset(x * 0.8, 22),
        Offset(x, 35),
        Paint()
          ..color = dark.withValues(alpha: alpha)
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      );
    }
    final skin = fill(const Color(0xFF8BE36B));
    final ink = fill(Palette.ink);
    canvas
      ..drawOval(glass, fill(const Color(0x66D8F4FF)))
      ..drawLine(
        const Offset(0, -34),
        const Offset(0, -42),
        Paint()
          ..color = skin.color
          ..strokeWidth = 2.5,
      )
      ..drawCircle(const Offset(0, -43), 3, skin)
      ..drawOval(const Rect.fromLTRB(-14, -36, 14, -6), skin)
      ..drawCircle(const Offset(-5.5, -25), 5, fill(Colors.white))
      ..drawCircle(const Offset(5.5, -25), 5, fill(Colors.white))
      ..drawCircle(const Offset(-4.8, -24), 2.4, ink)
      ..drawCircle(const Offset(4.8, -24), 2.4, ink)
      ..drawArc(
        isHappy
            ? const Rect.fromLTRB(-6, -22, 6, -14)
            : const Rect.fromLTRB(-3.5, -20, 3.5, -16),
        0.2,
        pi - 0.4,
        false,
        Paint()
          ..color = ink.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round,
      )
      ..drawArc(
        glass.deflate(4),
        pi * 1.1,
        0.7,
        false,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.75 * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    if (ring != null) {
      canvas.drawOval(body.inflate(5), fill(ring));
    }
    canvas
      ..drawOval(body.shift(const Offset(0, 3)), fill(dark))
      ..drawOval(body, fill(colour));
    for (final x in const [-40.0, 40.0]) {
      canvas.drawCircle(
        Offset(x, 5),
        3.2,
        fill(sin(blink + x) > 0 ? const Color(0xFFFFF6C9) : dark),
      );
    }
    final plate = RRect.fromRectAndRadius(
      const Rect.fromLTRB(-33, -11, 33, 23),
      const Radius.circular(15),
    );
    canvas.drawRRect(plate, fill(Colors.white));
    paintLabel(
      canvas,
      number,
      const Offset(0, 6),
      size: number.length > 2 ? 27 : 31,
      colour: ink.color,
    );
  }

  /// The sum on a board at the top.
  void _paintSign(Canvas canvas, _Sky sky) {
    final width = min(sky.size.width - 40, sky.signHeight * 4.6);
    final sign = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        (sky.size.width - width) / 2,
        10,
        width,
        sky.signHeight - 4,
      ),
      const Radius.circular(12),
    );
    canvas
      ..drawRRect(
        sign.shift(const Offset(0, 4)),
        Paint()..color = const Color(0x55000000),
      )
      ..drawRRect(sign, Paint()..color = const Color(0xFFFFF6DC))
      ..drawRRect(
        sign,
        Paint()
          ..color = Palette.calculation
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
    paintLabel(
      canvas,
      isOver ? '${task.sum} = ${task.answer}' : task.sum,
      sign.center,
      size: min(sky.signHeight * 0.52, 34).toDouble() * (isOver ? 0.86 : 1),
      colour: Palette.ink,
    );
  }

  @override
  bool shouldRepaint(_AliensPainter old) => true;
}
