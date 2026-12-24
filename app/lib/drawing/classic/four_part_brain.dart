import 'dart:math';

import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/drawing/brain_lines.dart';
import 'package:brain_crown/drawing/label.dart';
import 'package:brain_crown/drawing/outline.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// The drawing plane, with the middle of the brain at its origin. It leaves
/// room for the part that lifts out.
const _view = Rect.fromLTRB(-214, -164, 214, 160);

/// Where each part lies, seen from the middle.
const Map<Area, Offset> _ways = {
  Area.calculation: Offset(-1, 0),
  Area.logic: Offset(1, 0),
  Area.memory: Offset(0, -1),
  Area.visual: Offset(0, 1),
};

/// Where the points of each part are written.
const Map<Area, Offset> _spots = {
  Area.calculation: Offset(-112, 0),
  Area.logic: Offset(112, 0),
  Area.memory: Offset(0, -82),
  Area.visual: Offset(0, 80),
};

/// The circle in the middle that holds the total.
const double _hub = 46;

/// How large an empty part is drawn in its colour, just hidden by the circle.
double _emptyOf(Area area) => _ways[area]!.dx == 0 ? 0.45 : 0.33;

/// The game's brain, moved so that the X has its middle at the origin.
const _middle = Offset(203, 140);
final Path _outline = brainOutline.shift(-_middle);
final Path _stem = brainStem.shift(-_middle);

/// The four parts, cut by an X.
final Map<Area, Path> _parts = {
  for (final MapEntry(key: area, value: way) in _ways.entries)
    area: Path.combine(PathOperation.intersect, _outline, _wedge(way)),
};

Path _wedge(Offset way) {
  // The X runs through the corners of the brain.
  const corner = Offset(420, 290);
  final (a, b) = way.dx != 0
      ? (
          Offset(way.dx * corner.dx, -corner.dy),
          Offset(way.dx * corner.dx, corner.dy),
        )
      : (
          Offset(-corner.dx, way.dy * corner.dy),
          Offset(corner.dx, way.dy * corner.dy),
        );
  return Path()
    ..moveTo(0, 0)
    ..lineTo(a.dx, a.dy)
    ..lineTo(b.dx, b.dy)
    ..close();
}

final Path _folds = Path()
  ..addPath(brainFolds, -_middle)
  // The X leaves room for a few more.
  ..addPath(
    outline(
      'M-22 -108c14-10 28 0 22 14M-52 98c10 10 28 4 26-10 '
      'M34 96c12 6 24-2 22-14M-160 20c14-8 28 4 20 18M84 52c-4 12 8 22 20 16',
    ),
    Offset.zero,
  );

/// One moment of the brain.
@immutable
class BrainMoment {
  const new({
    required this.fill,
    this.points = const {},
    this.total,
    this.crack = 1,
    this.lifted,
    this.lift = 0,
    this.seconds = 0,
  });

  /// How far each part is filled from the middle, from 0 to 1. It may swing a
  /// little past that.
  final Map<Area, double> fill;

  /// What is written on each part.
  final Map<Area, int> points;

  /// What is written in the middle.
  final int? total;

  /// How far the four parts have come apart, from 0 to 1.
  final double crack;

  /// The strongest part.
  final Area? lifted;

  /// How far [lifted] has come out of the brain, from 0 to 1.
  final double lift;

  /// The time, for a slow breath.
  final double seconds;
}

/// A brain in four coloured parts that fill from the middle.
class FourPartBrain extends StatelessWidget {
  const new({
    required this.moments,
    required this.moment,
    required this.label,
    this.colour,
    super.key,
  });

  /// Repaints when this changes.
  final Listenable moments;

  /// How the brain looks now.
  final BrainMoment Function() moment;

  /// What a screen reader says.
  final String label;

  /// One colour for all parts, or null for the colour of each area.
  final Color? colour;

  /// The width of the picture for each unit of its height.
  static double get aspectRatio => _view.width / _view.height;

  /// Where the part of [area] is, when it is lifted out of a brain of this
  /// [size].
  static Offset spotOf(Area area, Size size) =>
      (_spots[area]! + _ways[area]! * 30 - _view.topLeft) *
      (size.width / _view.width);

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: label,
    child: ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _FourPartPainter(moments, moment, colour),
          ),
        ),
      ),
    ),
  );
}

class _FourPartPainter extends CustomPainter {
  new(this.moments, this.moment, this.colour) : super(repaint: moments);

  final Listenable moments;
  final BrainMoment Function() moment;
  final Color? colour;

  @override
  void paint(Canvas canvas, Size size) {
    final now = moment();
    canvas
      ..scale(size.width / _view.width)
      ..translate(-_view.left, -_view.top)
      ..scale(1 + 0.009 * sin(1.7 * now.seconds))
      ..drawPath(_stem, Paint()..color = Palette.unlit);
    for (final area in _ways.keys) {
      if (area != now.lifted) _paintPart(canvas, now, area);
    }
    if (now.lifted case final lifted?) _paintPart(canvas, now, lifted);
    _paintHub(canvas, now);
    for (final area in now.points.keys) {
      _paintPoints(canvas, now, area);
    }
  }

