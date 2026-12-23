import 'dart:math';

import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/drawing/label.dart';
import 'package:brain_crown/drawing/shapes.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A card for each shape to remember. They turn over one by one, and again
/// when the player finds them.
class CardsView extends StatelessWidget {
  const new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    this.found = const [],
    this.isOver = false,
    super.key,
  });

  final ShapesTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;

  /// When the player found each card so far.
  final List<double> found;

  /// Whether the answer is on show.
  final bool isOver;

  @override
  Widget build(BuildContext context) => MetalRim(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _CardsPainter(
          task: task,
          taskMs: taskMs,
          feedbackMs: feedbackMs,
          found: found,
          isOver: isOver,
        ),
      ),
    ),
  );
}

/// The colours of the shapes on white paper.
extension ShapeOnPaper on Shape {
  Color get onPaper => switch (this) {
    Shape.circle => const Color(0xFFEB8F00),
    Shape.triangle => const Color(0xFFDB2F6B),
    Shape.square => const Color(0xFF4B4266),
    Shape.star => const Color(0xFF1B7FD6),
    Shape.heart => const Color(0xFFE8502A),
    Shape.moon => const Color(0xFF8452D1),
  };
}

class _CardsPainter extends CustomPainter {
  new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    required this.found,
    required this.isOver,
  }) : super(repaint: Listenable.merge([taskMs, feedbackMs]));

  final ShapesTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;
  final List<double> found;
  final bool isOver;

  static const double _gap = 10;

  /// The table around the cards.
  static const double _edge = 16;
  static const double _turnMs = 170;

  int get _count => task.sequence.length;

  /// Whether every card was found.
  bool get _isRight => found.length == _count;

  /// How far the card at [place] is turned, from 0 for its back to 1.
  double _turnOf(int place) {
    if (place < found.length) {
      final since = taskMs.value + feedbackMs.value - found[place];
      return Curves.easeOutBack.transform(partOf(since, 0, _turnMs));
    }
    if (isOver) {
      final wait = 160.0 + 70 * (place - found.length);
      return Curves.easeOutBack.transform(
        partOf(feedbackMs.value, wait, wait + _turnMs),
      );
    }
    final start = ShapesTask.leadInMs + 1.0 * place * task.eachMs;
    final end = start + task.eachMs;
    return Curves.easeOut.transform(
          partOf(taskMs.value, start, start + _turnMs * 0.8),
        ) *
        (1 - Curves.easeIn.transform(partOf(taskMs.value, end - 110, end)));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final table = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(table, const Radius.circular(MetalRim.radius)),
      Paint()
        ..shader = Blend.radial(table.center, size.longestSide * 0.7, [
          const Color(0xFF4A2A50),
          const Color(0xFF2B1A35),
        ]),
    );
    final rows = _count > 4 ? 2 : 1;
    final columns = (_count / rows).ceil();
    // Two rows keep the size of one row of four.
    final width = min(
      (size.width - 2 * _edge - _gap * (max(columns, 3) - 1)) / max(columns, 3),
      ((size.height - 2 * _edge - _gap * (rows - 1)) / rows) * 0.76,
    );
    final card = Size(width, width / 0.76);
    final height = rows * card.height + (rows - 1) * _gap;
    for (var place = 0; place < _count; place++) {
      final row = place ~/ columns;
      final inRow = min(columns, _count - row * columns);
      final left =
          (size.width - inRow * card.width - (inRow - 1) * _gap) / 2 +
          (place - row * columns) * (card.width + _gap);
      final top = (size.height - height) / 2 + row * (card.height + _gap);
      _paintCard(canvas, Offset(left, top) & card, place);
    }
  }

  void _paintCard(Canvas canvas, Rect card, int place) {
    final turn = _turnOf(place);
    final angle = pi * turn;
    // A turning card comes a little closer.
    final lift = sin(pi * turn.clamp(0, 1));
    var hop = 0.0;
    if (isOver && _isRight) {
      hop = 14 * sin(pi * partOf(feedbackMs.value - 45 * place, 140, 420));
    }
    final radius = Radius.circular(card.width * 0.16);
    final shape = Rect.fromCenter(
      center: Offset.zero,
      width: card.width,
      height: card.height,
    );
    canvas
      ..save()
      ..translate(card.center.dx, card.center.dy - hop)
      ..scale(max(0.02, cos(angle).abs()) * (1 + 0.1 * lift), 1 + 0.1 * lift)
      ..drawRRect(
        RRect.fromRectAndRadius(shape.shift(const Offset(0, 4)), radius),
        Paint()..color = const Color(0x55000000),
      );
    if (turn > 0.5) {
      _paintFace(canvas, shape, radius, place);
    } else {
      _paintBack(canvas, shape, radius, place);
    }
    canvas.restore();
  }

  void _paintFace(Canvas canvas, Rect card, Radius radius, int place) {
    final body = RRect.fromRectAndRadius(card, radius);
    canvas.drawRRect(body, Paint()..color = Colors.white);
    // The first card that the player didn't know.
    if (isOver && place == found.length) {
      canvas.drawRRect(
        body.deflate(2.5),
        Paint()
          ..color = Palette.memory
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5,
      );
    }
    final size = card.width * 0.72;
    final shape = task.sequence[place];
    paintShape(
      canvas,
      shape,
      topLeft: -Offset(size, size) / 2,
      size: size,
      colour: shape.onPaper,
    );
  }

  void _paintBack(Canvas canvas, Rect card, Radius radius, int place) {
    final body = RRect.fromRectAndRadius(card, radius);
    canvas
      ..drawRRect(
        body,
        Paint()
          ..shader = Blend.linear(card.topLeft, card.bottomRight, const [
            Color(0xFFD9548A),
            Color(0xFF8E3A78),
          ]),
      )
      ..drawRRect(
        body.deflate(card.width * 0.08),
        Paint()
          ..color = const Color(0x55FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    paintLabel(
      canvas,
      '${place + 1}',
      Offset.zero,
      size: card.width * 0.34,
      colour: const Color(0x99FFFFFF),
    );
  }

  @override
  bool shouldRepaint(_CardsPainter old) => true;
}
