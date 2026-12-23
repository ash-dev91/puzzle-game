import 'dart:math';
import 'dart:ui' as ui;

import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Threads that hang from a branch, with side threads between them. After the
/// answer the spider runs its way down, and the threads shake under it.
class WebView extends StatelessWidget {
  const new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    this.isOver = false,
    super.key,
  });

  final WebTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;

  /// Whether the spider runs.
  final bool isOver;

  /// How long the spider needs from the top to the bottom.
  static int runMs(WebTask task) => min(1150, 480 + 90 * task.crossed);

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _WebPainter(
        task: task,
        taskMs: taskMs,
        feedbackMs: feedbackMs,
        isOver: isOver,
      ),
    ),
  );
}

/// The way of the spider in a picture of one size.
class _Way {
  new(WebTask task, this._size, this._threads) {
    final route = task.route;
    final path = Path()..moveTo(xOf(route.first), _start);
    final reached = <int, double>{};
    for (var i = 0; i < task.crossings.length; i++) {
      final (from, to) = (route[i], route[i + 1]);
      if (from == to) continue;
      final y = yOf(i, task.crossings.length);
      path.lineTo(xOf(from), y);
      reached[i] = path.computeMetrics().single.length;
      path.quadraticBezierTo(
        (xOf(from) + xOf(to)) / 2,
        y + 2 * sag,
        xOf(to),
        y,
      );
    }
    path.lineTo(xOf(route.last), _size.height);
    line = path.computeMetrics().single;
    reachedAt = {
      for (final MapEntry(key: place, value: length) in reached.entries)
        place: length / line.length,
    };
  }

  static const double _start = 58;

  /// How far a side thread hangs through in its middle.
  static const double sag = 5;

  final Size _size;
  final int _threads;

  late final ui.PathMetric line;

  /// The part of the way at which the spider steps on each side thread.
  late final Map<int, double> reachedAt;

  double xOf(int thread) => _size.width * (thread + 0.5) / _threads;

  double yOf(int crossing, int count) {
    const top = 92.0;
    final bottom = _size.height - 26;
    return top + (bottom - top) * (count == 1 ? 0.5 : crossing / (count - 1));
  }
}

class _WebPainter extends CustomPainter {
  new({
    required this.task,
    required this.taskMs,
    required this.feedbackMs,
    required this.isOver,
  }) : super(repaint: Listenable.merge([taskMs, feedbackMs]));

  final WebTask task;
  final ValueListenable<double> taskMs;
  final ValueListenable<double> feedbackMs;
  final bool isOver;

  static const _thread = Color(0xFFD9D3E8);
  static const _spider = Color(0xFF9C7BFF);

  _Way? _way;
  Size? _waySize;

  static double _runOf(double t) => Curves.easeInOutSine.transform(t);

  @override
  void paint(Canvas canvas, Size size) {
    if (size != _waySize) {
      _way = _Way(task, size, task.threads);
      _waySize = size;
    }
    final way = _way!;
    final room = Offset.zero & size;
    canvas
      ..save()
      ..clipRRect(
        RRect.fromRectAndCorners(
          room,
          topLeft: const Radius.circular(28),
          topRight: const Radius.circular(28),
          bottomLeft: const Radius.circular(10),
          bottomRight: const Radius.circular(10),
        ),
      )
      ..drawRect(
        room,
        Paint()
          ..shader = ui.Gradient.linear(
            room.topCenter,
            room.bottomCenter,
            const [Color(0xFF16352F), Color(0xFF1A1D2B)],
          ),
      );
    _paintOldWeb(canvas, room.topRight, 0.75 * pi);
    _paintOldWeb(canvas, room.bottomLeft, -0.25 * pi);
    final runMs = WebView.runMs(task).toDouble();
    final time = isOver ? partOf(feedbackMs.value, 0, runMs) : 0.0;
    final done = _runOf(time);
    _paintThreads(canvas, size, way, done, runMs);
    if (isOver) {
      final trail = way.line.extractPath(0, way.line.length * done);
      for (final (width, alpha) in const [(12.0, 0.22), (5.0, 1.0)]) {
        canvas.drawPath(
          trail,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = width
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..color = Palette.logic.withValues(alpha: alpha),
        );
      }
    }
    _paintBranch(canvas, size);
    _paintSpider(canvas, way, done, runs: time > 0 && time < 1);
    canvas.restore();
  }

