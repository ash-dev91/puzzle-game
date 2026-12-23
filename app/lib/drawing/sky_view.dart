import 'dart:math';

import 'package:brain_crown/drawing/outline.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

const Color _white = Palette.text;
const Color _shade = Palette.quietText;

final Path _birdBody = outline(
  'M0 22L-6 10l14 7c8-12 26-12 32 0l10 4-10 5C34 42 6 42 0 22z',
);
final Path _birdWing = outline('M12 20C14 4 22-4 34-6c2 14-4 24-12 28z');
final Path _planeWings = outline('M50 14L0 0l12 17zM50 14L25 23l13 11z');
final Path _planeFold = outline('M50 14L12 17l4 19 9-13z');
final Path _balloonStrings = outline('M8 30l8 16h8l8-16');

extension on FlyerColour {
  /// The three colours also differ in brightness, for players who can't tell
  /// red from green.
  Color? get paint => switch (this) {
    FlyerColour.plain => null,
    FlyerColour.blue => const Color(0xFF4DA3FF),
    FlyerColour.red => const Color(0xFFE8484F),
    FlyerColour.green => const Color(0xFF9BE870),
  };
}

/// Draws a flyer with its middle at the origin, about 50 units wide. [flap]
/// moves a bird's wing, from 0 for up to 1 for down.
void paintFlyer(
  Canvas canvas,
  FlyerKind kind,
  FlyerColour colour, {
  required bool goesLeft,
  double flap = 0,
  double opacity = 1,
}) {
  Paint paint(Color colour) =>
      Paint()..color = colour.withValues(alpha: opacity);
  canvas.save();
  if (goesLeft) canvas.scale(-1, 1);
  switch (kind) {
    case FlyerKind.bird:
      canvas
        ..translate(-22, -18)
        ..drawPath(_birdBody, paint(colour.paint ?? Palette.calculation))
        ..save()
        ..translate(0, 20)
        ..scale(1, 1 - 1.35 * flap)
        ..translate(0, -20)
        ..drawPath(_birdWing, paint(_white))
        ..restore()
        ..drawCircle(const Offset(33, 18), 2.5, paint(Palette.ink));
    case FlyerKind.plane:
      final tint = colour.paint;
      canvas
        ..translate(-25, -18)
        ..drawPath(_planeWings, paint(tint ?? _white))
        ..drawPath(
          _planeFold,
          paint(tint == null ? _shade : Color.lerp(tint, Palette.ink, 0.35)!),
        );
    case FlyerKind.balloon:
      canvas
        ..translate(-20, -27)
        ..drawPath(
          _balloonStrings,
          paint(_white)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        )
        ..drawCircle(
          const Offset(20, 18),
          19,
          paint(colour.paint ?? Palette.memory),
        )
        ..drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(13, 45, 14, 10),
            const Radius.circular(2),
          ),
          paint(_white),
        );
  }
  canvas.restore();
}

/// The sky that flyers cross. It repaints with [clock], the milliseconds since
/// the show began, without rebuilding any widget.
class SkyView extends StatelessWidget {
  const new({
    required this.question,
    required this.clock,
    required this.lessMotion,
    super.key,
  });

  final VisualQuestion question;
  final ValueListenable<int> clock;

  /// Fades flyers in and out in place instead of moving them.
  final bool lessMotion;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'The sky',
    child: ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: CustomPaint(
        painter: const _SkyPainter(),
        foregroundPainter: _FlyersPainter(question, clock, lessMotion),
        size: Size.infinite,
      ),
    ),
  );
}

class _SkyPainter extends CustomPainter {
  const new();

  static final Path _hills = outline('M0 372q60-40 120-12t110-6 112-10v96H0z');

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = const Color(0xFF1F3A5C))
      ..translate(0, size.height)
      ..scale(size.width / 342)
      ..translate(0, -440)
      ..drawPath(_hills, Paint()..color = const Color(0xFF2A4D78));
  }

  @override
  bool shouldRepaint(_SkyPainter old) => false;
}

class _FlyersPainter extends CustomPainter {
  const new(this.question, this.clock, this.lessMotion) : super(repaint: clock);

  final VisualQuestion question;
  final ValueListenable<int> clock;
  final bool lessMotion;

  @override
  void paint(Canvas canvas, Size size) {
    const lanes = VisualQuestion.lanes;
    final laneHeight = size.height / lanes;
    // Small enough for its lane, and for the gap between two in one lane.
    final scale = min(laneHeight * 0.92 / 56, size.width * 0.14 / 56);
    final halfWidth = 28 * scale;
    final places = <int, int>{};
    for (final flyer in question.flyers) {
      final place = places.update(flyer.lane, (n) => n + 1, ifAbsent: () => 0);
      final done = (clock.value - flyer.startMs) / question.crossMs;
      if (done <= 0 || done >= 1) continue;
      final travelled = lessMotion
          ? ((place * 2 + flyer.lane * 3) % 5 + 0.5) / 5
          : (flyer.goesLeft ? 1 - done : done);
      final x = lessMotion
          ? travelled * size.width
          : -halfWidth + travelled * (size.width + 2 * halfWidth);
      canvas
        ..save()
        ..translate(x, (flyer.lane + 0.5) * laneHeight)
        ..scale(scale);
      paintFlyer(
        canvas,
        flyer.kind,
        flyer.colour,
        goesLeft: flyer.goesLeft,
        flap: lessMotion
            ? 0
            : (1 + sin((clock.value + flyer.startMs) / 70)) / 2,
        opacity: lessMotion ? sin(pi * done).clamp(0, 0.5) * 2 : 1,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_FlyersPainter old) =>
      old.question != question || old.lessMotion != lessMotion;
}

/// One still flyer, to show what to count.
class FlyerIcon extends StatelessWidget {
  const new(
    this.kind, {
    this.colour = FlyerColour.plain,
    this.size = 40,
    super.key,
  });

  final FlyerKind kind;
  final FlyerColour colour;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _FlyerIconPainter(kind, colour),
  );
}

class _FlyerIconPainter extends CustomPainter {
  const new(this.kind, this.colour);

  final FlyerKind kind;
  final FlyerColour colour;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(size.shortestSide / 58);
    paintFlyer(canvas, kind, colour, goesLeft: false);
  }

  @override
  bool shouldRepaint(_FlyerIconPainter old) =>
      old.kind != kind || old.colour != colour;
}
