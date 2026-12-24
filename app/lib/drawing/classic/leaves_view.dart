import 'dart:math';

import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/drawing/label.dart';
import 'package:brain_crown/drawing/outline.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Leaves are drawn in a box of 40 by 40, with their stem at the bottom.
final Map<LeafKind, (Path, Path)> _shapes = {
  LeafKind.maple: (
    outline(
      'M20 2.500L23.500 11 29 8 28 16 37 15 33 21 37.500 26 28 27.500 '
      ' 29.500 33 21.300 30V38H18.700V30L10.500 33 12 27.500 2.500 26 7 21 '
      '3 15 12 16 11 8 16.500 11z',
    ),
    outline('M20 30V9M20 28L31 18M20 28L9 18M20 29L29 28M20 29L11 28'),
  ),
  LeafKind.oak: (
    outline(
      'M20 2C25.500 2 27 7 24.500 10 31 7.500 33.500 14 28.500 17 '
      '35.500 17 35.500 25 28.500 25 31 31 25 33.500 21.300 31V38H18.700V31 '
      'C15 33.500 9 31 11.500 25 4.500 25 4.500 17 11.500 17 '
      '6.500 14 9 7.500 15.500 10 13 7 14.500 2 20 2z',
    ),
    outline('M20 31V8M20 26L27 21M20 26L13 21M20 17L25 13M20 17L15 13'),
  ),
  LeafKind.beech: (
    outline(
      'M20 1.500C32.500 9 34.500 24 21.300 32V38H18.700V32 '
      'C5.500 24 7.500 9 20 1.500z',
    ),
    outline(
      'M20 32V7M20 27L27.500 21M20 27L12.500 21M20 20.500L27.500 14.500 '
      'M20 20.500L12.500 14.500M20 14.500L25 10M20 14.500L15 10',
    ),
  ),
  LeafKind.ginkgo: (
    outline(
      'M18.900 38L18.700 27C9 27 2.500 19 2.500 10 8 4 15 5 18.500 9.500 '
      'L20 15 21.500 9.500C25 5 32 4 37.500 10 37.500 19 31 27 21.300 27 '
      'L21.100 38z',
    ),
    outline('M20 27L8 12M20 27L13 9.500M20 27L27 9.500M20 27L32 12'),
  ),
};

extension LeafLook on LeafKind {
  Color get colour => switch (this) {
    LeafKind.maple => const Color(0xFFE0492F),
    LeafKind.oak => const Color(0xFFA86B3C),
    LeafKind.beech => const Color(0xFF5FB548),
    LeafKind.ginkgo => const Color(0xFFFFC933),
  };

  /// What a screen reader says.
  String get title => switch (this) {
    LeafKind.maple => say('Red maple leaf', 'ورقة قيقب حمراء'),
    LeafKind.oak => say('Brown oak leaf', 'ورقة بلوط بنية'),
    LeafKind.beech => say('Green beech leaf', 'ورقة زان خضراء'),
    LeafKind.ginkgo => say('Yellow ginkgo leaf', 'ورقة جنكة صفراء'),
  };
}

/// Paints a leaf of this [size] with its middle at the origin.
void paintLeaf(Canvas canvas, LeafKind kind, double size) {
  final (shape, veins) = _shapes[kind]!;
  final dark = Color.lerp(kind.colour, Palette.ink, 0.45)!;
  canvas
    ..save()
    ..scale(size / 40)
    ..translate(-20, -20)
    ..drawPath(shape, Paint()..color = kind.colour)
    ..drawPath(
      shape,
      Paint()
        ..color = dark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round,
    )
    ..drawPath(
      veins,
      Paint()
        ..color = Color.lerp(kind.colour, Colors.white, 0.45)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round,
    )
    ..restore();
}

/// One leaf, for a key.
class LeafIcon extends StatelessWidget {
  const new(this.kind, {required this.size, super.key});

  final LeafKind kind;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _LeafPainter(kind));
}

class _LeafPainter extends CustomPainter {
  const new(this.kind);

  final LeafKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    paintLeaf(canvas, kind, size.shortestSide);
  }

  @override
  bool shouldRepaint(_LeafPainter old) => old.kind != kind;
}

/// Leaves that sway down from a tree and vanish in the grass. After the answer
/// they come up again in one pile for each kind, and every pile is counted.
class LeavesView extends StatelessWidget {
  const new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    this.isOver = false,
    super.key,
  });

  final LeavesTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;

  /// Whether the answer is on show.
  final bool isOver;

  /// How long it takes to count the largest pile.
  static int countMs(LeavesTask task) =>
      _LeavesPainter._countEachMs * task.countOf(task.answer) + 260;

  @override
  Widget build(BuildContext context) => MetalRim(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _LeavesPainter(
          task: task,
          taskMs: taskMs,
          feedbackMs: feedbackMs,
          isOver: isOver,
        ),
      ),
    ),
  );
}

