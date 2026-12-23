import 'dart:math';
import 'dart:ui' as ui;

import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A house at night. Its lamps go on one by one and off together, and someone
/// waves from every window that the player finds.
class WindowsView extends StatelessWidget {
  const new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    this.found = const {},
    this.missed,
    this.isOver = false,
    super.key,
  });

  final WindowsTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;

  /// The windows the player found, and when.
  final Map<int, double> found;

  /// The dark window the player tapped.
  final int? missed;

  /// Whether the answer is on show.
  final bool isOver;

  /// Where the window at [place] is in a picture of this [size].
  static Rect windowOf(int side, int place, Size size) =>
      _House(side, size).window(place);

  @override
  Widget build(BuildContext context) => MetalRim(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _WindowsPainter(
          task: task,
          taskMs: taskMs,
          feedbackMs: feedbackMs,
          found: found,
          missed: missed,
          isOver: isOver,
        ),
      ),
    ),
  );
}

/// Where everything is.
class _House {
  new(this.side, Size size)
    : cell = min(
        (size.width - 2 * _margin - 2 * _wall) / side,
        (size.height - _roof - _door - _ground - _wall) / side,
      ),
      middle = size.width / 2,
      ground = size.height - _ground;

  static const double _margin = 14;
  static const double _wall = 10;
  static const double _roof = 58;
  static const double _door = 46;
  static const double _ground = 22;

  final int side;

  /// The width and height of the place for one window.
  final double cell;
  final double middle;

  /// Where the house stands.
  final double ground;

  Rect get walls => Rect.fromLTRB(
    middle - cell * side / 2 - _wall,
    ground - _door - cell * side - _wall,
    middle + cell * side / 2 + _wall,
    ground,
  );

  Rect get door => Rect.fromLTRB(middle - 15, ground - 36, middle + 15, ground);

  Rect window(int place) => Rect.fromLTWH(
    walls.left + _wall + place % side * cell,
    walls.top + _wall + place ~/ side * cell,
    cell,
    cell,
  ).deflate(cell * 0.1);
}

