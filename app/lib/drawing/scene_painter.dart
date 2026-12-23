import 'dart:math';
import 'dart:ui' as ui;

import 'package:brain_crown/drawing/outline.dart' as parse;
import 'package:brain_crown/theme.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Draws one of the pictures that get scrambled.
///
/// Every scene is drawn on a square of 100 by 100. A narrower picture cuts off
/// the same amount left and right, so the main thing stays in the middle.
///
/// Each part of a picture has something of its own, so that no two pieces look
/// the same.
class ScenePainter extends CustomPainter {
  const new(this.scene);

  final Scene scene;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = max(size.width, size.height) / 100;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(
        (size.width - 100 * scale) / 2,
        (size.height - 100 * scale) / 2,
      )
      ..scale(scale)
      ..drawPicture(_drawings[scene] ??= _draw())
      ..restore();
  }

  /// Every scene is drawn once, because each of its pieces shows it again.
  static final Map<Scene, ui.Picture> _drawings = {};

  ui.Picture _draw() {
    final recorder = ui.PictureRecorder();
    final pen = _Pen(Canvas(recorder));
    switch (scene) {
      case Scene.balloon:
        _balloon(pen);
      case Scene.boat:
        _boat(pen);
      case Scene.rocket:
        _rocket(pen);
      case Scene.fish:
        _fish(pen);
      case Scene.house:
        _house(pen);
      case Scene.desert:
        _desert(pen);
    }
    return recorder.endRecording();
  }

  @override
  bool shouldRepaint(ScenePainter old) => old.scene != scene;

  void _balloon(_Pen pen) {
    const stripe = Color(0xFFFFF3D6);
    pen
      ..sky(const Color(0xFF3F7FC4), const Color(0xFFBFE6F7))
      ..dot(24, 16, 8, Palette.calculation)
      ..cloud(79, 17, 8)
      ..cloud(22, 48, 7)
      ..dot(52, 34, 23, Palette.memory)
      ..oval(52, 34, 13, 23, stripe)
      ..oval(52, 34, 5, 23, Palette.memory)
      ..shape('M33 47L46 64H58L71 47Q52 62 33 47Z', const Color(0xFFD94C7F))
      ..line(47, 63, 48, 71, const Color(0xFF6B4B2E))
      ..line(57, 63, 56, 71, const Color(0xFF6B4B2E))
      ..box(46.5, 70, 11, 8, 2, const Color(0xFF8A5A33))
      ..shape('M0 78Q25 62 55 84L55 100H0Z', const Color(0xFF4FB06D))
      ..shape('M35 100Q65 70 100 74V100Z', const Color(0xFF2F8A57))
      ..tree(80, 84, 8)
      ..house(27, 88, 9, Palette.calculation);
  }

  void _boat(_Pen pen) {
    pen
      ..sky(const Color(0xFF1C2158), const Color(0xFF8A5AA8))
      ..dot(74, 20, 10, const Color(0xFFFFF0C2))
      ..dot(78.5, 17, 8.5, const Color(0xFF302C6B))
      ..star(24, 14, 3.4)
      ..star(42, 9, 2.2)
      ..star(21, 36, 2)
      ..star(82, 44, 2.6)
      ..shape('M50 14L50 60H24Q42 42 50 14Z', const Color(0xFFFFF7EA))
      ..shape('M54 22L54 60H76Q68 38 54 22Z', Palette.memory)
      ..line(52, 12, 52, 66, const Color(0xFF6B4B2E), 2.4)
      ..shape('M0 70Q12 66 25 70T50 70T75 70T100 70V100H0Z', _seaBlue)
      ..shape('M20 64H82L72 80H32Z', Palette.calculation)
      ..shape('M23 68H79.5L78 71H25Z', const Color(0xFFC9791B))
      ..shape(
        'M0 82Q12 77 25 82T50 82T75 82T100 82V100H0Z',
        const Color(0xFF1C5C96),
      )
      ..shape(
        'M0 92Q15 88 30 92T60 92T90 92T120 92V100H0Z',
        const Color(0xFF123F73),
      )
      ..oval(76, 88, 9, 1.4, const Color(0xFFFFF0C2))
      ..shape('M27 88l5 -3 6 3 -6 3zM38 88l4 -3v6z', Palette.logic);
  }

  static const _seaBlue = Color(0xFF2E7DBB);

  void _rocket(_Pen pen) {
    pen
      ..sky(const Color(0xFF1A1440), const Color(0xFF4B2A73))
      ..star(22, 13, 3)
      ..shape('M8 30L25 21A4 4 0 0 1 29 28Z', const Color(0x99FFF0C2))
      ..dot(26.5, 25, 4, const Color(0xFFFFF0C2))
      ..dot(80, 53, 5.5, Palette.visual)
      ..turned(80, 53, -20, (pen) {
        pen.oval(80, 53, 9.5, 1.3, const Color(0xFFD5E9FF));
      })
      ..star(46, 7, 2)
      ..star(20, 45, 2.2)
      ..star(63, 92, 2.4)
      ..dot(80, 18, 9, Palette.logic)
      ..dot(77, 15, 2.6, const Color(0xFF1F9A67))
      ..dot(83, 21, 1.8, const Color(0xFF1F9A67))
      ..dot(26, 78, 13, Palette.calculation)
      ..shape('M8 84Q26 92 46 70L44 67Q28 82 9 80Z', const Color(0xFFFFE2A8))
      ..turned(50, 48, 28, (pen) {
        pen
          ..shape('M42 72L50 96L58 72Z', Palette.calculation)
          ..shape('M46 72L50 86L54 72Z', const Color(0xFFFFF3D6))
          ..shape('M36 50L24 72L38 70Z', Palette.memory)
          ..shape('M64 50L76 72L62 70Z', Palette.memory)
          ..shape(
            'M50 8C64 22 67 46 62 73H38C33 46 36 22 50 8Z',
            const Color(0xFFF3EEFA),
          )
          ..shape('M50 8C56 14 60 21 62 29H38C40 21 44 14 50 8Z', Palette.wrong)
          ..dot(50, 42, 7.5, const Color(0xFF3A3249))
          ..dot(50, 42, 5.2, Palette.visual);
      })
      ..shape('M68 100Q76 82 100 80V100Z', const Color(0xFF8D83A8))
      ..dot(84, 90, 3.4, const Color(0xFF6D648A));
  }

  void _fish(_Pen pen) {
    const orange = Color(0xFFFF9A3D);
    pen
      ..sky(const Color(0xFF3FB8C9), const Color(0xFF155A86))
      ..shape('M18 0H36L14 60H0Z', const Color(0x33FFFFFF))
      ..shape('M52 0H62L50 30H42Z', const Color(0x33FFFFFF))
      ..ring(79, 12, 5)
      ..ring(70, 22, 3)
      ..ring(85, 30, 3.4)
      ..shape('M70 48L92 30Q86 48 92 68Z', const Color(0xFFE2742A))
      ..shape('M36 30Q52 12 64 36Z', const Color(0xFFE2742A))
      ..oval(48, 48, 27, 18, orange)
      ..shape('M52 31Q60 48 52 65L59 63Q67 48 59 33Z', const Color(0xFFFFF7EA))
      ..shape('M36 32Q43 48 36 64L30.5 61Q36 48 31 35Z', _white)
      ..dot(28.5, 44, 3.6, _white)
      ..dot(28, 44, 1.9, Palette.ink)
      ..shape('M46 50Q58 52 54 62Q46 60 46 50Z', const Color(0xFFE2742A))
      ..shape('M0 86Q30 76 56 86T100 82V100H0Z', const Color(0xFFF2D59B))
      ..shape('M20 92Q12 78 21 68Q28 60 23 52Q35 62 28 74Q23 84 28 92Z', _weed)
      ..shape('M31 94Q27 84 33 77Q39 86 35 94Z', const Color(0xFF1F8A5C))
      ..shape(
        'M74 92V76Q74 72 77 72T80 76V82H83V74Q83 70 86 70T89 74V92Z',
        Palette.memory,
      )
      ..star(55, 92, 4.4, Palette.wrong);
  }

  static const _white = Color(0xFFFFF7EA);
  static const _weed = Color(0xFF35B37B);

  void _house(_Pen pen) {
    pen
      ..sky(const Color(0xFF7FB8F0), const Color(0xFFFFE3C2))
      ..dot(76, 18, 8, Palette.calculation)
      ..cloud(26, 15, 7.5)
      ..cloud(54, 9, 4)
      ..shape('M0 66Q30 56 60 66T100 62V100H0Z', const Color(0xFF7CC576))
      ..box(60, 22, 7, 16, 1, const Color(0xFFB5523F))
      ..box(26, 42, 46, 38, 1, const Color(0xFFFFF3D6))
      ..shape('M18 45L49 19L80 45Z', const Color(0xFFD9604C))
      ..box(43, 57, 13, 23, 2, const Color(0xFF7B4A9E))
      ..dot(53, 69, 1.2, Palette.calculation)
      ..box(30, 50, 9, 10, 1, Palette.visual)
      ..line(34.5, 50, 34.5, 60, _white)
      ..dot(65, 55, 5, Palette.visual)
      ..line(65, 50, 65, 60, _white)
      ..line(60, 55, 70, 55, _white)
      ..tree(84, 72, 13)
      ..shape('M44 80H56Q58 92 72 100H36Q44 92 44 80Z', const Color(0xFFE8CFA3))
      ..flower(22, 88, Palette.memory)
      ..flower(31, 94, Palette.wrong)
      ..flower(18, 76, Palette.calculation);
  }

  void _desert(_Pen pen) {
    const cactus = Color(0xFF2E8F62);
    pen
      ..sky(const Color(0xFFE2557A), const Color(0xFFFFD27A))
      ..dot(63, 44, 15, const Color(0xFFFFF0C2))
      ..cloud(26, 14, 6)
      ..shape('M70 14q4 -5 7 0q3 -5 7 0q-4 -1 -7 3q-3 -4 -7 -3z', Palette.ink)
      ..shape('M48 11q3 -4 5 0q2 -4 5 0q-3 -1 -5 2q-2 -3 -5 -2z', Palette.ink)
      ..shape('M66 66V48L71 44H86L90 50V66Z', const Color(0xFFB04A5A))
      ..shape('M66 54H90V58H66Z', const Color(0xFFD06B62))
      ..shape('M0 66Q30 54 64 64T100 60V100H0Z', const Color(0xFFF0A04B))
      ..box(34, 32, 11, 52, 5.5, cactus)
      ..shape('M20 44q0 -3.6 3.6 -3.6t3.6 3.6v9h8v8H25Q20 61 20 56Z', cactus)
      ..shape(
        'M59 38q0 -3.6 -3.6 -3.6t-3.6 3.6v14h-8v8H54Q59 60 59 55Z',
        cactus,
      )
      ..line(39.5, 38, 39.5, 80, const Color(0xFF56BE8A), 1.6)
      ..flower(39.5, 31, Palette.memory)
      ..shape('M0 88Q34 74 62 86T100 80V100H0Z', const Color(0xFFD97F33))
      ..oval(78, 91, 7, 4, const Color(0xFF8C4A3C))
      ..oval(22, 94, 4, 2.4, const Color(0xFF8C4A3C));
  }
}