class _LeavesPainter extends CustomPainter {
  new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    required this.isOver,
  }) : super(repaint: Listenable.merge([taskMs, feedbackMs]));

  final LeavesTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;
  final bool isOver;

  static const _countEachMs = 70;
  static const double _grass = 34;

  @override
  void paint(Canvas canvas, Size size) {
    final room = Offset.zero & size;
    canvas
      ..save()
      ..clipRRect(
        RRect.fromRectAndRadius(room, const Radius.circular(MetalRim.radius)),
      )
      ..drawRect(
        room,
        Paint()
          ..shader = Blend.linear(room.topCenter, room.bottomCenter, const [
            Color(0xFF9ED6EE),
            Color(0xFFFBEFCB),
          ]),
      );
    _paintHills(canvas, size);
    if (isOver) {
      _paintPiles(canvas, size);
    } else {
      final leaf = min(size.width * 0.15, size.height * 0.2);
      for (final (order, one) in task.leaves.indexed) {
        _paintFalling(canvas, size, leaf, order, one);
      }
    }
    _paintTree(canvas, size);
    _paintGrass(canvas, size);
    canvas.restore();
  }

  void _paintFalling(
    Canvas canvas,
    Size size,
    double leaf,
    int order,
    FallingLeaf one,
  ) {
    final way = (taskMs.value - one.startMs) / one.fallMs;
    if (way <= 0 || way >= 1) return;
    // It leans into every swing, and shows its thin side now and then.
    final swing = sin(way * 2.6 * pi);
    final lean = cos(way * 2.6 * pi) * one.swing.sign;
    final x = (one.x + one.swing * swing) * size.width / 1000;
    // Every swing slows the fall a little.
    final down = way + 0.025 * sin(way * 5.2 * pi);
    canvas
      ..save()
      ..translate(
        x.clamp(leaf * 0.5, size.width - leaf * 0.5),
        -leaf * 0.5 + down * (size.height + leaf * 0.3),
      )
      ..rotate(0.6 * lean + order * 0.9)
      ..scale(0.35 + 0.65 * cos(way * 3.4 * pi + order).abs(), 1);
    paintLeaf(canvas, one.kind, leaf);
    canvas.restore();
  }

  /// One pile for each kind, side by side.
  void _paintPiles(Canvas canvas, Size size) {
    final column = size.width / task.kinds.length;
    final most = task.countOf(task.answer);
    final floor = size.height - _grass * 0.8;
    // The number needs room above the largest pile.
    final step = min((floor - 58) / most, 46).toDouble();
    final leaf = min(column * 0.62, max(step * 1.5, 34)).toDouble();
    for (final (place, kind) in task.kinds.indexed) {
      final x = column * (place + 0.5);
      final count = task.countOf(kind);
      final isWinner = kind == task.answer;
      final counted = min(count, (feedbackMs.value / _countEachMs).floor());
      final done = feedbackMs.value - _countEachMs * most;
      final hop = isWinner ? 12 * sin(pi * partOf(done, 40, 330)) : 0.0;
      for (var i = 0; i < counted; i++) {
        final since = feedbackMs.value - _countEachMs * (i + 1);
        final size = const Springy(9).transform(partOf(since, 0, 260));
        canvas
          ..save()
          ..translate(
            x + (i.isEven ? -1 : 1) * leaf * 0.09,
            floor - step * (i + 0.5) - hop,
          )
          ..rotate((i.isEven ? -1 : 1) * 0.3)
          ..scale(max(0.01, size));
        paintLeaf(canvas, kind, leaf);
        canvas.restore();
      }
      if (counted == 0) continue;
      final middle = Offset(x, floor - step * counted - 24 - hop);
      final light = isWinner ? partOf(done, 0, 160) : 0.0;
      canvas
        ..drawCircle(
          middle,
          18,
          Paint()..color = Color.lerp(Colors.white, Palette.right, light)!,
        )
        ..drawCircle(
          middle,
          18,
          Paint()
            ..color = Palette.ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      paintLabel(canvas, '$counted', middle, size: 20, colour: Palette.ink);
    }
  }

  void _paintHills(Canvas canvas, Size size) {
    final (w, h) = (size.width, size.height);
    canvas
      ..drawPath(
        Path()
          ..moveTo(0, h * 0.8)
          ..quadraticBezierTo(w * 0.25, h * 0.62, w * 0.55, h * 0.8)
          ..quadraticBezierTo(w * 0.8, h * 0.68, w, h * 0.76)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        Paint()..color = const Color(0xFFCFDF9F),
      )
      ..drawPath(
        Path()
          ..moveTo(0, h * 0.9)
          ..quadraticBezierTo(w * 0.4, h * 0.76, w, h * 0.92)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        Paint()..color = const Color(0xFFB4CF85),
      );
  }

  /// The lowest branches of the tree that the leaves fall from.
  void _paintTree(Canvas canvas, Size size) {
    final w = size.width;
    final wood = Paint()
      ..color = const Color(0xFF6E4A30)
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas
      ..drawPath(
        Path()
          ..moveTo(-6, 8)
          ..quadraticBezierTo(w * 0.35, 22, w * 0.62, 2),
        wood,
      )
      ..drawPath(
        Path()
          ..moveTo(w + 6, 14)
          ..quadraticBezierTo(w * 0.86, 16, w * 0.74, 0),
        wood..strokeWidth = 7,
      );
    for (final (colour, drop) in const [
      (Color(0xFFD98A2B), 0.0),
      (Color(0xFFEFAA3F), -9.0),
    ]) {
      final crown = Paint()..color = colour;
      for (var i = 0; i < 9; i++) {
        canvas.drawCircle(
          Offset(w * (i + 0.2) / 8.4, drop - 2 + 5 * sin(i * 2.3)),
          w * 0.062 + 4 * sin(i * 1.7 + 1),
          crown,
        );
      }
    }
  }

  /// High grass in front, which hides what has landed.
  void _paintGrass(Canvas canvas, Size size) {
    final top = size.height - _grass;
    for (final (colour, lift, shift) in const [
      (Color(0xFF4C9A4B), 9.0, 0.0),
      (Color(0xFF3B8440), 0.0, 7.0),
    ]) {
      final blades = Path()..moveTo(0, size.height);
      for (var x = -shift; x < size.width + 14; x += 14) {
        final high = 6 * sin(x * 0.09 + shift);
        blades
          ..lineTo(x, top + 14 - lift)
          ..lineTo(x + 7, top - 2 - lift + high);
      }
      blades
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(blades, Paint()..color = colour);
    }
  }

  @override
  bool shouldRepaint(_LeavesPainter old) => true;
}
