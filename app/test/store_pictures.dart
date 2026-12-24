@Tags(['store'])
library;

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:brain_crown/app.dart';
import 'package:brain_crown/drawing/brain_lines.dart';
import 'package:brain_crown/drawing/brain_view.dart';
import 'package:brain_crown/drawing/outline.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/screens/puzzle/question_view.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/game_tester.dart';
import 'support/sample_player.dart';
import 'support/solid_png.dart';

/// Draws the pictures for the stores from the real screens:
///
///     flutter test test/store_pictures.dart
///
/// Google Play wants phone pictures of 9 by 16 without see-through parts, and
/// at most a fifth of a picture as words.
void main() {
  setUpAll(loadFonts);

  final folder = Directory('../store/pictures');

  void picture(
    String name,
    String words, {
    String? path,
    Question? question,
    int waitMs = 1000,
    DateTime? time,
    bool startsRound = false,
    double roomier = 1,
  }) => testWidgets(name, (tester) async {
    final size = _screen * roomier;
    final shader = await tester.runAsync(
      () => ui.FragmentProgram.fromAsset('shaders/living_brain.frag'),
    );
    final database = memoryDatabase();
    addTearDown(database.close);
    await saveProgress(database, weekOfProgress());
    final app = await openApp(
      tester,
      database,
      clock: () => time ?? DateTime(2027, 1, 5, 20),
      size: size,
      brainShader: shader,
    );
    if (path != null) app.read(routerProvider).go(path);
    if (question != null) {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: app,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: Theme.of(tester.element(find.byType(Scaffold))),
            home: QuestionView(
              state: GameState(
                stage: GameStage.playing,
                question: question,
                number: 3,
                count: 5,
              ),
              onAnswer: (_) {},
              onDone: () {},
              onInterrupted: () {},
              onQuit: () {},
            ),
          ),
        ),
      );
    }
    if (startsRound) await press(tester, 'Go');
    await play(tester, Duration(milliseconds: waitMs));

    final page = tester.firstRenderObject(find.byType(MaterialApp));
    // The whole screen is one layer at the root of the view.
    final layer =
        page.debugLayer ?? tester.binding.renderViews.first.debugLayer;
    await tester.runAsync(() async {
      final screen = await (layer! as OffsetLayer).toImage(
        Offset.zero & size,
        pixelRatio: _shownWidth / size.width,
      );
      await _draw(
        const Size(1080, 1920),
        File('${folder.path}/$name.png'),
        (canvas) => _paintPhonePicture(canvas, screen, words),
      );
      screen.dispose();
    });
  });

  picture(
    '1_result',
    'Which part of your\nbrain is strongest?',
    path: '/result/2027-01-05',
    waitMs: 6000,
    // The whole page, down to its buttons.
    roomier: 1.36,
  );
  picture(
    '2_home',
    'A 3-minute test\nevery day',
    path: '/',
    time: DateTime(2027, 1, 6, 9),
  );
  picture(
    '3_scales',
    'Balance\nthe scales',
    question: makeQuestion(Puzzle.scales, 7, 'store'),
  );
  picture(
    '4_sky',
    'Count what\nflies past',
    question: makeQuestion(Puzzle.sky, 7, 'store'),
    waitMs: 2700,
  );
  picture(
    '5_picture',
    'Rebuild the\nscrambled picture',
    question: makeQuestion(Puzzle.picture, 4, 'store'),
  );
  picture(
    '6_spotlight',
    'Find what hides\nin the dark',
    question: makeQuestion(Puzzle.spotlight, 2, 'store'),
    waitMs: 3600,
  );
  picture(
    '7_duel',
    'Challenge a friend\nwith a short code',
    path:
        '/duel/${ChallengeCode(seed: TestSeed.day(Day(2027, 1, 5)), scores: const {Area.logic: 71, Area.calculation: 83, Area.memory: 90, Area.visual: 44})}',
    waitMs: 6000,
  );
  picture(
    '8_classic',
    'Sixteen quick\nClassic rounds',
    path: '/classic/exercises/web',
    startsRound: true,
  );

  test('banner', () async {
    await _draw(
      const Size(1024, 500),
      File('${folder.path}/banner.png'),
      _paintBanner,
    );
  });

  for (final (size, path, isSolid) in [
    // Google Play asks for see-through dots here, even if there are none.
    (512.0, '${folder.path}/icon.png', false),
    (1024.0, 'ios/Runner/Assets.xcassets/AppIcon.appiconset/icon.png', true),
  ]) {
    test('icon of ${size.round()}', () async {
      await _draw(
        Size.square(size),
        File(path),
        (canvas) => _paintIcon(canvas, size),
        isSolid: isSolid,
      );
    });
  }
}

