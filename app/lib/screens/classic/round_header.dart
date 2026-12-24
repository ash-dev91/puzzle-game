import 'dart:math';

import 'package:brain_crown/drawing/label.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/screens/puzzle/puzzle_header.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The top of a Classic round: the points, the time and what to do.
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
    final isOnStreak = round.rightInARow >= streak;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ChalkBar(
          title: isOnStreak
              ? say(
                  '${round.rightInARow} in a row!',
                  '${round.rightInARow} على التوالي!',
                )
              : round.exercise.title,
          sideWidth: 70,
          left: QuitButton(onQuit),
          right: _Points(round.score),
        ),
        MetalTray(
          child: Row(
            spacing: 14,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Glide(
                    value: isOnStreak ? 1 : 0,
                    builder: (context, glow) => CustomPaint(
                      size: const Size.square(62),
                      painter: _ClockPainter(leftMs, glow),
                    ),
                  ),
                  if (round.wrongCount > 0)
                    _TimeLost(key: ValueKey(round.wrongCount)),
                ],
              ),
              Expanded(
                child: Container(
                  height: 58,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Palette.paper,
                    border: Border.all(color: Palette.darkMetal, width: 2),
                    borderRadius: BorderRadius.circular(29),
                  ),
                  child: Entrance(
                    key: ValueKey(request),
                    duration: const Duration(milliseconds: 260),
                    from: const Offset(14, 0),
                    child: Semantics(
                      liveRegion: true,
                      child: _Request(
                        request,
                        style: plainStyle(
                          18,
                          Palette.ink,
                        ).copyWith(fontWeight: FontWeight.w500, height: 1.2),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The seconds that a wrong answer costs. They fly off the clock once.
class _TimeLost extends StatelessWidget {
  const new({super.key});

  static const int _seconds = ClassicRound.wrongCostMs ~/ 1000;

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    start: 30,
    top: -6,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1500),
      builder: (context, t, words) => t == 1
          ? const SizedBox.shrink()
          : Opacity(
              opacity: 1 - partOf(t, 0.7, 1),
              child: Transform.translate(
                offset: lessMotionOf(context)
                    ? Offset.zero
                    : Offset(0, 14 - 24 * Curves.easeOut.transform(t)),
                child: words,
              ),
            ),
      child: Semantics(
        liveRegion: true,
        label: say('$_seconds seconds less', 'خسرت $_seconds ثانية'),
        excludeSemantics: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Palette.wrongOnPaper,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
            child: Text(
              say('−$_seconds s', '${leftToRight('−$_seconds')} ث'),
              style: plainStyle(16, Colors.white),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The points so far, which count up.
class _Points extends StatelessWidget {
  const new(this.score);

  final int score;

  @override
  Widget build(BuildContext context) => Pop(
    trigger: score,
    size: 0.16,
    child: Glide(
      value: score.toDouble(),
      duration: const Duration(milliseconds: 420),
      builder: (context, shown) => Semantics(
        label: say('$score points', Arabic.points(score)),
        excludeSemantics: true,
        child: OneLine(
          '${shown.round()}',
          alignment: Alignment.center,
          style: plainStyle(24, Palette.visual),
        ),
      ),
    ),
  );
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

      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: room.maxWidth),
        child: Text(words, style: style, textAlign: TextAlign.center),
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
    paintLabel(canvas, '$seconds', middle, size: 23, colour: Palette.ink);
  }

  @override
  bool shouldRepaint(_ClockPainter old) => old.glow != glow;
}
