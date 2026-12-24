import 'dart:math';

import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/drawing/shapes.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Paints a box of this [size] around the origin, with the mark of its colour.
void paintBox(Canvas canvas, Tint tint, double size, {double alpha = 1}) {
  final side = Rect.fromCenter(center: Offset.zero, width: size, height: size);
  final radius = Radius.circular(size * 0.1);
  final colour = tint.colour;
  final dark = Color.lerp(colour, Palette.ink, 0.42)!;
  final body = RRect.fromRectAndRadius(side.deflate(size * 0.025), radius);
  canvas
    ..drawRRect(body, Paint()..color = colour.withValues(alpha: alpha))
    // The lid catches the light.
    ..drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(body.left, body.top, body.right, body.top + size * 0.17),
        topLeft: radius,
        topRight: radius,
      ),
      Paint()
        ..color = Color.lerp(
          colour,
          Colors.white,
          0.45,
        )!.withValues(alpha: alpha),
    )
    ..drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(
          body.left,
          body.bottom - size * 0.12,
          body.right,
          body.bottom,
        ),
        bottomLeft: radius,
        bottomRight: radius,
      ),
      Paint()
        ..color = Color.lerp(
          colour,
          Palette.ink,
          0.2,
        )!.withValues(alpha: alpha),
    )
    ..drawRRect(
      body,
      Paint()
        ..color = dark.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.6, size * 0.045),
    );
  final mark = size * 0.46;
  paintShape(
    canvas,
    tint.mark,
    topLeft: Offset(-mark / 2, -mark / 2 + size * 0.03),
    size: mark,
    colour: dark.withValues(alpha: 0.75 * alpha),
  );
}

/// One box, for a key.
class BoxIcon extends StatelessWidget {
  const new(this.tint, {required this.size, super.key});

  final Tint tint;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _BoxPainter(tint));
}

class _BoxPainter extends CustomPainter {
  const new(this.tint);

  final Tint tint;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    paintBox(canvas, tint, size.shortestSide);
  }

  @override
  bool shouldRepaint(_BoxPainter old) => old.tint != tint;
}

/// A stack of boxes that stands for a moment and tumbles down. Each box the
/// player finds drops back into its place.
class BoxesView extends StatelessWidget {
  const new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    this.found = const [],
    this.mistake,
    this.isOver = false,
    super.key,
  });

  final BoxesTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;

  /// When the player found each box so far.
  final List<double> found;

  /// The wrong colour the player tapped for the next box.
  final Tint? mistake;

  /// Whether the answer is on show.
  final bool isOver;

  /// How long a box needs to its place.
  static const double dropMs = 330;

  @override
  Widget build(BuildContext context) => MetalRim(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _BoxesPainter(
          task: task,
          taskMs: taskMs,
          feedbackMs: feedbackMs,
          found: found,
          mistake: mistake,
          isOver: isOver,
          isStill: lessMotionOf(context),
        ),
      ),
    ),
  );
}