/// The same picture as `ic_launcher_foreground.xml`, without its spare edge.
void _paintIcon(Canvas canvas, double size) {
  canvas
    ..drawColor(Palette.background, BlendMode.src)
    ..scale(size / 72)
    ..translate(-18, -18)
    ..save()
    ..translate(20.911, 36.55)
    ..scale(0.163)
    ..drawPath(brainStem, Paint()..color = Palette.unlit)
    ..clipPath(brainOutline);
  const middle = Offset(203, 140);
  for (final (area, a, b) in const [
    (Area.logic, Offset(623, -150), Offset(623, 430)),
    (Area.calculation, Offset(-217, -150), Offset(-217, 430)),
    (Area.memory, Offset(-217, -150), Offset(623, -150)),
    (Area.visual, Offset(-217, 430), Offset(623, 430)),
  ]) {
    canvas.drawPath(
      Path()..addPolygon([middle, a, b], true),
      Paint()..color = area.colour,
    );
  }
  Paint line(double width, Color colour) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = colour;
  final crown = outline('M6 50L0 10l19 16L36 0l17 26 19-16-6 40z');
  canvas
    ..drawLine(
      const Offset(-217, -150),
      const Offset(623, 430),
      line(10, Palette.background),
    )
    ..drawLine(
      const Offset(623, -150),
      const Offset(-217, 430),
      line(10, Palette.background),
    )
    ..drawPath(brainFolds, line(7, Palette.ink.withValues(alpha: 0.26)))
    ..restore()
    ..translate(41.04, 22.5)
    ..scale(0.36)
    ..drawPath(crown, Paint()..color = const Color(0xFFFFD75E))
    ..drawPath(crown, line(5, Palette.ink));
}

/// A phone screen that fills the picture under the words.
const Size _screen = Size(390, 690);
const double _shownWidth = 860;

Future<void> _draw(
  Size size,
  File file,
  void Function(Canvas canvas) paint, {
  bool isSolid = true,
}) async {
  final recorder = ui.PictureRecorder();
  paint(Canvas(recorder));
  final drawing = recorder.endRecording();
  final image = await drawing.toImage(size.width.round(), size.height.round());
  final data = await image.toByteData(
    format: isSolid ? ui.ImageByteFormat.rawRgba : ui.ImageByteFormat.png,
  );
  final bytes = Uint8List.sublistView(data!);
  file
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(
      isSolid ? solidPng(image.width, image.height, bytes) : bytes,
    );
  drawing.dispose();
  image.dispose();
}

void _paintPhonePicture(Canvas canvas, ui.Image screen, String words) {
  const size = Size(1080, 1920);
  _paintBackground(canvas, size);
  final title = _write(words, 118)..layout(maxWidth: size.width - 80);
  title.paint(
    canvas,
    Offset((size.width - title.width) / 2, 200 - title.height / 2),
  );
  const top = 390.0;
  final place = Rect.fromLTWH(
    (size.width - _shownWidth) / 2,
    top,
    screen.width.toDouble(),
    screen.height.toDouble(),
  );
  final frame = RRect.fromRectAndCorners(
    place.inflate(14),
    topLeft: const Radius.circular(64),
    topRight: const Radius.circular(64),
  );
  canvas
    ..drawRRect(frame, Paint()..color = Palette.metal)
    ..clipRRect(frame.deflate(14))
    ..drawImage(screen, place.topLeft, Paint());
}

void _paintBanner(Canvas canvas) {
  _paintBackground(canvas, const Size(1024, 500));
  canvas
    ..save()
    ..translate(500, 60);
  paintBrain(
    canvas,
    480,
    light: {for (final area in Area.values) area: 1},
    percents: const {},
    crown: Area.memory,
  );
  canvas.restore();
  final title = _write(
    'Brain puzzles\nfor every day',
    84,
    align: TextAlign.left,
  )..layout(maxWidth: 440);
  title.paint(canvas, Offset(56, 250 - title.height / 2));
}

void _paintBackground(Canvas canvas, Size size) => canvas.drawRect(
  Offset.zero & size,
  Paint()
    ..shader = ui.Gradient.linear(
      Offset.zero,
      Offset(size.width * 0.3, size.height),
      const [Color(0xFF3A7263), Palette.deepBoard],
    ),
);

TextPainter _write(
  String words,
  double size, {
  TextAlign align = TextAlign.center,
}) => TextPainter(
  text: TextSpan(
    text: words,
    style: TextStyle(
      fontFamily: 'Patrick Hand',
      fontSize: size,
      height: 1.05,
      color: Palette.text,
    ),
  ),
  textAlign: align,
  textDirection: TextDirection.ltr,
);
