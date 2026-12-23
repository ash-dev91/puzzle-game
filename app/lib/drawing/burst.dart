import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// How a burst of small pieces looks.
enum BurstKind {
  /// Sparks that fly off a right answer.
  sparks(count: 26, speed: 430, gravity: 260, drag: 3.4, size: 11),

  /// Paper that falls after the crown lands.
  confetti(count: 90, speed: 620, gravity: 640, drag: 1.9, size: 11);

  new({
    required this.count,
    required this.speed,
    required this.gravity,
    required this.drag,
    required this.size,
  });

  final int count;

  /// In units a second, as are [gravity] and [drag].
  final double speed;
  final double gravity;
  final double drag;
  final double size;
}

/// Pieces that fly away from [origin] as [time] goes from 0 to 1. It paints
/// nothing before and after.
class BurstPainter extends CustomPainter {
  new({
    required this.time,
    required this.origin,
    required this.colours,
    required this.length,
    this.kind = BurstKind.sparks,
    this.strength = 1,
  }) : super(repaint: time);

  final ValueListenable<double> time;
  final Offset origin;
  final List<Color> colours;

  /// How long the burst takes.
  final Duration length;
  final BurstKind kind;

  /// Makes the pieces larger and faster, above 1.
  final double strength;

  late final List<_Piece> _pieces = _scatter(kind, Random(7));

  static List<_Piece> _scatter(BurstKind kind, Random random) => [
    for (var i = 0; i < kind.count; i++)
      switch (kind) {
        BurstKind.sparks => _Piece(
          angle: 2 * pi * (i + 0.7 * random.nextDouble()) / kind.count,
          speed: 0.45 + 0.75 * random.nextDouble(),
          size: 0.45 + 0.75 * random.nextDouble(),
          spin: 5 * (random.nextDouble() - 0.5),
          isRound: i.isEven,
        ),
        // Up and out, like a fountain.
        BurstKind.confetti => _Piece(
          angle: -pi / 2 + 2.3 * (random.nextDouble() - 0.5),
          speed: 0.35 + 0.8 * random.nextDouble(),
          size: 0.6 + 0.6 * random.nextDouble(),
          spin: 16 * (random.nextDouble() - 0.5),
          isRound: i % 4 == 0,
        ),
      },
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    if (t <= 0 || t >= 1) return;
    final seconds = t * length.inMicroseconds / 1e6;
    final paint = Paint();
    if (kind == BurstKind.sparks) {
      final ring = Curves.easeOutCubic.transform(t);
      canvas.drawCircle(
        origin,
        20 + 80 * strength * ring,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12 * (1 - ring)
          ..color = colours.first.withValues(alpha: 0.7 * (1 - ring)),
      );
    }
    for (final (i, piece) in _pieces.indexed) {
      // How far a thrown piece gets when the air slows it down.
      final reach = (1 - exp(-kind.drag * seconds)) / kind.drag;
      final way = kind.speed * strength * piece.speed * reach;
      final fall = kind.gravity * (seconds - reach) / kind.drag;
      final shrink = 1 - Curves.easeIn.transform(max(0, (t - 0.55) / 0.45));
      final side = kind.size * strength * piece.size * shrink;
      canvas
        ..save()
        ..translate(
          origin.dx + cos(piece.angle) * way,
          origin.dy + sin(piece.angle) * way + fall,
        )
        ..rotate(piece.angle + piece.spin * seconds);
      paint.color = colours[i % colours.length];
      if (piece.isRound) {
        canvas.drawCircle(Offset.zero, side / 2, paint);
      } else {
        // Paper turns over as it falls.
        final turn = kind == BurstKind.confetti
            ? cos(piece.spin * seconds * 1.7).abs()
            : 0.5;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: side * 1.3,
              height: side * max(0.15, turn),
            ),
            Radius.circular(side * 0.18),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(BurstPainter old) =>
      old.time != time ||
      old.origin != origin ||
      old.kind != kind ||
      old.strength != strength;
}

class _Piece {
  const new({
    required this.angle,
    required this.speed,
    required this.size,
    required this.spin,
    required this.isRound,
  });

  final double angle;
  final double speed;
  final double size;
  final double spin;
  final bool isRound;
}