class _BoxesPainter extends CustomPainter {
  new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    required this.found,
    required this.mistake,
    required this.isOver,
    required this.isStill,
  }) : super(repaint: Listenable.merge([taskMs, feedbackMs]));

  final BoxesTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;
  final List<double> found;
  final Tint? mistake;
  final bool isOver;
  final bool isStill;

  static const double _floor = 30;

  @override
  void paint(Canvas canvas, Size size) {
    final room = Offset.zero & size;
    final ground = size.height - _floor;
    canvas
      ..save()
      ..clipRRect(
        RRect.fromRectAndRadius(room, const Radius.circular(MetalRim.radius)),
      )
      ..drawRect(
        room,
        Paint()
          ..shader = Blend.linear(room.topCenter, room.bottomCenter, const [
            Color(0xFF7FB7D6),
            Color(0xFFCDE6EE),
          ]),
      );
    _paintShed(canvas, size, ground);
    // A small stack has larger boxes, but never as wide as the picture.
    final box = min(
      (size.width - 36) / (max(task.rows.first, 3) + 0.4),
      (ground - 14) / (max(task.rows.length, 2) + 0.35),
    );
    final places = _placesOf(size.width / 2, ground, box);
    for (final (order, place) in places.indexed) {
      _paintPlace(canvas, place, order, box, size);
    }
    canvas.restore();
  }

  /// The middle of each box. A row stands in the middle of the one below.
  List<Offset> _placesOf(double middle, double ground, double box) => [
    for (final (row, count) in task.rows.indexed)
      for (var i = 0; i < count; i++)
        Offset(
          middle + (i - (count - 1) / 2) * box,
          ground - box * (row + 0.5),
        ),
  ];

  void _paintPlace(
    Canvas canvas,
    Offset place,
    int order,
    double box,
    Size size,
  ) {
    final now = taskMs.value;
    if (order < found.length) {
      final since = now + feedbackMs.value - found[order];
      final hop = isOver && mistake == null
          ? box *
                0.2 *
                sin(pi * partOf(feedbackMs.value - 35 * order, 260, 520))
          : 0.0;
      return _paintDrop(
        canvas,
        place - Offset(0, hop),
        task.boxes[order],
        box,
        since,
      );
    }
    if (now < task.showMs && !isOver) {
      return _paintStanding(canvas, place, order, box, size);
    }
    final isNext = order == found.length;
    if (isOver) {
      // First the wrong box is thrown out, and then the right ones land.
      if (isNext) {
        final t = partOf(feedbackMs.value, 260, 620);
        if (t < 1) {
          canvas
            ..save()
            ..translate(
              place.dx + 10 * sin(partOf(feedbackMs.value, 0, 260) * 6 * pi),
              place.dy + size.height * t * t,
            )
            ..rotate(1.6 * t);
          paintBox(canvas, mistake!, box);
          canvas.restore();
        }
      }
      final wait = 480.0 + 90 * (order - found.length);
      if (feedbackMs.value > wait) {
        _paintDrop(
          canvas,
          place,
          task.boxes[order],
          box,
          feedbackMs.value - wait,
        );
        if (isNext) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: place, width: box, height: box),
              Radius.circular(box * 0.12),
            ),
            Paint()
              ..color = Colors.white.withValues(
                alpha: partOf(feedbackMs.value - wait, dropEnd, dropEnd + 120),
              )
              ..style = PaintingStyle.stroke
              ..strokeWidth = 5,
          );
        }
        return;
      }
      if (isNext) return;
    }
    _paintGap(canvas, place, box, isNext: isNext && !isOver);
  }

  static const double dropEnd = BoxesView.dropMs;

  /// The whole stack before and while it tumbles down.
  void _paintStanding(
    Canvas canvas,
    Offset place,
    int order,
    double box,
    Size size,
  ) {
    final fall = partOf(taskMs.value, task.lookMs - 0.0, task.showMs - 40.0);
    final rise = isStill
        ? 1.0
        : const Springy(7).transform(partOf(taskMs.value - 28 * order, 0, 260));
    // The ones at the top go first and furthest.
    final height = task.boxes.length - order;
    final way = isStill
        ? 0.0
        : partOf(fall, 0.05 * (height % 4), 0.72 + 0.05 * (height % 4));
    final side = order.isEven ? -1 : 1;
    canvas
      ..save()
      ..translate(
        place.dx + side * box * (0.4 + 0.25 * (order % 3)) * way,
        place.dy + (size.height + box) * way * way - box * 0.5 * (1 - rise),
      )
      ..rotate(side * (1.2 + 0.5 * (order % 3)) * way)
      ..scale(max(0.01, rise));
    paintBox(canvas, task.boxes[order], box, alpha: isStill ? 1 - fall : 1);
    canvas.restore();
  }

  /// A box on its way down to its [place]. It lands with a small bounce.
  void _paintDrop(
    Canvas canvas,
    Offset place,
    Tint tint,
    double box,
    double since,
  ) {
    final t = isStill ? 1.0 : partOf(since, 0, dropEnd);
    final high = 1 - Curves.bounceOut.transform(t);
    final squash =
        0.12 * sin(pi * partOf(since, dropEnd * 0.36, dropEnd * 0.7));
    canvas
      ..save()
      ..translate(place.dx, place.dy - box * 1.7 * high + box / 2)
      ..scale(1 + squash, 1 - squash)
      ..translate(0, -box / 2);
    paintBox(canvas, tint, box, alpha: partOf(since, -1, 40));
    canvas.restore();
  }

  /// The empty place of a box. The next one to fill beats.
  void _paintGap(
    Canvas canvas,
    Offset place,
    double box, {
    required bool isNext,
  }) {
    final beat = isStill ? 0.5 : 0.5 + 0.5 * sin(taskMs.value / 170);
    final gap = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: place,
        width: box,
        height: box,
      ).deflate(box * 0.07),
      Radius.circular(box * 0.1),
    );
    canvas
      ..drawRRect(
        gap,
        Paint()
          ..color = Colors.white.withValues(
            alpha: isNext ? 0.5 + 0.35 * beat : 0.28,
          ),
      )
      ..drawRRect(
        gap,
        Paint()
          ..color = isNext ? Palette.ink : const Color(0x775A6E7C)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isNext ? 3.5 : 2,
      );
  }

  /// The wall and the floor of a shed.
  void _paintShed(Canvas canvas, Size size, double ground) {
    final seam = Paint()
      ..color = const Color(0x22395A70)
      ..strokeWidth = 2;
    for (var x = size.width / 12; x < size.width; x += size.width / 6) {
      canvas.drawLine(Offset(x, 0), Offset(x, ground), seam);
    }
    canvas
      ..drawRect(
        Rect.fromLTRB(0, ground, size.width, size.height),
        Paint()..color = const Color(0xFFB98A5B),
      )
      ..drawRect(
        Rect.fromLTRB(0, ground, size.width, ground + 5),
        Paint()..color = const Color(0xFFD9AC7A),
      );
  }

  @override
  bool shouldRepaint(_BoxesPainter old) => true;
}