/// Simple strokes for a scene.
class _Pen {
  const new(this._canvas);

  final Canvas _canvas;

  void _fill(Path path, Color colour) =>
      _canvas.drawPath(path, Paint()..color = colour);

  void sky(Color top, Color bottom) => _canvas.drawRect(
    const Rect.fromLTWH(0, 0, 100, 100),
    Paint()
      ..shader = LinearGradient(
        begin: const Alignment(-0.3, -1),
        end: const Alignment(0.3, 1),
        colors: [top, bottom],
      ).createShader(const Rect.fromLTWH(0, 0, 100, 100)),
  );

  void dot(double x, double y, double radius, Color colour) =>
      _canvas.drawCircle(Offset(x, y), radius, Paint()..color = colour);

  void ring(double x, double y, double radius) => _canvas.drawCircle(
    Offset(x, y),
    radius,
    Paint()
      ..color = const Color(0xCCFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4,
  );

  void oval(double x, double y, double rx, double ry, Color colour) =>
      _canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
        Paint()..color = colour,
      );

  void box(double x, double y, double w, double h, double r, Color colour) =>
      _canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        Paint()..color = colour,
      );

  void line(
    double x1,
    double y1,
    double x2,
    double y2,
    Color colour, [
    double width = 1.2,
  ]) => _canvas.drawLine(
    Offset(x1, y1),
    Offset(x2, y2),
    Paint()
      ..color = colour
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round,
  );

  void shape(String outline, Color colour) =>
      _fill(parse.outline(outline), colour);

  void star(
    double x,
    double y,
    double radius, [
    Color colour = const Color(0xFFFFF0C2),
  ]) {
    final points = [
      for (var i = 0; i < 10; i++)
        Offset(x, y) +
            Offset.fromDirection(
              -pi / 2 + i * pi / 5,
              i.isEven ? radius : radius * 0.48,
            ),
    ];
    _fill(Path()..addPolygon(points, true), colour);
  }

  void cloud(double x, double y, double size) {
    const colour = Color(0xF2FFFFFF);
    final path = Path()
      ..addOval(Rect.fromCircle(center: Offset(x, y), radius: size * 0.62))
      ..addOval(
        Rect.fromCircle(center: Offset(x - size, y + 1), radius: size * 0.42),
      )
      ..addOval(
        Rect.fromCircle(center: Offset(x + size, y + 1), radius: size * 0.48),
      )
      ..addRRect(
        RRect.fromLTRBR(
          x - size * 1.42,
          y,
          x + size * 1.48,
          y + size * 0.62,
          Radius.circular(size * 0.31),
        ),
      );
    _fill(path, colour);
  }

  void tree(double x, double y, double size) {
    box(
      x - size * 0.12,
      y,
      size * 0.24,
      size * 0.9,
      1,
      const Color(0xFF7A4E2B),
    );
    dot(x, y - size * 0.35, size * 0.62, const Color(0xFF1F7A4C));
    dot(x - size * 0.2, y - size * 0.5, size * 0.3, const Color(0xFF3AA86C));
  }

  void house(double x, double y, double size, Color colour) {
    box(x - size / 2, y - size * 0.45, size, size * 0.7, 0.6, _wall);
    _fill(
      Path()..addPolygon([
        Offset(x - size * 0.65, y - size * 0.4),
        Offset(x, y - size),
        Offset(x + size * 0.65, y - size * 0.4),
      ], true),
      colour,
    );
  }

  static const _wall = Color(0xFFFFF7EA);

  void flower(double x, double y, Color colour) {
    for (var i = 0; i < 5; i++) {
      final petal = Offset(x, y) + Offset.fromDirection(i * 2 * pi / 5, 2);
      dot(petal.dx, petal.dy, 1.5, colour);
    }
    dot(x, y, 1.2, const Color(0xFFFFF3D6));
  }

  /// Draws something turned by [degrees] around a point.
  void turned(
    double x,
    double y,
    double degrees,
    void Function(_Pen pen) draw,
  ) {
    _canvas
      ..save()
      ..translate(x, y)
      ..rotate(degrees * pi / 180)
      ..translate(-x, -y);
    draw(this);
    _canvas.restore();
  }
}
