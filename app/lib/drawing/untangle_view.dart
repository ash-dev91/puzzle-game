import 'dart:ui' as ui;

import 'package:brain_crown/theme.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Stars joined by lines. Lines that cross another one stand out.
class UntangleView extends StatelessWidget {
  const new({
    required this.lines,
    required this.spots,
    required this.crossed,
    this.held,
    this.isSolved = false,
    super.key,
  });

  final List<(int, int)> lines;

  /// Where each star is, on a board of [UntangleQuestion.side].
  final List<Offset> spots;

  /// The places in [lines] of the lines that cross another one.
  final Set<int> crossed;

  /// The star under the finger.
  final int? held;
  final bool isSolved;

  /// Keeps the stars at the edge whole.
  static const double _margin = 16;

  /// Where a place on the board is drawn on a square of [size].
  static Offset toScreen(Offset spot, double size) =>
      const Offset(_margin, _margin) +
      spot * ((size - 2 * _margin) / UntangleQuestion.side);

  /// The place on the board that is drawn at [position].
  static Offset toBoard(Offset position, double size) =>
      (position - const Offset(_margin, _margin)) *
      (UntangleQuestion.side / (size - 2 * _margin));

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Palette.card,
        borderRadius: BorderRadius.circular(24),
      ),
      child: CustomPaint(painter: _StarsPainter(this)),
    ),
  );
}

class _StarsPainter extends CustomPainter {
  const new(this.view);

  final UntangleView view;

  static const double _radius = 11;

  @override
  void paint(Canvas canvas, Size size) {
    final places = [
      for (final spot in view.spots)
        UntangleView.toScreen(spot, size.shortestSide),
    ];
    void draw(int line, Color colour, double width) {
      final (a, b) = view.lines[line];
      canvas.drawLine(
        places[a],
        places[b],
        Paint()
          ..color = colour
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
    }

    for (var line = 0; line < view.lines.length; line++) {
      if (view.crossed.contains(line)) continue;
      draw(line, Palette.visual, view.isSolved ? 5 : 4);
    }
    for (final line in view.crossed) {
      draw(line, Palette.wrong, 3);
    }
    for (final (star, place) in places.indexed) {
      _star(canvas, place, isHeld: star == view.held);
    }
  }

  void _star(Canvas canvas, Offset place, {required bool isHeld}) {
    final radius = isHeld ? _radius * 1.4 : _radius;
    if (isHeld || view.isSolved) {
      final reach = radius * 2.6;
      canvas.drawCircle(
        place,
        reach,
        Paint()
          ..shader = ui.Gradient.radial(place, reach, [
            Palette.glow.withValues(alpha: 0.6),
            Palette.glow.withValues(alpha: 0),
          ]),
      );
    }
    canvas
      // A dark ring keeps the lines apart from the star.
      ..drawCircle(place, radius + 3, Paint()..color = Palette.card)
      ..drawCircle(place, radius, Paint()..color = Palette.glow);
  }

  @override
  bool shouldRepaint(_StarsPainter old) =>
      old.view.held != view.held ||
      old.view.isSolved != view.isSolved ||
      !listEquals(old.view.spots, view.spots) ||
      !setEquals(old.view.crossed, view.crossed);
}