  /// A faint web in a [corner] of the picture, which opens towards [angle].
  void _paintOldWeb(Canvas canvas, Offset corner, double angle) {
    const spokes = 5;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0x1FFFFFFF);
    Offset at(int spoke, double way) =>
        corner +
        Offset.fromDirection(
          angle + pi / 4 * (spoke / (spokes - 1) * 2 - 1),
          way,
        );
    for (var spoke = 0; spoke < spokes; spoke++) {
      canvas.drawLine(corner, at(spoke, 190), paint);
    }
    for (var way = 40.0; way < 180; way += 34) {
      final ring = Path()..moveTo(at(0, way).dx, at(0, way).dy);
      for (var spoke = 1; spoke < spokes; spoke++) {
        final to = at(spoke, way);
        // Each piece hangs in towards the corner.
        final half = corner + (at(spoke - 1, way) + to - corner * 2) / 2 * 0.86;
        ring.quadraticBezierTo(half.dx, half.dy, to.dx, to.dy);
      }
      canvas.drawPath(ring, paint);
    }
  }

  void _paintThreads(
    Canvas canvas,
    Size size,
    _Way way,
    double done,
    double runMs,
  ) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = _thread;
    for (var thread = 0; thread < task.threads; thread++) {
      final x = way.xOf(thread);
      canvas.drawLine(Offset(x, 14), Offset(x, size.height), paint);
    }
    final joint = Paint()..color = Colors.white;
    for (final (i, left) in task.crossings.indexed) {
      final y = way.yOf(i, task.crossings.length);
      final (from, to) = (way.xOf(left), way.xOf(left + 1));
      var sag = _Way.sag;
      if (way.reachedAt[i] case final at? when done > at) {
        // It swings after the spider stepped on it.
        final since = (done - at) * runMs;
        sag += 11 * exp(-since / 170) * sin(since / 26);
      }
      canvas
        ..drawPath(
          Path()
            ..moveTo(from, y)
            ..quadraticBezierTo((from + to) / 2, y + 2 * sag, to, y),
          paint,
        )
        ..drawCircle(Offset(from, y), 4, joint)
        ..drawCircle(Offset(to, y), 4, joint);
    }
  }

  void _paintBranch(Canvas canvas, Size size) {
    final branch = Path()
      ..moveTo(-10, 16)
      ..cubicTo(size.width * 0.3, 4, size.width * 0.6, 26, size.width + 10, 10);
    canvas.drawPath(
      branch,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 17
        ..color = const Color(0xFF7A5238),
    );
    for (final (part, turn) in const [
      (0.12, -0.5),
      (0.47, 0.6),
      (0.86, -0.7),
    ]) {
      final leaf = Path()
        ..quadraticBezierTo(13, -11, 28, 0)
        ..quadraticBezierTo(13, 11, 0, 0);
      canvas
        ..save()
        ..translate(size.width * part, 20)
        ..rotate(turn + 0.06 * sin(taskMs.value / 600 + part * 9))
        ..drawPath(leaf, Paint()..color = const Color(0xFF3FA56F))
        ..restore();
    }
  }

  void _paintSpider(
    Canvas canvas,
    _Way way,
    double done, {
    required bool runs,
  }) {
    final line = way.line;
    final at = line.getTangentForOffset(line.length * done)!;
    final now = taskMs.value + feedbackMs.value;
    // It waits on its thread, bobbing up and down.
    final bob = done == 0 ? 4 * sin(now / 260) : 0.0;
    final step = runs ? now / 28 : now / 420;
    final reach = runs ? 0.5 : 0.12;
    final legs = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = _spider;
    canvas
      ..save()
      ..translate(at.position.dx, at.position.dy + bob);
    for (final side in const [-1.0, 1.0]) {
      for (var leg = 0; leg < 4; leg++) {
        final turn =
            -0.75 +
            0.5 * leg +
            reach * sin(step + leg * 1.7 + (side > 0 ? 2 : 0));
        final knee = Offset(side * 17 * cos(turn), 17 * sin(turn) - 5);
        canvas.drawPath(
          Path()
            ..moveTo(side * 6, 0)
            ..lineTo(knee.dx, knee.dy)
            ..lineTo(knee.dx + side * 6, knee.dy + 12),
          legs,
        );
      }
    }
    canvas.drawCircle(
      Offset.zero,
      14,
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(-4, -5),
          20,
          [
            Color.lerp(_spider, Colors.white, 0.5)!,
            _spider,
            const Color(0xFF6A49C9),
          ],
          const [0, 0.5, 1],
        ),
    );
    // It looks where it goes.
    final look = runs ? at.vector * 1.8 : const Offset(0, 1.6);
    final blink = now % 2600 < 110 ? 0.15 : 1.0;
    for (final x in const [-5.0, 5.0]) {
      canvas
        ..drawOval(
          Rect.fromCenter(center: Offset(x, -2), width: 8, height: 9 * blink),
          Paint()..color = Colors.white,
        )
        ..drawOval(
          Rect.fromCenter(
            center: Offset(x, -2) + look,
            width: 4,
            height: 4 * blink,
          ),
          Paint()..color = Palette.ink,
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WebPainter old) => true;
}
