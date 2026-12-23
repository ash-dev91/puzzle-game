import 'dart:math';

import 'package:brain_crown/drawing/area_icon.dart';
import 'package:brain_crown/drawing/label.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The coloured top of a Classic round: the time, what to do, and the points.
class RoundHeader extends StatelessWidget {
  const new({
    required this.round,
    required this.leftMs,
    required this.request,
    required this.onQuit,
    super.key,
  });

  /// From this many right answers in a row on, the clock glows.
  static const streak = 3;

  final ClassicRound round;
  final ValueListenable<double> leftMs;

  /// What to do now.
  final String request;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final area = round.exercise.area;
    final ink = text.labelLarge!.copyWith(color: Palette.ink);
    final isOnStreak = round.rightInARow >= streak;
    return Material(
      color: area.colour,
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: SafeArea(
        bottom: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxContentWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 20, 18),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: onQuit,
                        tooltip: 'Stop',
                        iconSize: 30,
                        color: Palette.ink,
                        icon: const Icon(Icons.close_rounded),
                      ),
                      const SizedBox(width: 4),
                      AreaIcon(area, colour: Palette.ink),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Pop(
                          trigger: isOnStreak ? round.rightInARow : null,
                          size: 0.1,
                          child: OneLine(
                            isOnStreak
                                ? '${round.rightInARow} in a row!'
                                : round.exercise.title,
                            style: ink,
                          ),
                        ),
                      ),
                      Pop(
                        trigger: round.score,
                        size: 0.16,
                        child: Glide(
                          value: round.score.toDouble(),
                          duration: const Duration(milliseconds: 420),
                          builder: (context, shown) => Text(
                            '${shown.round()}',
                            semanticsLabel: '${round.score} points',
                            style: text.headlineSmall!.copyWith(
                              color: Palette.ink,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const SizedBox(width: 10),
                      Glide(
                        value: isOnStreak ? 1 : 0,
                        builder: (context, glow) => CustomPaint(
                          size: const Size.square(68),
                          painter: _ClockPainter(leftMs, glow),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: SizedBox(
                          height: 68,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Entrance(
                              key: ValueKey(request),
                              duration: const Duration(milliseconds: 260),
                              from: const Offset(14, 0),
                              child: Semantics(
                                liveRegion: true,
                                child: _Request(
                                  request,
                                  style: text.titleLarge!.copyWith(
                                    fontSize: 23,
                                    height: 1.2,
                                    color: Palette.ink,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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

/// What to do, on as many lines as it needs. It is drawn smaller when large
/// text would not fit, so no word is ever cut off.
class _Request extends StatelessWidget {
  const new(this.words, {required this.style});

  final String words;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, room) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: room.maxWidth),
        child: Text(words, style: style),
      ),
    ),
  );
}

/// A ring that empties, with the seconds in its middle. It beats in the last
/// five seconds.
class _ClockPainter extends CustomPainter {
  new(this.leftMs, this.glow) : super(repaint: leftMs);

  final ValueListenable<double> leftMs;

  /// How much it glows, from 0 to 1.
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    final left = leftMs.value;
    final seconds = (left / 1000).ceil();
    final middle = size.center(Offset.zero);
    if (left < 5000 && left > 0) {
      final sinceBeat = 1 - (left / 1000) % 1;
      final beat = 0.14 * exp(-5 * sinceBeat);
      canvas
        ..translate(middle.dx, middle.dy)
        ..scale(1 + beat)
        ..translate(-middle.dx, -middle.dy);
    }
    final radius = size.width / 2 - 5;
    if (glow > 0) {
      canvas.drawCircle(
        middle,
        radius + 7,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.75 * glow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
    }
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawCircle(
        middle,
        radius,
        ring..color = Palette.ink.withValues(alpha: 0.22),
      )
      ..drawArc(
        Rect.fromCircle(center: middle, radius: radius),
        -pi / 2,
        -2 * pi * left / ClassicRound.lengthMs,
        false,
        ring..color = Palette.ink,
      );
    paintLabel(canvas, '$seconds', middle, size: 25, colour: Palette.ink);
  }

  @override
  bool shouldRepaint(_ClockPainter old) => old.glow != glow;
}
