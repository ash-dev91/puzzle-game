import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:brain_crown/drawing/brain_view.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/name.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

const double _width = 1080;
const double _height = 1350;

/// Draws the picture a player shares: the brain, the title, the percentages
/// and the [date]. It holds nothing about the player.
Future<Uint8List> drawShareCard({
  required TestResult result,
  required Level level,
  required String date,
}) async {
  final recorder = ui.PictureRecorder();
  _paint(Canvas(recorder), result, level, date);
  final picture = recorder.endRecording();
  final image = await picture.toImage(_width.round(), _height.round());
  picture.dispose();
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}

void _paint(Canvas canvas, TestResult result, Level level, String date) {
  canvas.drawColor(Palette.background, BlendMode.src);
  final crown = result.crown;
  _write(
    canvas,
    crown == null
        ? say('My brain today', 'عقلي اليوم')
        : say('I’m a ${crown.title} brain', 'أنا بطل ${crown.title}'),
    top: 76,
    size: 104,
    weight: FontWeight.w700,
  );
  _write(
    canvas,
    overallAndLevel(result.overall, level),
    top: 210,
    size: 42,
    colour: Palette.quietText,
  );

  canvas
    ..save()
    ..translate(110, 330);
  paintBrain(
    canvas,
    _width - 220,
    light: lightOf(result.scores, crown),
    percents: result.rounded,
    crown: crown,
  );
  canvas.restore();

  const side = 110.0;
  const columnWidth = (_width - 2 * side) / 4;
  for (final (place, area) in Area.values.indexed) {
    final centre = side + (place + 0.5) * columnWidth;
    canvas.drawCircle(Offset(centre, 1046), 15, Paint()..color = area.colour);
    _write(
      canvas,
      area.title,
      top: 1072,
      size: 32,
      centre: centre,
      maxWidth: columnWidth,
    );
  }
  _write(canvas, gameName, top: 1168, size: 56, weight: FontWeight.w700);
  _write(canvas, date, top: 1246, size: 34, colour: Palette.quietText);
}

void _write(
  Canvas canvas,
  String words, {
  required double top,
  required double size,
  FontWeight weight = FontWeight.w400,
  Color colour = Palette.text,
  double centre = _width / 2,
  double maxWidth = _width - 120,
}) {
  final text = TextPainter(
    text: TextSpan(
      text: words,
      style: TextStyle(
        fontFamily: weight == FontWeight.w700 ? 'Patrick Hand' : 'Lexend',
        fontFamilyFallback: weight == FontWeight.w700
            ? handFallback
            : plainFallback,
        fontSize: size,
        color: colour,
      ),
    ),
    textAlign: TextAlign.center,
    textDirection: spokenLanguage.direction,
    maxLines: 1,
  )..layout(maxWidth: maxWidth);
  text
    ..paint(canvas, Offset(centre - text.width / 2, top))
    ..dispose();
}
