import 'dart:math';

import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Pieces of wire in a grid. Those with power shine.
class LampsView extends StatelessWidget {
  const new({
    required this.columns,
    required this.battery,
    required this.pieces,
    required this.turns,
    super.key,
  });

  final int columns;

  /// The place of the battery.
  final int battery;

  /// The pieces before any turn.
  final List<int> pieces;

  /// How many quarters each piece has turned to the right.
  final List<int> turns;

  @override
  Widget build(BuildContext context) {
    final lit = LampsQuestion.lit(
      [
        for (final (place, piece) in pieces.indexed)
          LampsQuestion.turned(piece, turns[place]),
      ],
      columns,
      battery,
    );
    final rows = pieces.length ~/ columns;
    return AspectRatio(
      aspectRatio: columns / rows,
      child: Column(
        children: [
          for (var row = 0; row < rows; row++)
            Expanded(
              child: Row(
                children: [
                  for (var column = 0; column < columns; column++)
                    Expanded(child: _piece(row * columns + column, lit)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _piece(int place, Set<int> lit) => Glide(
    value: turns[place].toDouble(),
    duration: const Duration(milliseconds: 180),
    builder: (context, turn) => Glide(
      value: lit.contains(place) ? 1 : 0,
      duration: const Duration(milliseconds: 160),
      builder: (context, power) => CustomPaint(
        size: Size.infinite,
        painter: _PiecePainter(
          piece: pieces[place],
          turn: turn,
          power: power,
          isBattery: place == battery,
        ),
      ),
    ),
  );
}

class _PiecePainter extends CustomPainter {
  const new({
    required this.piece,
    required this.turn,
    required this.power,
    required this.isBattery,
  });

  final int piece;

  /// In quarters to the right.
  final double turn;

  /// From 0, dark, to 1, lit.
  final double power;
  final bool isBattery;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.shortestSide;
    final middle = size.center(Offset.zero);
    final tile = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: middle,
        width: cell,
        height: cell,
      ).deflate(cell * 0.02),
      Radius.circular(cell * 0.08),
    );
    canvas
      ..drawRRect(tile, Paint()..color = const Color(0xFF1B3150))
      ..save()
      ..translate(middle.dx, middle.dy)
      ..rotate(turn * pi / 2);
    final wire = Paint()
      ..color = Color.lerp(const Color(0xFF9FB3CC), Palette.visual, power)!
      ..strokeWidth = cell * 0.13
      ..strokeCap = StrokeCap.round;
    for (var side = 0; side < 4; side++) {
      if (piece & 1 << side == 0) continue;
      final angle = side * pi / 2;
      final end = Offset(sin(angle), -cos(angle)) * (cell * 0.42);
      canvas.drawLine(Offset.zero, end, wire);
    }
    canvas.restore();
    if (isBattery) {
      _paintBattery(canvas, middle, cell);
    } else if (LampsQuestion.isEnd(piece)) {
      _paintLamp(canvas, middle, cell * 0.21);
    }
  }

  void _paintLamp(Canvas canvas, Offset middle, double radius) {
    if (power > 0) {
      final reach = radius * 2.2;
      canvas.drawCircle(
        middle,
        reach,
        Paint()
          ..shader = Blend.radial(middle, reach, [
            Palette.glow.withValues(alpha: 0.7 * power),
            Palette.glow.withValues(alpha: 0),
          ]),
      );
    }
    canvas
      ..drawCircle(
        middle,
        radius,
        Paint()
          ..color = Color.lerp(const Color(0xFF3F5E85), Palette.glow, power)!,
      )
      ..drawCircle(
        middle,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius * 0.28
          ..color = Color.lerp(const Color(0xFF9FB3CC), Palette.glow, power)!,
      );
  }

  void _paintBattery(Canvas canvas, Offset middle, double cell) {
    const icon = Icons.bolt_rounded;
    final size = cell * 0.46;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: middle, width: size, height: size),
        Radius.circular(size * 0.28),
      ),
      Paint()..color = Palette.visual,
    );
    final bolt = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: size * 0.86,
          height: 1,
          color: Palette.ink,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    bolt
      ..paint(canvas, middle - bolt.size.center(Offset.zero))
      ..dispose();
  }

  @override
  bool shouldRepaint(_PiecePainter old) =>
      old.piece != piece ||
      old.turn != turn ||
      old.power != power ||
      old.isBattery != isBattery;
}
