import 'dart:math';

import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/drawing/outline.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

const Color _white = Palette.text;
const Color _shade = Palette.quietText;

final Path _birdBody = outline(
  'M0 22L-6 10l14 7c8-12 26-12 32 0l10 4-10 5C34 42 6 42 0 22z',
);
final Path _birdBelly = outline('M5 26c6 11 24 11 30 0c-9 4-21 4-30 0z');
final Path _birdWing = outline('M12 20C14 4 22-4 34-6c2 14-4 24-12 28z');
final Path _planeWings = outline('M50 14L0 0l12 17zM50 14L25 23l13 11z');
final Path _planeFold = outline('M50 14L12 17l4 19 9-13z');
final Path _balloonStrings = outline('M8 30l8 16h8l8-16');
final Path _balloonStripe = outline('M20-1c-9 6-9 32 0 38c9-6 9-32 0-38z');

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

/// Draws a flyer with its middle at the origin, about 50 units wide.
///
/// It moves on its place with [time], in seconds: a bird beats its wings, a
/// plane rocks and a balloon sways. Null draws it at rest.
void paintFlyer(
  Canvas canvas,
  FlyerKind kind,
  FlyerColour colour, {
  required bool goesLeft,
  double? time,
  double opacity = 1,
}) {
  Paint paint(Color colour) =>
      Paint()..color = colour.withValues(alpha: opacity);
  Color shaded(Color colour) => Color.lerp(colour, Palette.ink, 0.3)!;
  canvas.save();
  if (goesLeft) canvas.scale(-1, 1);
  switch (kind) {
    case FlyerKind.bird:
      final body = colour.paint ?? Palette.calculation;
      final beat = time == null ? null : _wingBeat(time);
      if (beat != null) {
        // The body rises as the wings push down.
        canvas
          ..translate(0, 3.2 * beat.lift)
          ..rotate(-0.05 - 0.07 * beat.lift);
      }
      void wing({required bool isFar}) {
        final up = beat == null ? 1.0 : (isFar ? beat.farWing : beat.wing);
        canvas
          ..save()
          ..translate(isFar ? 5 : 0, 20)
          // The tip swings back as the wing goes down.
          ..skew(-0.22 * (1 - up), 0)
          ..scale(1, up)
          ..translate(0, -20)
          ..drawPath(_birdWing, paint(isFar ? shaded(_white) : _white))
          ..restore();
      }
      canvas.translate(-22, -18);
      if (beat != null) wing(isFar: true);
      canvas
        ..drawPath(_birdBody, paint(body))
        ..drawPath(_birdBelly, paint(shaded(body)));
      wing(isFar: false);
      canvas.drawCircle(const Offset(33, 18), 2.5, paint(Palette.ink));
    case FlyerKind.plane:
      final tint = colour.paint;
      if (time != null) {
        canvas
          ..translate(0, 2.4 * sin(2.6 * time))
          ..rotate(0.09 * cos(2.6 * time));
      }
      canvas
        ..translate(-25, -18)
        ..drawPath(_planeWings, paint(tint ?? _white))
        ..drawPath(_planeFold, paint(tint == null ? _shade : shaded(tint)));
    case FlyerKind.balloon:
      final ball = colour.paint ?? Palette.memory;
      if (time != null) {
        canvas
          ..translate(0, -20 + 1.4 * sin(1.7 * time))
          // The basket swings below the ball.
          ..rotate(0.13 * sin(2.3 * time))
          ..translate(0, 20);
      }
      canvas
        ..translate(-20, -27)
        ..drawPath(
          _balloonStrings,
          paint(_white)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        )
        ..drawCircle(const Offset(20, 18), 19, paint(ball))
        ..drawPath(_balloonStripe, paint(shaded(ball)))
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

/// One moment of a wing beat. The wings go from 1 for up to -1 for down, and
/// the body from -1 for high to 1 for low.
typedef _WingBeat = ({double wing, double farWing, double lift});

/// A few quick beats, and then a short glide with the wings half up.
_WingBeat _wingBeat(double time) {
  const beatSeconds = 0.34;
  double wingAt(double time) {
    final part = time / beatSeconds % 1;
    // Down fast and up slowly.
    const down = 0.42;
    final wave = part < down
        ? cos(pi * part / down)
        : -cos(pi * (part - down) / (1 - down));
    final glide = _glideAt(time);
    return 0.05 + 0.95 * wave * (1 - glide) + 0.4 * glide;
  }

  final part = time / beatSeconds % 1;
  return (
    wing: wingAt(time),
    farWing: wingAt(time - 0.03),
    lift: sin(2 * pi * part) * (1 - _glideAt(time)) * -1,
  );
}

/// How much a bird glides, from 0 for not at all to 1.
double _glideAt(double time) {
  final wave = sin(2 * pi * time / 2.72);
  return Curves.easeInOut.transform(((wave - 0.55) * 4).clamp(0, 1));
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
    label: say('The sky', 'السماء'),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const RepaintBoundary(child: CustomPaint(painter: _SkyPainter())),
          RepaintBoundary(
            child: CustomPaint(
              painter: _FlyersPainter(question, clock, lessMotion),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SkyPainter extends CustomPainter {
  const new();

  static final Path _farHills = outline(
    'M0 356q50-34 104-14t96-22 142 20v100H0z',
  );
  static final Path _hills = outline('M0 372q60-40 120-12t110-6 112-10v96H0z');

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawRect(
        Offset.zero & size,
        Paint()
          ..shader = Blend.linear(Offset.zero, Offset(0, size.height), const [
            Color(0xFF172C49),
            Color(0xFF2B527F),
          ]),
      )
      ..translate(0, size.height)
      ..scale(size.width / 342)
      ..translate(0, -440)
      ..drawPath(_farHills, Paint()..color = const Color(0xFF2A4E79))
      ..drawPath(_hills, Paint()..color = const Color(0xFF213F66));
  }

  @override
  bool shouldRepaint(_SkyPainter old) => false;
}

class _FlyersPainter extends CustomPainter {
  const new(this.question, this.clock, this.lessMotion) : super(repaint: clock);

  final VisualQuestion question;
  final ValueListenable<int> clock;
  final bool lessMotion;

  /// Where each cloud starts, how high and how large it is, and its speed, as
  /// parts of the sky's width and height.
  static const List<(double, double, double, double)> _clouds = [
    (0.18, 0.16, 0.34, 0.012),
    (0.74, 0.34, 0.26, 0.018),
    (0.42, 0.60, 0.40, 0.009),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    _paintClouds(canvas, size);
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
        // Each starts at another moment, so that they don't move as one.
        time: lessMotion ? null : (clock.value + 1.7 * flyer.startMs) / 1000,
        opacity: lessMotion ? sin(pi * done).clamp(0, 0.5) * 2 : 1,
      );
      canvas.restore();
    }
  }

  /// Clouds so faint that nobody counts them.
  void _paintClouds(Canvas canvas, Size size) {
    final seconds = lessMotion ? 0.0 : clock.value / 1000;
    final paint = Paint()..color = _white.withValues(alpha: 0.055);
    for (final (start, height, width, speed) in _clouds) {
      final wide = width * size.width;
      final x = (start + speed * seconds) % 1.4 - 0.2;
      final middle = Offset(x * size.width, height * size.height);
      final cloud = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: middle, width: wide, height: wide * 0.22),
            Radius.circular(wide * 0.11),
          ),
        );
      for (final (dx, radius) in const [(-0.16, 0.15), (0.1, 0.2)]) {
        cloud.addOval(
          Rect.fromCircle(
            center: middle + Offset(dx * wide, -0.08 * wide),
            radius: radius * wide,
          ),
        );
      }
      canvas.drawPath(cloud, paint);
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
