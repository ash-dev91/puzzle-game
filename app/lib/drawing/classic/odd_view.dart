import 'dart:math';

import 'package:brain_crown/drawing/outline.dart';
import 'package:brain_crown/drawing/shapes.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// A shape with equal corners in the box of the other shapes.
Path _corners(int count) => Path()
  ..addPolygon([
    for (var i = 0; i < count; i++)
      const Offset(20, 21) +
          Offset.fromDirection(-pi / 2 + 2 * pi * i / count, 16.5),
  ], true);

/// The pictures that are more than a [Shape], in the same box of 40 by 40.
final Map<OddForm, Path> _paths = {
  OddForm.pentagon: _corners(5),
  OddForm.hexagon: _corners(6),
  OddForm.flag: outline('M11 3h5v4h18l-6 7 6 7H16v16h-5z'),
  OddForm.hook: outline('M10 4h9v23h13v9H10z'),
  OddForm.stairs: outline('M6 35V25h10V15h10V5h9v30z'),
  OddForm.boot: outline('M8 4h12v15c2 4 6 5 10 6 4 1 6 4 6 10H8z'),
};

extension OddFormLook on OddForm {
  /// The same as a shape of the other puzzles, or null.
  Shape? get shape => switch (this) {
    OddForm.circle => Shape.circle,
    OddForm.triangle => Shape.triangle,
    OddForm.square => Shape.square,
    OddForm.star => Shape.star,
    OddForm.heart => Shape.heart,
    OddForm.moon => Shape.moon,
    _ => null,
  };
}

extension OddFormName on OddForm {
  String get title => say(name, switch (this) {
    OddForm.circle => 'دائرة',
    OddForm.triangle => 'مثلث',
    OddForm.square => 'مربع',
    OddForm.pentagon => 'خماسي',
    OddForm.hexagon => 'سداسي',
    OddForm.star => 'نجمة',
    OddForm.heart => 'قلب',
    OddForm.moon => 'هلال',
    OddForm.flag => 'علم',
    OddForm.hook => 'خطاف',
    OddForm.stairs => 'درج',
    OddForm.boot => 'حذاء',
  });

  /// Several of them in Arabic.
  String get plural => switch (this) {
    OddForm.circle => 'الدوائر',
    OddForm.triangle => 'المثلثات',
    OddForm.square => 'المربعات',
    OddForm.pentagon => 'الأشكال الخماسية',
    OddForm.hexagon => 'الأشكال السداسية',
    OddForm.star => 'النجوم',
    OddForm.heart => 'القلوب',
    OddForm.moon => 'الأهلّة',
    OddForm.flag => 'الأعلام',
    OddForm.hook => 'الخطاطيف',
    OddForm.stairs => 'الأدراج',
    OddForm.boot => 'الأحذية',
  };
}

/// One picture of an odd one out, as large as its room.
class OddPictureView extends StatelessWidget {
  const new(this.picture, {super.key});

  final OddPicture picture;

  /// What a screen reader says.
  static String describe(OddPicture picture) => [
    picture.tint.title,
    picture.form.title,
    if (picture.dots > 0)
      say('with ${picture.dots} dots', 'عدد نقاطه ${picture.dots}'),
    if (picture.form.hasSides) ...[
      say('turned ${picture.turn} degrees', 'مدار ${picture.turn} درجة'),
      if (picture.isMirrored) say('in a mirror', 'في مرآة'),
    ],
  ].join(' ');

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.infinite, painter: _OddPainter(picture));
}

class _OddPainter extends CustomPainter {
  const new(this.picture);

  final OddPicture picture;

  /// Where the dots are on a shape, around its middle.
  static const List<List<Offset>> _dots = [
    [Offset.zero],
    [Offset(-4, 0), Offset(4, 0)],
    [Offset(0, -4), Offset(-4.5, 4), Offset(4.5, 4)],
    [Offset(-4, -4), Offset(4, -4), Offset(-4, 4), Offset(4, 4)],
    [Offset(-5, -5), Offset(5, -5), Offset.zero, Offset(-5, 5), Offset(5, 5)],
    [
      Offset(-4, -7),
      Offset(4, -7),
      Offset(-4, 0),
      Offset(4, 0),
      Offset(-4, 7),
      Offset(4, 7),
    ],
    [
      Offset(-4, -7),
      Offset(4, -7),
      Offset(-7.5, 0),
      Offset.zero,
      Offset(7.5, 0),
      Offset(-4, 7),
      Offset(4, 7),
    ],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final OddPicture(:form, :tint, :dots) = picture;
    // A turned picture must fit in any direction.
    final room = size.shortestSide * (form.hasSides ? 0.86 : 0.94);
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..rotate(picture.turn * pi / 180)
      ..scale(picture.isMirrored ? -1 : 1, 1);
    if (form.shape case final shape?) {
      paintShape(
        canvas,
        shape,
        topLeft: Offset(-room / 2, -room / 2),
        size: room,
        colour: tint.colour,
        hasEdge: true,
      );
    } else {
      canvas
        ..save()
        ..scale(room / shapeBox)
        ..translate(-shapeBox / 2, -shapeBox / 2)
        ..drawPath(_paths[form]!, Paint()..color = tint.colour)
        ..drawPath(
          _paths[form]!,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeJoin = StrokeJoin.round
            ..color = Palette.ink,
        )
        ..restore();
    }
    if (dots > 0) {
      canvas.scale(room / shapeBox);
      // The middle of a triangle is lower than that of its box.
      final (lower, spread) = form == OddForm.triangle
          ? (5.0, 0.82)
          : (0.8, 1.0);
      for (final dot in _dots[dots - 1]) {
        canvas.drawCircle(
          dot * spread + Offset(0, lower),
          2.3,
          Paint()..color = Palette.ink,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OddPainter old) => old.picture != picture;
}
