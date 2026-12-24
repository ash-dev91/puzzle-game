import 'dart:math';

import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/drawing/label.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A phone with a number on its screen. It rings and shakes, and then the
/// screen goes dark and takes what the player types.
class PhoneView extends StatelessWidget {
  const new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    this.typed = '',
    this.wasRight,
    super.key,
  });

  final PhoneTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;

  /// The digits typed so far.
  final String typed;

  /// Null while the player can still answer.
  final bool? wasRight;

  /// From one ring to the next.
  static const int ringMs = 700;

  @override
  Widget build(BuildContext context) => MetalRim(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _PhonePainter(
          task: task,
          taskMs: taskMs,
          feedbackMs: feedbackMs,
          typed: typed,
          wasRight: wasRight,
          isStill: lessMotionOf(context),
        ),
      ),
    ),
  );
}

class _PhonePainter extends CustomPainter {
  new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    required this.typed,
    required this.wasRight,
    required this.isStill,
  }) : super(repaint: Listenable.merge([taskMs, feedbackMs]));

  final PhoneTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;
  final String typed;
  final bool? wasRight;

  /// Whether the phone doesn't shake.
  final bool isStill;

  static const _light = Color(0xFFC9E8A8);
  static const _dark = Color(0xFF5C7550);
  static const _digit = Color(0xFF1D2E1F);

  /// How bright the screen is, from 0 to 1.
  double get _brightness {
    if (wasRight != null) return partOf(feedbackMs.value, 0, 160);
    final end = task.showMs.toDouble();
    return partOf(taskMs.value, 0, 120) *
        (1 - partOf(taskMs.value, end - 110, end));
  }

  /// How strongly it rings, from 0 to 1. It rings in short bursts.
  double get _ring {
    if (isStill || wasRight != null || taskMs.value >= task.showMs) return 0;
    final beat = taskMs.value % PhoneView.ringMs;
    return partOf(beat, 0, 40) * (1 - partOf(beat, 330, 420));
  }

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
            Color(0xFF2B5F93),
            Color(0xFF173A5F),
          ]),
      );
    final ring = _ring;
    final now = taskMs.value;
    // The body runs on below the picture, towards the keys.
    final width = min(size.width * 0.8, size.height * 1.5);
    final body = Rect.fromLTRB(
      size.width / 2 - width / 2,
      size.height * 0.13,
      size.width / 2 + width / 2,
      size.height + 60,
    );
    _paintWaves(canvas, body, ring, now);
    final since = feedbackMs.value;
    final hop = wasRight ?? false
        ? size.height * 0.05 * sin(pi * partOf(since, 40, 320))
        : 0.0;
    final shake = (wasRight ?? true) || isStill
        ? 0.0
        : 8 * sin(6 * pi * partOf(since, 0, 420)) * (1 - partOf(since, 0, 420));
    canvas
      ..translate(size.width / 2 + shake, size.height)
      ..rotate(0.022 * ring * sin(now / 11))
      ..translate(-size.width / 2, -size.height - hop);
    _paintBody(canvas, body, size);
    canvas.restore();
  }

  /// Arcs on both sides of a phone that rings.
  void _paintWaves(Canvas canvas, Rect body, double ring, double now) {
    if (ring == 0) return;
    for (final side in const [-1, 1]) {
      for (var i = 0; i < 3; i++) {
        final reach = 12.0 + 13 * i;
        final beat = 0.5 + 0.5 * sin(now / 70 - i * 1.3);
        canvas.drawArc(
          Rect.fromCircle(
            center: Offset(
              side < 0 ? body.left + 14 : body.right - 14,
              body.top + 40,
            ),
            radius: reach + 12,
          ),
          side < 0 ? pi - 0.65 : -0.65,
          1.3,
          false,
          Paint()
            ..color = Colors.white.withValues(alpha: ring * (0.25 + 0.6 * beat))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  void _paintBody(Canvas canvas, Rect body, Size size) {
    final corner = Radius.circular(body.width * 0.13);
    final shell = RRect.fromRectAndRadius(body, corner);
    final aerial = Rect.fromLTRB(
      body.right - body.width * 0.2,
      body.top - size.height * 0.1,
      body.right - body.width * 0.12,
      body.top + 20,
    );
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(aerial, const Radius.circular(8)),
        Paint()..color = const Color(0xFFC94F1E),
      )
      ..drawRRect(
        shell.shift(const Offset(0, 5)),
        Paint()..color = const Color(0x55000000),
      )
      ..drawRRect(
        shell,
        Paint()
          ..shader = Blend.linear(body.topLeft, body.bottomRight, const [
            Color(0xFFFF9A55),
            Color(0xFFDD5F24),
          ]),
      )
      ..drawRRect(
        shell.deflate(3),
        Paint()
          ..color = const Color(0x55FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    // The holes to listen to.
    final speaker = Offset(body.center.dx, body.top + size.height * 0.085);
    for (var i = -2; i <= 2; i++) {
      canvas.drawCircle(
        speaker + Offset(i * 10.0, 0),
        2.6,
        Paint()..color = const Color(0xFF7A2F0E),
      );
    }
    final screen = Rect.fromLTRB(
      body.left + body.width * 0.07,
      body.top + size.height * 0.17,
      body.right - body.width * 0.07,
      size.height - 16,
    );
    final light = _brightness;
    final glass = Color.lerp(_dark, _light, light)!;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(screen.inflate(6), const Radius.circular(12)),
        Paint()..color = const Color(0xFF33261F),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(screen, const Radius.circular(7)),
        Paint()..color = glass,
      );
    _paintDigits(canvas, screen, light);
  }

  /// The number while it shows and after the answer, and otherwise a place
  /// for each digit.
  void _paintDigits(Canvas canvas, Rect screen, double light) {
    final shows = wasRight != null || taskMs.value < task.showMs;
    final groups = NumberQuestion.grouped(task.digits).split(' ');
    // Two rows leave more room for a long number.
    final rows = task.digits.length > 6
        ? [
            groups.take(groups.length - 1).toList(),
            [groups.last],
          ]
        : [groups];
    final hasNote = wasRight == false;
    final height = screen.height - (hasNote ? 22 : 0);
    // A place between two groups is half as wide as a digit.
    double widthOf(List<String> row) =>
        row.join().length + 0.5 * (row.length - 1);
    final cell = min(
      (screen.width - 20) / rows.map(widthOf).reduce(max),
      height / rows.length * 0.86,
    );
    var place = 0;
    for (final (i, row) in rows.indexed) {
      final y = screen.top + height * (i + 0.5) / rows.length;
      var x = screen.center.dx - widthOf(row) * cell / 2 + cell / 2;
      for (final group in row) {
        for (var j = 0; j < group.length; j++) {
          _paintPlace(canvas, Offset(x, y), cell, place++, light, shows: shows);
          x += cell;
        }
        x += cell / 2;
      }
    }
    if (hasNote) {
      paintLabel(
        canvas,
        say(
          'You typed ${NumberQuestion.grouped(typed)}',
          'كتبت ${leftToRight(NumberQuestion.grouped(typed))}',
        ),
        Offset(screen.center.dx, screen.bottom - 15),
        size: 14,
        colour: _digit,
      );
    }
  }

  void _paintPlace(
    Canvas canvas,
    Offset middle,
    double cell,
    int place,
    double light, {
    required bool shows,
  }) {
    final size = min(cell * 1.35, 54).toDouble();
    if (shows) {
      final isMissed = wasRight == false && typed[place] != task.digits[place];
      return _write(
        canvas,
        task.digits[place],
        middle,
        size,
        (isMissed ? const Color(0xFFB3122B) : _digit).withValues(alpha: light),
      );
    }
    if (place < typed.length) {
      return _write(canvas, typed[place], middle, size, Colors.white);
    }
    canvas.drawLine(
      middle + Offset(-cell * 0.27, size * 0.36),
      middle + Offset(cell * 0.27, size * 0.36),
      Paint()
        ..color = place == typed.length
            ? Colors.white
            : Colors.white.withValues(alpha: 0.45)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );
  }

  void _write(Canvas canvas, String digit, Offset at, double size, Color ink) =>
      paintLabel(canvas, digit, at, size: size, colour: ink);

  @override
  bool shouldRepaint(_PhonePainter old) => true;
}
