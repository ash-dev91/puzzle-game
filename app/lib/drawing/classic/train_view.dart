import 'dart:math';

import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/drawing/label.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A train that carries one number after another past. The last wagon is for
/// the total and stops in the middle.
class TrainView extends StatelessWidget {
  const new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    this.typed = '',
    this.wasRight,
    super.key,
  });

  final TrainTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;

  /// The total typed so far.
  final String typed;

  /// Null while the player can still answer.
  final bool? wasRight;

  /// The numbers and what they come to, such as `7 + 8 − 3 = 12`.
  static String sumOf(TrainTask task) => [
    for (final (place, number) in task.numbers.indexed)
      if (place == 0)
        '$number'
      else
        '${number < 0 ? '−' : '+'} ${number.abs()}',
    '= ${task.answer}',
  ].join(' ');

  @override
  Widget build(BuildContext context) => MetalRim(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _TrainPainter(
          task: task,
          taskMs: taskMs,
          feedbackMs: feedbackMs,
          typed: typed,
          wasRight: wasRight,
        ),
      ),
    ),
  );
}

class _TrainPainter extends CustomPainter {
  new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    required this.typed,
    required this.wasRight,
  }) : super(repaint: Listenable.merge([taskMs, feedbackMs]));

  final TrainTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;
  final String typed;
  final bool? wasRight;

  static const double _bank = 26;
  static const _adds = Color(0xFF3E8FD8);
  static const _takes = Color(0xFFE0503E);

  /// How far the train has come, in wagons. It brakes at the end.
  double get _way => min(taskMs.value, task.showMs) / task.eachMs;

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
            Color(0xFF8FD0F2),
            Color(0xFFF7EFD2),
          ]),
      );
    final wagon = size.width / TrainTask.wagonsInSight;
    // Room for the smoke and the sum above the train.
    final height = min(wagon * 0.62, (size.height - _bank) * 0.62);
    final rail = size.height - _bank;
    _paintLand(canvas, size, wagon, rail);
    _paintRails(canvas, size, wagon, rail);
    for (var i = task.numbers.length; i >= -1; i--) {
      final middle = task.placeOf(i, taskMs.value) * wagon;
      if (middle < -wagon || middle > size.width + wagon) continue;
      canvas
        ..save()
        ..translate(middle, rail - _bump(i));
      if (i < 0) {
        _paintEngine(canvas, wagon * 0.94, height);
      } else {
        _paintWagon(canvas, wagon * 0.94, height, i);
      }
      canvas.restore();
    }
    _paintSmoke(canvas, wagon, rail - height);
    if (wasRight != null) _paintSum(canvas, size, rail - height);
    canvas.restore();
  }

  /// Wagons shake a little on the rails while they roll.
  double _bump(int wagon) => taskMs.value >= task.showMs
      ? 0
      : 1.4 * sin(taskMs.value / 45 + wagon * 1.7).abs();

  void _paintLand(Canvas canvas, Size size, double wagon, double rail) {
    // Things far away pass more slowly.
    void hills(double speed, double length, double high, Color colour) {
      final shift = (_way * wagon * speed) % length;
      final path = Path()..moveTo(-shift - length, rail);
      for (var x = -shift - length; x < size.width + length; x += length) {
        path
          ..quadraticBezierTo(
            x + length * 0.25,
            rail - high,
            x + length * 0.5,
            rail - high * 0.35,
          )
          ..quadraticBezierTo(
            x + length * 0.75,
            rail - high * 0.9,
            x + length,
            rail,
          );
      }
      canvas.drawPath(path..close(), Paint()..color = colour);
    }

    hills(0.12, size.width * 0.8, size.height * 0.62, const Color(0xFFBCD9A3));
    hills(0.3, size.width * 0.55, size.height * 0.36, const Color(0xFF93C27F));
    final green = Paint()..color = const Color(0xFF4F9A5D);
    final wood = Paint()..color = const Color(0xFF7B5638);
    final gap = size.width * 0.62;
    final shift = (_way * wagon * 0.55) % gap;
    for (var x = -shift; x < size.width + gap; x += gap) {
      final high = size.height * 0.34;
      canvas
        ..drawRect(Rect.fromLTWH(x - 3, rail - high * 0.4, 6, high * 0.4), wood)
        ..drawCircle(Offset(x, rail - high * 0.62), high * 0.3, green)
        ..drawCircle(
          Offset(x - high * 0.17, rail - high * 0.44),
          high * 0.2,
          green,
        )
        ..drawCircle(
          Offset(x + high * 0.18, rail - high * 0.46),
          high * 0.21,
          green,
        );
    }
  }

  void _paintRails(Canvas canvas, Size size, double wagon, double rail) {
    canvas.drawRect(
      Rect.fromLTRB(0, rail, size.width, size.height),
      Paint()..color = const Color(0xFFCDB58D),
    );
    const gap = 24.0;
    final wood = Paint()..color = const Color(0xFF7B5638);
    for (var x = -(_way * wagon % gap); x < size.width; x += gap) {
      canvas.drawRect(Rect.fromLTWH(x, rail + 6, 13, 6), wood);
    }
    canvas.drawRect(
      Rect.fromLTRB(0, rail, size.width, rail + 5),
      Paint()..color = const Color(0xFF6E7486),
    );
  }

  /// Wheels at these [places], which turn as fast as the train rolls.
  void _paintWheels(Canvas canvas, List<double> places, double radius) {
    final wagon = radius / 0.09;
    final turn = -_way * wagon / radius;
    for (final x in places) {
      final middle = Offset(x, -radius);
      canvas
        ..drawCircle(middle, radius, Paint()..color = const Color(0xFF2E3347))
        ..drawCircle(
          middle,
          radius * 0.62,
          Paint()..color = const Color(0xFFB9BED0),
        );
      for (var i = 0; i < 2; i++) {
        final way = Offset.fromDirection(turn + i * pi / 2, radius * 0.6);
        canvas.drawLine(
          middle - way,
          middle + way,
          Paint()
            ..color = const Color(0xFF2E3347)
            ..strokeWidth = radius * 0.16,
        );
      }
    }
  }

  static void _edge(Canvas canvas, RRect box, Color colour) => canvas
    ..drawRRect(box, Paint()..color = colour)
    ..drawRRect(
      box,
      Paint()
        ..color = Color.lerp(colour, Palette.ink, 0.5)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

  /// The wagon at [place], with its wheels on the origin.
  void _paintWagon(Canvas canvas, double width, double height, int place) {
    final isTotal = place == task.numbers.length;
    final radius = height * 0.15;
    final number = isTotal ? 0 : task.numbers[place];
    final colour = isTotal
        ? switch (wasRight) {
            null => const Color(0xFFFFC44D),
            true => Palette.right,
            false => const Color(0xFFF08A7E),
          }
        : number < 0
        ? _takes
        : _adds;
    final box = Rect.fromLTRB(-width / 2, -height, width / 2, -radius * 1.1);
    // The hook to the wagon in front.
    canvas.drawRect(
      Rect.fromLTRB(-width * 0.56, -radius * 2, -width / 2, -radius * 1.5),
      Paint()..color = const Color(0xFF2E3347),
    );
    _edge(
      canvas,
      RRect.fromRectAndRadius(box, Radius.circular(height * 0.1)),
      colour,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          box.left + 6,
          box.top + 5,
          box.right - 6,
          box.top + height * 0.13,
        ),
        Radius.circular(height * 0.05),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );
    _paintWheels(canvas, [-width * 0.3, width * 0.3], radius);
    final plate = Rect.fromCenter(
      center: box.center + Offset(0, height * 0.02),
      width: width * 0.72,
      height: box.height * 0.62,
    );
    _edge(
      canvas,
      RRect.fromRectAndRadius(plate, Radius.circular(height * 0.1)),
      Colors.white,
    );
    final sign = place == 0
        ? ''
        : number < 0
        ? '−'
        : '+';
    final words = !isTotal
        ? '$sign${number.abs()}'
        : wasRight != null
        ? '${task.answer}'
        : typed.isEmpty
        ? '?'
        : typed;
    final since = feedbackMs.value;
    final pop = isTotal && (wasRight ?? false)
        ? 1 + 0.2 * sin(pi * partOf(since, 0, 300))
        : 1.0;
    paintLabel(
      canvas,
      words,
      plate.center,
      size: (plate.height * 0.8 * pop).roundToDouble(),
      colour: number < 0 ? const Color(0xFFB52A1B) : Palette.ink,
    );
  }

  void _paintEngine(Canvas canvas, double width, double height) {
    const colour = Color(0xFF2FA56B);
    final radius = height * 0.15;
    final floor = -radius * 1.1;
    final boiler = Rect.fromLTRB(
      -width * 0.42,
      -height * 0.72,
      width * 0.2,
      floor,
    );
    final cabin = Rect.fromLTRB(width * 0.12, -height * 1.06, width / 2, floor);
    final chimney = Rect.fromLTRB(
      -width * 0.33,
      -height * 1.02,
      -width * 0.21,
      -height * 0.7,
    );
    _edge(
      canvas,
      RRect.fromRectAndRadius(chimney, const Radius.circular(3)),
      const Color(0xFF2E3347),
    );
    _edge(
      canvas,
      RRect.fromRectAndCorners(
        boiler,
        topLeft: Radius.circular(height * 0.25),
        bottomLeft: Radius.circular(height * 0.08),
      ),
      colour,
    );
    _edge(
      canvas,
      RRect.fromRectAndRadius(cabin, Radius.circular(height * 0.07)),
      const Color(0xFFE0503E),
    );
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            cabin.left + width * 0.07,
            cabin.top + height * 0.14,
            cabin.right - width * 0.07,
            cabin.top + height * 0.46,
          ),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFFD9F2FF),
      )
      ..drawRect(
        Rect.fromLTRB(-width * 0.05, boiler.top, 0, floor),
        Paint()..color = const Color(0xFFFFD75E),
      )
      ..drawCircle(
        Offset(boiler.left + 3, boiler.center.dy - height * 0.08),
        height * 0.07,
        Paint()..color = const Color(0xFFFFF1B8),
      );
    _paintWheels(canvas, [-width * 0.3, -width * 0.06, width * 0.3], radius);
  }

  /// Puffs that stay behind the chimney.
  void _paintSmoke(Canvas canvas, double wagon, double roof) {
    final chimney =
        task.placeOf(-1, taskMs.value) * wagon - wagon * 0.94 * 0.27;
    if (chimney < -wagon * 1.2) return;
    for (var i = 0; i < 5; i++) {
      final age = (taskMs.value / 900 + i / 5) % 1;
      canvas.drawCircle(
        Offset(chimney + wagon * 0.5 * age, roof - 4 - 34 * age),
        5 + 12 * age,
        Paint()..color = Colors.white.withValues(alpha: 0.8 * (1 - age)),
      );
    }
  }

  /// All the numbers once more, after the answer.
  void _paintSum(Canvas canvas, Size size, double roof) {
    final sum = TrainView.sumOf(task);
    final shown = partOf(feedbackMs.value, 60, 220);
    final middle = Offset(size.width / 2, max(24, roof / 2));
    // Lexend is about half as wide as it is high.
    final letters = min(22, (size.width - 48) / sum.length / 0.56).toDouble();
    final sign = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: middle,
        width: size.width - 20,
        height: min(letters * 1.9, roof - 6),
      ),
      const Radius.circular(10),
    );
    canvas
      ..drawRRect(
        sign,
        Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: shown),
      )
      ..drawRRect(
        sign,
        Paint()
          ..color = Palette.darkMetal.withValues(alpha: shown)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    if (shown < 1) return;
    paintLabel(canvas, sum, middle, size: letters, colour: Palette.ink);
  }

  @override
  bool shouldRepaint(_TrainPainter old) => true;
}
