import 'dart:math';

import 'package:brain_crown/drawing/outline.dart';
import 'package:brain_crown/drawing/shapes.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// One pair of scales, tilted towards the heavier side.
class ScalesView extends StatelessWidget {
  const new(this.scales, {this.lean, super.key});

  final Scales scales;

  /// How far the scales lean, from -1 for left to 1 for right. Follows the
  /// tilt of [scales] when null.
  final double? lean;

  static const double aspectRatio = 342 / 164;

  static double leanOf(Scales scales) => switch (scales.tilt) {
    Tilt.left => -1,
    Tilt.level => 0,
    Tilt.right => 1,
  };

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: describeScales(scales),
    child: AspectRatio(
      aspectRatio: aspectRatio,
      child: CustomPaint(
        painter: _ScalesPainter(scales, lean ?? leanOf(scales)),
      ),
    ),
  );
}

/// Scales that swing into place when they appear.
class SwingingScales extends StatelessWidget {
  const new(this.scales, {super.key});

  final Scales scales;

  @override
  Widget build(BuildContext context) => Glide(
    from: 0,
    value: ScalesView.leanOf(scales),
    duration: const Duration(milliseconds: 1400),
    // The question comes in first.
    curve: const Interval(0.12, 1, curve: Springy(13)),
    builder: (context, lean) => ScalesView(scales, lean: lean),
  );
}

String describeScales(Scales scales) {
  final left = _describePan(scales.left);
  final right = _describePan(scales.right);
  return switch (scales.tilt) {
    Tilt.left => say('$left is heavier than $right', '$left أثقل من $right'),
    Tilt.level => say('$left balances $right', '$left يعادل $right'),
    Tilt.right => say('$left is lighter than $right', '$left أخف من $right'),
  };
}

String _describePan(Pan pan) => [
  for (final shape in pan.shapes) shape.title,
  if (pan.squares == 1) say('1 square', 'مربع واحد'),
  if (pan.squares > 1)
    say('${pan.squares} squares', 'مربعات عددها ${pan.squares}'),
].join(say(' and ', ' و'));

class _ScalesPainter extends CustomPainter {
  const new(this.scales, this.lean);

  final Scales scales;
  final double lean;

  /// The drawing's own size. Everything below is in these units.
  static const _size = Size(342, 164);
  static const _pivot = Offset(171, 104);
  static const _arm = 89.0;
  static const _drop = 15.0;
  static const double _panWidth = 150;
  static const double _shapeSize = 50;
  static const double _squareSize = 24;
  static const double _gap = 4;

  static const _wood = Color(0xFF8A5A34);
  static final Paint _edge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.4
    ..strokeJoin = StrokeJoin.round
    ..color = Palette.ink;

  /// Squares up to this number are drawn one by one.
  static const _countable = 6;

  static final Path _pan = outline('M-64 -26h128q-8 26-64 26t-64-26z');

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _size.width);
    final wood = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    final left = _pivot + Offset(-_arm, -lean * _drop);
    final right = _pivot + Offset(_arm, lean * _drop);
    canvas
      ..drawLine(_pivot, const Offset(171, 150), wood..color = _wood)
      ..drawLine(const Offset(131, 154), const Offset(211, 154), wood)
      ..drawLine(left, right, wood..color = _wood)
      ..drawCircle(_pivot, 8, Paint()..color = const Color(0xFFF0BE4A))
      ..drawCircle(_pivot, 8, _edge);
    _paintPan(canvas, left, scales.left);
    _paintPan(canvas, right, scales.right);
  }

  void _paintPan(Canvas canvas, Offset at, Pan pan) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..drawPath(_pan, Paint()..color = const Color(0xFFF0BE4A))
      ..drawPath(_pan, _edge);
    final many = pan.squares > _countable;
    final number = many ? _numberText(pan.squares) : null;
    final columns = min(pan.squares, 3);
    final squaresWidth = switch (number) {
      null => columns * (_squareSize + _gap) - _gap,
      final text => text.width + 6 + 30,
    };
    final shapesWidth = pan.shapes.length * _shapeSize;
    final both = pan.shapes.isNotEmpty && pan.squares > 0;
    final width =
        shapesWidth + (pan.squares > 0 ? squaresWidth : 0) + (both ? 6 : 0);
    // The load stands on the rim, a little smaller when it is wide.
    canvas
      ..translate(0, -28)
      ..scale(min(1, _panWidth / width));
    var x = -width / 2;
    for (final shape in pan.shapes) {
      paintShape(
        canvas,
        shape,
        topLeft: Offset(x, -_shapeSize + 6),
        size: _shapeSize,
        colour: shape.colour,
        hasEdge: true,
      );
      x += _shapeSize;
    }
    if (both) x += 6;
    if (number != null) {
      number.paint(canvas, Offset(x, -15 - number.height / 2));
      _paintSquare(canvas, Offset(x + number.width + 6, -30), 30);
    } else {
      for (var i = 0; i < pan.squares; i++) {
        final inRow = min(columns, pan.squares - (i ~/ 3) * 3);
        final indent = (columns - inRow) * (_squareSize + _gap) / 2;
        _paintSquare(
          canvas,
          Offset(
            x + indent + (i % 3) * (_squareSize + _gap),
            -(i ~/ 3 + 1) * (_squareSize + _gap) + _gap,
          ),
          _squareSize,
        );
      }
    }
    number?.dispose();
    canvas.restore();
  }

  static void _paintSquare(Canvas canvas, Offset topLeft, double size) {
    final square = RRect.fromRectAndRadius(
      topLeft & Size.square(size),
      Radius.circular(size / 7),
    );
    canvas
      ..drawRRect(square, Paint()..color = Shape.square.colour)
      ..drawRRect(square, _edge);
  }

  static TextPainter _numberText(int squares) => TextPainter(
    text: TextSpan(
      text: '$squares ×',
      style: const TextStyle(
        fontFamily: 'Lexend',
        fontWeight: FontWeight.w700,
        fontSize: 30,
        color: Palette.ink,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  bool shouldRepaint(_ScalesPainter old) =>
      old.scales != scales || old.lean != lean;
}
