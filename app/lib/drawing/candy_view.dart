import 'dart:math';

import 'package:brain_crown/drawing/shaded_ball.dart';
import 'package:brain_crown/drawing/shapes.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Jars with candies. Candies glide to their new place when they move.
class CandyView extends StatelessWidget {
  const new({
    required this.height,
    required this.tints,
    required this.jars,
    this.lifted = const {},
    this.jarBuilder,
    super.key,
  });

  /// How many candies fit into a jar.
  final int height;

  /// The colour of each candy.
  final List<Tint> tints;

  /// The candies in each jar, from bottom to top, as places in [tints].
  final List<List<int>> jars;

  /// The candies that the player has picked up.
  final Set<int> lifted;

  /// Something to lay over each jar, such as a spot to tap.
  final Widget Function(int jar)? jarBuilder;

  /// Sizes, as parts of one candy.
  static const double _jarWidth = 1.5;
  static const double _gap = 0.3;
  static const double _room = 0.75;
  static const double _floor = 0.16;

  static const double _largestCandy = 62;

  /// The size of the jars in a number of [rows], as parts of one candy.
  Size _sizeOf(int rows) {
    final inRow = (jars.length / rows).ceil();
    return Size(
      inRow * _jarWidth + (inRow - 1) * _gap,
      rows * (height + _room + _floor) + (rows - 1) * _gap,
    );
  }

  double _candyIn(int rows, BoxConstraints limits) {
    final Size(width: wide, height: high) = _sizeOf(rows);
    return min(
      _largestCandy,
      min(limits.maxWidth / wide, limits.maxHeight / high),
    );
  }

  bool _isSorted(List<int> jar) =>
      jar.length == height && {for (final one in jar) tints[one]}.length == 1;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, limits) {
      // One row or two, whichever makes the candies larger.
      final rows = _candyIn(2, limits) > _candyIn(1, limits) ? 2 : 1;
      final candy = _candyIn(rows, limits);
      final inRow = (jars.length / rows).ceil();
      final jarSize = Size(
        _jarWidth * candy,
        (height + _room + _floor) * candy,
      );
      Offset corner(int jar) {
        final row = jar ~/ inRow;
        final count = row == rows - 1 ? jars.length - row * inRow : inRow;
        // A shorter last row stands in the middle.
        final left = (inRow - count) * (_jarWidth + _gap) / 2;
        return Offset(
          (left + jar % inRow * (_jarWidth + _gap)) * candy,
          row * (height + _room + _floor + _gap) * candy,
        );
      }

      final places = {
        for (final (jar, candies) in jars.indexed)
          for (final (level, one) in candies.indexed)
            one:
                corner(jar) +
                Offset(
                  0,
                  jarSize.height -
                      (level + 1 + _floor + (lifted.contains(one) ? 0.6 : 0)) *
                          candy,
                ),
      };
      return SizedBox(
        width: _sizeOf(rows).width * candy,
        height: _sizeOf(rows).height * candy,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (var jar = 0; jar < jars.length; jar++)
              Positioned.fromRect(
                rect: corner(jar) & jarSize,
                child: _Jar(candy: candy, isSorted: _isSorted(jars[jar])),
              ),
            for (var one = 0; one < tints.length; one++)
              AnimatedPositioned(
                key: ValueKey(one),
                duration: lessMotionOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                left: places[one]!.dx,
                top: places[one]!.dy,
                width: jarSize.width,
                height: candy,
                child: CustomPaint(painter: _CandyPainter(tints[one])),
              ),
            if (jarBuilder case final jarBuilder?)
              for (var jar = 0; jar < jars.length; jar++)
                Positioned.fromRect(
                  rect: corner(jar) & jarSize,
                  child: jarBuilder(jar),
                ),
          ],
        ),
      );
    },
  );
}

class _Jar extends StatelessWidget {
  const new({required this.candy, required this.isSorted});

  final double candy;
  final bool isSorted;

  @override
  Widget build(BuildContext context) => Pop(
    trigger: isSorted ? isSorted : null,
    size: 0.05,
    child: Glide(
      value: isSorted ? 1 : 0,
      builder: (context, done) => CustomPaint(
        painter: _JarPainter(
          candy: candy,
          colour: Color.lerp(Palette.metal, Palette.logic, done)!,
        ),
      ),
    ),
  );
}

/// A glass with an open top.
class _JarPainter extends CustomPainter {
  const new({required this.candy, required this.colour});

  final double candy;
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    const line = 3.0;
    final top = candy * 0.4;
    final glass = Rect.fromLTRB(
      line / 2,
      top,
      size.width - line / 2,
      size.height - line / 2,
    );
    final round = Radius.circular(candy * 0.42);
    final outline = Path()
      ..moveTo(glass.left, glass.top)
      ..lineTo(glass.left, glass.bottom - round.y)
      ..arcToPoint(
        Offset(glass.left + round.x, glass.bottom),
        radius: round,
        clockwise: false,
      )
      ..lineTo(glass.right - round.x, glass.bottom)
      ..arcToPoint(
        Offset(glass.right, glass.bottom - round.y),
        radius: round,
        clockwise: false,
      )
      ..lineTo(glass.right, glass.top);
    canvas
      ..drawPath(outline, Paint()..color = const Color(0xFF1B3150))
      ..drawPath(
        outline,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = line
          ..strokeCap = StrokeCap.round
          ..color = colour,
      );
  }

  @override
  bool shouldRepaint(_JarPainter old) =>
      old.candy != candy || old.colour != colour;
}

/// A round candy in a twisted wrapper, with the mark of its colour.
class _CandyPainter extends CustomPainter {
  const new(this.tint);

  final Tint tint;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    final radius = size.height * 0.44;
    final wrapper = Paint()
      ..color = Color.lerp(tint.colour, Palette.ink, 0.25)!;
    for (final way in [-1, 1]) {
      canvas.drawPath(
        Path()
          ..moveTo(middle.dx + way * radius * 0.8, middle.dy)
          ..lineTo(middle.dx + way * radius * 1.42, middle.dy - radius * 0.5)
          ..lineTo(middle.dx + way * radius * 1.42, middle.dy + radius * 0.5)
          ..close(),
        wrapper,
      );
    }
    paintBall(canvas, middle, radius, tint.colour);
    final mark = radius * 0.95;
    paintShape(
      canvas,
      tint.mark,
      topLeft: middle - Offset(mark / 2, mark / 2),
      size: mark,
      colour: Palette.ink.withValues(alpha: 0.6),
    );
  }

  @override
  bool shouldRepaint(_CandyPainter old) => old.tint != tint;
}