class _WindowsPainter extends CustomPainter {
  new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    required this.found,
    required this.missed,
    required this.isOver,
  }) : super(repaint: Listenable.merge([taskMs, feedbackMs]));

  final WindowsTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;
  final Map<int, double> found;
  final int? missed;
  final bool isOver;

  static const _dark = Color(0xFF241C38);
  static const _light = Color(0xFFFFD873);
  static const _frame = Color(0xFFF1E4EF);

  /// The time as the people in the windows see it, also in the feedback.
  double get _now => taskMs.value + feedbackMs.value;

  /// How bright the lamp behind the window at [place] is, from 0 to 1.
  double _lampOf(int place) {
    final order = task.lit.indexOf(place);
    if (order < 0) return 0;
    if (found.containsKey(place)) return 1;
    if (isOver) return partOf(feedbackMs.value, 120, 260);
    final start = WindowsTask.lampAt(order).toDouble();
    final on = partOf(taskMs.value, start, start + 70);
    final off = partOf(taskMs.value, task.showMs - 120, task.showMs.toDouble());
    return on * (1 - off);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Offset.zero & size;
    final house = _House(task.side, size);
    canvas
      ..save()
      ..clipRRect(
        RRect.fromRectAndRadius(sky, const Radius.circular(MetalRim.radius)),
      );
    _paintNight(canvas, sky, house);
    _paintHouse(canvas, house);
    for (var place = 0; place < task.side * task.side; place++) {
      _paintWindow(canvas, house.window(place), place);
    }
    canvas.restore();
  }

  void _paintNight(Canvas canvas, Rect sky, _House house) {
    canvas.drawRect(
      sky,
      Paint()
        ..shader = ui.Gradient.linear(sky.topCenter, sky.bottomCenter, const [
          Color(0xFF1B2146),
          Color(0xFF47305E),
        ]),
    );
    final random = Random(3);
    for (var i = 0; i < 34; i++) {
      final spot = Offset(
        random.nextDouble() * sky.width,
        random.nextDouble() * sky.height * 0.75,
      );
      final beat = sin(_now / 700 + i * 2.4);
      canvas.drawCircle(
        spot,
        0.8 + random.nextDouble() * 1.2,
        Paint()..color = Colors.white.withValues(alpha: 0.42 + 0.3 * beat),
      );
    }
    final moon = Offset(sky.width - 34, 34);
    canvas
      ..drawCircle(moon, 17, Paint()..color = const Color(0xFFFFF1C9))
      ..drawCircle(
        moon + const Offset(-7, -4),
        14,
        Paint()..color = const Color(0xFF1E2349),
      )
      ..drawRect(
        Rect.fromLTRB(0, house.ground, sky.width, sky.bottom),
        Paint()..color = const Color(0xFF2C6B4F),
      );
  }

  void _paintHouse(Canvas canvas, _House house) {
    final walls = house.walls;
    final roof = Path()
      ..moveTo(walls.left - 12, walls.top + 2)
      ..lineTo(walls.left + walls.width * 0.2, walls.top - 34)
      ..lineTo(walls.right - walls.width * 0.2, walls.top - 34)
      ..lineTo(walls.right + 12, walls.top + 2)
      ..close();
    final chimney = Rect.fromLTWH(
      walls.right - walls.width * 0.36,
      walls.top - 50,
      20,
      30,
    );
    final brick = Paint()..color = const Color(0xFF8A3F62);
    canvas
      ..drawRect(chimney, brick)
      ..drawPath(
        roof,
        Paint()
          ..color = const Color(0xFF6B2D50)
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawRRect(
        RRect.fromRectAndCorners(
          walls,
          topLeft: const Radius.circular(6),
          topRight: const Radius.circular(6),
        ),
        Paint()
          ..shader = Blend.linear(walls.topLeft, walls.bottomRight, const [
            Color(0xFFC9668D),
            Color(0xFF9A4A76),
          ]),
      )
      ..drawRRect(
        RRect.fromRectAndCorners(
          house.door,
          topLeft: const Radius.circular(15),
          topRight: const Radius.circular(15),
        ),
        Paint()..color = const Color(0xFF4A2140),
      )
      ..drawCircle(
        house.door.centerRight + const Offset(-7, 4),
        2,
        Paint()..color = _light,
      );
    // A bush on each side of the door.
    final green = Paint()..color = const Color(0xFF38805F);
    for (final x in [walls.left + 16, walls.right - 16]) {
      for (final (dx, radius) in const [
        (-13.0, 10.0),
        (0.0, 14.0),
        (13.0, 10.0),
      ]) {
        canvas.drawCircle(Offset(x + dx, house.ground - 5), radius, green);
      }
    }
  }

  void _paintWindow(Canvas canvas, Rect window, int place) {
    final lamp = _lampOf(place);
    final glass = window.deflate(window.width * 0.08);
    final radius = Radius.circular(window.width * 0.14);
    if (lamp > 0) {
      final reach = window.width * 0.95;
      canvas.drawCircle(
        window.center,
        reach,
        Paint()
          ..shader = Blend.radial(window.center, reach, [
            _light.withValues(alpha: 0.5 * lamp),
            _light.withValues(alpha: 0),
          ]),
      );
    }
    final isMissed = place == missed;
    // A lit window that the player didn't find.
    final isShown = isOver && missed != null && !found.containsKey(place);
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(window, radius),
        Paint()
          ..color = isMissed
              ? Palette.wrong
              : isShown && lamp > 0
              ? Color.lerp(_frame, Palette.memory, lamp)!
              : _frame,
      )
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(glass, radius * 0.7))
      ..drawRect(glass, Paint()..color = Color.lerp(_dark, _light, lamp)!);
    if (found[place] case final since?) {
      _paintPerson(canvas, glass, place, _now - since);
    } else {
      final bar = Paint()
        ..color = isMissed ? Palette.wrong : _frame
        ..strokeWidth = window.width * 0.06;
      canvas
        ..drawLine(glass.topCenter, glass.bottomCenter, bar)
        ..drawLine(glass.centerLeft, glass.centerRight, bar);
    }
    canvas.restore();
    if (isMissed) {
      final cross = window.deflate(window.width * 0.3);
      final paint = Paint()
        ..color = Palette.wrong
        ..strokeWidth = window.width * 0.12
        ..strokeCap = StrokeCap.round;
      canvas
        ..drawLine(cross.topLeft, cross.bottomRight, paint)
        ..drawLine(cross.topRight, cross.bottomLeft, paint);
    }
  }

  static const _skins = [
    Color(0xFFF2C6A0),
    Color(0xFF9A6240),
    Color(0xFFD99B6C),
    Color(0xFF6E4530),
  ];
  static const _shirts = [
    Color(0xFF2C9E6E),
    Color(0xFF2F78C4),
    Color(0xFFD1447A),
    Color(0xFF7A55C7),
    Color(0xFFC9571F),
  ];
  static const _hairs = [
    Color(0xFF2B1B17),
    Color(0xFF6B3E1E),
    Color(0xFFB5651D),
    Color(0xFF4A4458),
  ];

  /// Someone comes up behind the glass and waves.
  void _paintPerson(Canvas canvas, Rect glass, int place, double sinceMs) {
    final up = const Springy(9).transform(partOf(sinceMs, 0, 420));
    final unit = glass.width / 40;
    final skin = Paint()..color = _skins[place % _skins.length];
    final shirt = Paint()..color = _shirts[place % _shirts.length];
    // The hand stays inside the glass.
    final arm = 0.36 + 0.28 * sin(sinceMs / 85);
    canvas
      ..save()
      ..translate(glass.center.dx - 5 * unit, glass.bottom)
      ..scale(unit)
      ..translate(0, 36 * (1 - up))
      // The arm, from the shoulder.
      ..save()
      ..translate(9, -11)
      ..rotate(arm)
      ..drawLine(
        Offset.zero,
        const Offset(0, -15),
        Paint()
          ..color = shirt.color
          ..strokeWidth = 5.5
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(const Offset(0, -18.5), 3.8, skin)
      ..restore()
      ..drawRRect(
        RRect.fromRectAndCorners(
          const Rect.fromLTRB(-12, -14, 12, 10),
          topLeft: const Radius.circular(9),
          topRight: const Radius.circular(9),
        ),
        shirt,
      )
      ..drawCircle(
        const Offset(0, -23.5),
        9.6,
        Paint()..color = _hairs[place * 7 % _hairs.length],
      )
      ..drawCircle(const Offset(0, -21.5), 8.2, skin)
      ..drawCircle(const Offset(-3, -22), 1.1, Paint()..color = Palette.ink)
      ..drawCircle(const Offset(3, -22), 1.1, Paint()..color = Palette.ink)
      ..drawArc(
        const Rect.fromLTRB(-3.4, -21.5, 3.4, -16.5),
        0.3,
        pi - 0.6,
        false,
        Paint()
          ..color = Palette.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..strokeCap = StrokeCap.round,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_WindowsPainter old) => true;
}