  /// How far the part of [area] is from its place in a whole brain.
  Offset _shiftOf(BrainMoment now, Area area) {
    final isLifted = area == now.lifted;
    final float = isLifted ? 2.5 * sin(2.3 * now.seconds) * now.lift : 0.0;
    final lift = isLifted ? 24 * now.lift + float : 0.0;
    return _ways[area]! * (4.5 * now.crack + lift);
  }

  void _paintPart(Canvas canvas, BrainMoment now, Area area) {
    final part = _parts[area]!;
    final isLifted = area == now.lifted;
    final dim = now.lifted == null || isLifted ? 0.0 : 0.45 * now.lift;
    final tint = Color.lerp(
      colour ?? area.colour,
      Palette.background,
      dim.clamp(0, 1),
    )!;
    final shift = _shiftOf(now, area);
    canvas
      ..save()
      ..translate(shift.dx, shift.dy);
    if (isLifted && now.lift > 0) {
      canvas.scale(1 + 0.05 * now.lift);
      final glow = Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..color = tint.withValues(alpha: (0.05 * now.lift).clamp(0, 1));
      // Thin layers on top of each other look soft, and cost less than a blur.
      for (final width in const [52.0, 42.0, 33.0, 25.0, 17.0, 9.0]) {
        canvas.drawPath(part, glow..strokeWidth = width);
      }
    }
    canvas
      ..drawPath(
        part,
        Paint()..color = Color.lerp(Palette.background, tint, 0.24)!,
      )
      ..save()
      ..clipPath(part);
    // It grows from the edge of the middle circle to the edge of the brain. The
    // coloured share of what the circle leaves free is the share of the points.
    final empty = pow(_emptyOf(area), 2);
    final fill = now.fill[area] ?? 0;
    if (fill > 0) {
      canvas
        ..save()
        ..scale(sqrt(empty + (1 - empty) * fill))
        ..drawPath(
          part,
          Paint()
            ..shader = Blend.radial(
              Offset.zero,
              170,
              [Color.lerp(tint, Colors.white, 0.35)!, tint],
              const [0.2, 0.75],
            ),
        )
        ..drawPath(
          part,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..color = Colors.white.withValues(alpha: 0.45),
        )
        ..restore();
    }
    canvas
      ..drawPath(
        _folds,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = Palette.background.withValues(alpha: 0.3),
      )
      ..restore()
      ..drawPath(
        part,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round
          ..color = Color.lerp(Palette.background, tint, 0.75)!,
      )
      ..restore();
  }

  void _paintHub(Canvas canvas, BrainMoment now) {
    final total = now.total;
    if (total == null) return;
    canvas
      ..drawCircle(Offset.zero, _hub, Paint()..color = Palette.background)
      ..drawCircle(
        Offset.zero,
        _hub - 2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = Palette.text,
      );
    paintLabel(
      canvas,
      '$total',
      Offset.zero,
      size: total > 999 ? 27 : 31,
      colour: Palette.text,
    );
  }

  void _paintPoints(Canvas canvas, BrainMoment now, Area area) {
    final spot = _spots[area]! + _shiftOf(now, area);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: spot, width: 66, height: 34),
        const Radius.circular(17),
      ),
      Paint()..color = Palette.background.withValues(alpha: 0.82),
    );
    paintLabel(
      canvas,
      '${now.points[area]}',
      spot,
      size: 22,
      colour: Palette.text,
    );
  }

  @override
  bool shouldRepaint(_FourPartPainter old) => true;
}

/// When everything happens in the show at the end of a Classic day, in
/// milliseconds.
class BrainShow {
  new(this.brain) : _order = brain.fromWeakest;

  final ClassicBrain brain;
  final List<Area> _order;

  static const double _cutAt = 500;
  static const double _fillsAt = 850;
  static const double _stepMs = 520;
  static const double _fillMs = 600;

  /// The pause before the strongest part.
  static const double _pauseMs = 380;

  /// When the part at [place] starts to fill, the weakest first.
  double fillAt(int place) =>
      _fillsAt + _stepMs * place + (place == _order.length - 1 ? _pauseMs : 0);

  /// When the strongest part lifts out.
  double get liftAt => fillAt(_order.length - 1) + _fillMs;

  /// When the words below the brain appear.
  double get endAt => liftAt + 420;

  /// How the brain looks after [ms].
  BrainMoment at(double ms, double seconds) {
    final points = <Area, int>{};
    final fill = <Area, double>{};
    for (final (place, area) in _order.indexed) {
      final start = fillAt(place);
      final score = brain.scores[area]!;
      final t = partOf(ms, start, start + _fillMs);
      fill[area] =
          score / ClassicBrain.fullPart * const Springy(9).transform(t);
      if (ms >= start) {
        points[area] = (score * Curves.easeOutCubic.transform(t)).round();
      }
    }
    return BrainMoment(
      fill: fill,
      points: points,
      total: points.values.fold(0, (sum, one) => sum! + one),
      crack: const Springy(12).transform(partOf(ms, _cutAt, _cutAt + 420)),
      lifted: brain.strongest,
      lift: const Springy(8).transform(partOf(ms, liftAt, liftAt + 700)),
      seconds: seconds,
    );
  }
}
