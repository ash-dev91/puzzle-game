import 'dart:math';
import 'dart:ui' as ui;

import 'package:brain_crown/drawing/brain_lines.dart';
import 'package:brain_crown/drawing/frame_watch.dart';
import 'package:brain_crown/drawing/outline.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The brain's light effect, loaded once when the app starts. Null draws flat
/// colours instead.
final brainShaderProvider = Provider<ui.FragmentProgram?>((ref) => null);

/// Whether this phone draws the moving brain fast enough.
final brainMayMoveProvider = NotifierProvider<BrainMayMove, bool>(
  BrainMayMove.new,
);

class BrainMayMove extends Notifier<bool> {
  @override
  bool build() => true;

  /// Keeps the brain still from now on.
  void stop() => state = false;
}

/// The part of the drawing plane that the brain fills.
const _view = Rect.fromLTWH(22, 14, 362, 260);

/// Four parts, cut by an X through the middle.
final Map<Area, Path> _regions = {
  Area.logic: outline('M203 140L623 -150V430Z'),
  Area.calculation: outline('M203 140L-217 -150V430Z'),
  Area.memory: outline('M203 140L-217 -150H623Z'),
  Area.visual: outline('M203 140L-217 430H623Z'),
};

/// The lines between the areas, from the middle outwards. Light runs along
/// them.
final Path _seams = outline(
  'M203 140L346 41M203 140L60 41M203 140L346 239M203 140L60 239',
);

final List<ui.PathMetric> _seamLines = _seams.computeMetrics().toList();

final Path _crown = outline('M6 50L0 10l19 16L36 0l17 26 19-16-6 40z');

/// Where the percentage of each area is written.
const Map<Area, Offset> _labelSpots = {
  Area.logic: Offset(318, 146),
  Area.calculation: Offset(88, 146),
  Area.memory: Offset(203, 72),
  Area.visual: Offset(203, 212),
};

/// How bright each area is for the [scores] of one test. The crowned area gets
/// its full colour.
Map<Area, double> lightOf(Map<Area, num> scores, Area? crown) => {
  for (final area in Area.values)
    area: area == crown ? 1 : 0.5 + 0.4 * scores[area]! / 100,
};

/// Draws a still brain with its crown onto a picture.
void paintBrain(
  Canvas canvas,
  double width, {
  required Map<Area, double> light,
  required Map<Area, int> percents,
  required Area? crown,
}) {
  final size = Size(width, width * _view.height / _view.width);
  for (final painter in <CustomPainter>[
    _GlowPainter(light, seconds: const AlwaysStoppedAnimation(0)),
    _BrainPainter(
      light: light,
      leader: crown,
      shaders: null,
      seconds: const AlwaysStoppedAnimation(0),
      moving: false,
      flashes: const {},
      touch: () => null,
    ),
    _LabelPainter(
      light: light,
      percents: percents,
      leader: crown,
      crownDrop: 1,
      flashes: const {},
    ),
    if (crown != null) _CrownPainter(crown, 1),
  ]) {
    canvas.save();
    painter.paint(canvas, size);
    canvas.restore();
  }
}

/// How bright each area is, as something that can glide.
@immutable
class _Light {
  const new(this.areas);

  final Map<Area, double> areas;

  static final _dark = _Light({for (final area in Area.values) area: 0});

  @override
  bool operator ==(Object other) =>
      other is _Light && mapEquals(other.areas, areas);

  @override
  int get hashCode => Object.hashAll(areas.values);
}

class _LightTween extends Tween<_Light> {
  new({super.begin, super.end});

  @override
  _Light lerp(double t) => _Light({
    for (final area in Area.values)
      area: ui.lerpDouble(begin!.areas[area], end!.areas[area], t)!,
  });
}

/// Builds a brain whose light fills up when it appears, and glides to the new
/// [light] whenever it changes.
class LightGlide extends ConsumerWidget {
  const new({
    required this.light,
    required this.builder,
    this.wait = 0.25,
    super.key,
  });

  final Map<Area, double> light;

  /// The part of the time before the light moves, from 0 to 1. The page can
  /// come in first.
  final double wait;
  final Widget Function(BuildContext context, Map<Area, double> light) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      TweenAnimationBuilder<_Light>(
        tween: _LightTween(begin: _Light._dark, end: _Light(light)),
        duration: lessMotionOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 1300),
        curve: Interval(wait, 1, curve: Curves.easeInOutCubic),
        builder: (context, light, _) => builder(context, light.areas),
      );
}

/// The brain, lit area by area.
class BrainView extends ConsumerStatefulWidget {
  const new({
    required this.light,
    required this.label,
    this.percents,
    this.leader,
    this.crownDrop,
    this.flashes = const {},
    this.lessMotion = false,
    super.key,
  });

  /// The part of the crown's drop when it lands. The rest is the bounce.
  static const double crownLandsAt = 0.4;

  /// How bright each area is, from 0 for grey to 1 for its full colour.
  final Map<Area, double> light;

  /// What a screen reader says.
  final String label;

  /// Percentages written on the areas, or null for none.
  final Map<Area, int>? percents;

  /// The strongest area, which pulses.
  final Area? leader;

  /// How far the crown has dropped onto [leader], from 0 to 1. Null hides it.
  final double? crownDrop;

  /// Areas that flash white, from 0 to 1.
  final Map<Area, double> flashes;

  final bool lessMotion;

  /// Where the middle of the crown lands on a brain of this [size].
  static Offset crownSpot(Area leader, Size size) =>
      (_labelSpots[leader]! + const Offset(0, -54) - _view.topLeft) *
      (size.width / _view.width);

  @override
  ConsumerState<BrainView> createState() => _BrainViewState();
}

/// A finger on the brain, in drawing units and seconds.
typedef _Touch = ({Offset spot, double at});

class _BrainViewState extends ConsumerState<BrainView>
    with SingleTickerProviderStateMixin {
  /// Every wave in the shader repeats after this many seconds.
  static const double _loopSeconds = 40 * pi;

  /// Frames ignored at the start, while the screen is still opening.
  static const _warmUpFrames = 30;
  static const _testFrames = 120;

  /// Later than this misses 60 frames a second.
  static const _late = Duration(milliseconds: 25);

  final ValueNotifier<double> _seconds = ValueNotifier(0);
  late final Ticker _ticker = createTicker(
    (elapsed) => _seconds.value = elapsed.inMicroseconds / 1e6 % _loopSeconds,
  );
  late final Map<Area, ui.FragmentShader>? _shaders;
  late final FrameWatch _watch = ref.read(frameWatchProvider);
  _Touch? _touch;
  int _framesToSkip = 0;
  bool _isJudged = false;
  bool _watching = false;

  @override
  void initState() {
    super.initState();
    final program = ref.read(brainShaderProvider);
    _shaders = program == null
        ? null
        : {for (final area in Area.values) area: program.fragmentShader()};
  }

  void _setMoving({required bool moving}) {
    if (moving == _ticker.isActive) return;
    if (moving) {
      _ticker.start();
      _framesToSkip = _warmUpFrames;
      _isJudged = false;
    } else {
      _ticker.stop();
    }
    _watchFrames(on: moving);
  }

  void _watchFrames({required bool on}) {
    if (on == _watching) return;
    _watching = on;
    if (on) {
      SchedulerBinding.instance.addTimingsCallback(_judgeFrames);
    } else {
      SchedulerBinding.instance.removeTimingsCallback(_judgeFrames);
    }
  }

  /// Stops the light for good when one frame in four misses 60 a second.
  void _judgeFrames(List<ui.FrameTiming> frames) {
    if (_ticker.muted) return _watch.pause();
    if (_framesToSkip > 0) {
      _framesToSkip -= frames.length;
      return _watch.restart();
    }
    _watch.add(frames);
    if (_isJudged || _watch.count < _testFrames) return;
    _isJudged = true;
    if (_watch.lateShare(_late) > 0.25) {
      ref.read(brainMayMoveProvider.notifier).stop();
    }
  }

  void _poke(PointerDownEvent finger) {
    if (!_ticker.isActive) return;
    final size = context.size!;
    _touch = (
      spot: finger.localPosition * (_view.width / size.width) + _view.topLeft,
      at: _seconds.value,
    );
  }

  /// The place of the last touch and how many seconds ago it was, or null when
  /// it no longer shows.
  (Offset, double)? _recentTouch() {
    final touch = _touch;
    if (touch == null) return null;
    final age = (_seconds.value - touch.at) % _loopSeconds;
    if (age < 2.5) return (touch.spot, age);
    _touch = null;
    return null;
  }

  @override
  void dispose() {
    _watchFrames(on: false);
    _ticker.dispose();
    _seconds.dispose();
    for (final shader in _shaders?.values ?? const <ui.FragmentShader>[]) {
      shader.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _setMoving(
      moving:
          _shaders != null &&
          !widget.lessMotion &&
          ref.watch(brainMayMoveProvider),
    );
    final percents = widget.percents;
    final drop = widget.crownDrop;
    final moving = _ticker.isActive;
    // The brain gives way as the crown lands on it.
    final dent = drop == null ? 0.0 : _bounceAt(drop);
    return Semantics(
      image: true,
      label: widget.label,
      child: ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: _view.width / _view.height,
          child: Listener(
            onPointerDown: _poke,
            child: Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.diagonal3Values(
                1 + 0.05 * dent,
                1 - 0.09 * dent,
                1,
              ),
              child: Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.none,
                children: [
                  RepaintBoundary(
                    child: CustomPaint(
                      painter: _GlowPainter(
                        widget.light,
                        seconds: _seconds,
                        moving: moving,
                      ),
                    ),
                  ),
                  RepaintBoundary(
                    child: CustomPaint(
                      painter: _BrainPainter(
                        light: widget.light,
                        leader: widget.leader,
                        shaders: _shaders,
                        seconds: _seconds,
                        moving: moving,
                        flashes: widget.flashes,
                        touch: _recentTouch,
                        ground: Theme.of(context).colorScheme.surface,
                      ),
                    ),
                  ),
                  if (percents != null)
                    CustomPaint(
                      painter: _LabelPainter(
                        light: widget.light,
                        percents: percents,
                        leader: widget.leader,
                        crownDrop: drop,
                        flashes: widget.flashes,
                      ),
                    ),
                  if (widget.leader case final leader? when drop != null)
                    CustomPaint(painter: _CrownPainter(leader, drop)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How far something is pressed together by the landing of the crown. It
/// swings around 0 and ends there.
double _bounceAt(double drop) {
  const landing = BrainView.crownLandsAt;
  if (drop <= landing || drop >= 1) return 0;
  final t = (drop - landing) / (1 - landing);
  return exp(-5 * t) * cos(15 * t) * (1 - t);
}

/// Maps the drawing plane onto the widget.
void _enterView(Canvas canvas, Size size) => canvas
  ..scale(size.width / _view.width)
  ..translate(-_view.left, -_view.top);

/// A slow breath, from -1 for out to 1 for in.
double _breathAt(double seconds) => sin(1.5 * seconds);

/// Makes the drawing [scale] times as large around the middle of the brain.
void _swell(Canvas canvas, double scale) => canvas
  ..translate(_view.center.dx, _view.center.dy)
  ..scale(scale)
  ..translate(-_view.center.dx, -_view.center.dy);

Color _colourOf(Area area, double light) =>
    Color.lerp(Palette.unlit, area.colour, light)!;

/// A soft glow behind the brain, which grows and shrinks as it breathes.
class _GlowPainter extends CustomPainter {
  new(this.light, {required this.seconds, this.moving = false})
    : super(repaint: moving ? seconds : null);

  final Map<Area, double> light;
  final ValueListenable<double> seconds;
  final bool moving;

  @override
  void paint(Canvas canvas, Size size) {
    _enterView(canvas, size);
    final breath = moving ? _breathAt(seconds.value) : 0.0;
    final radius = 124 + 10 * breath;
    for (final area in Area.values) {
      final strength = light[area]!;
      if (strength <= 0) continue;
      final spot = _labelSpots[area]!;
      final alpha = 0.32 * strength * strength * (1 + 0.22 * breath);
      canvas.drawCircle(
        spot,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(
            spot,
            radius,
            [
              area.colour.withValues(alpha: alpha),
              area.colour.withValues(alpha: 0),
            ],
            const [0.35, 1],
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_GlowPainter old) =>
      old.moving != moving || !mapEquals(old.light, light);
}

class _BrainPainter extends CustomPainter {
  new({
    required this.light,
    required this.leader,
    required this.shaders,
    required this.seconds,
    required this.moving,
    required this.flashes,
    required this.touch,
    this.ground = Palette.background,
  }) : super(repaint: moving ? seconds : null);

  final Map<Area, double> light;
  final Area? leader;
  final Map<Area, ui.FragmentShader>? shaders;
  final ValueListenable<double> seconds;
  final bool moving;
  final Map<Area, double> flashes;
  final (Offset, double)? Function() touch;

  /// What shows between the areas.
  final Color ground;

  /// Light along the top left edge and shade along the bottom right one.
  static final Paint _edge = Paint()
    ..style = PaintingStyle.stroke
    ..shader = ui.Gradient.linear(
      const Offset(110, 40),
      const Offset(320, 250),
      const [Color(0x14FFFFFF), Color(0x04FFFFFF), Color(0x12000000)],
      const [0, 0.5, 1],
    );

  @override
  void paint(Canvas canvas, Size size) {
    _enterView(canvas, size);
    if (moving) {
      final age = touch()?.$2;
      final wobble = age == null ? 0 : exp(-4 * age) * sin(16 * age);
      _swell(canvas, 1 + 0.012 * _breathAt(seconds.value) - 0.045 * wobble);
    }
    canvas
      ..drawPath(brainStem, Paint()..color = Palette.unlit)
      ..clipPath(brainOutline);
    for (final MapEntry(key: area, value: region) in _regions.entries) {
      canvas.drawPath(region, _paintFor(area));
    }
    // Thin layers on top of each other look like one soft edge.
    for (final width in const [30.0, 23.0, 16.0, 10.0, 5.0]) {
      canvas.drawPath(brainOutline, _edge..strokeWidth = width);
    }
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8
      ..color = ground;
    for (final region in _regions.values) {
      canvas.drawPath(region, line);
    }
    canvas.drawPath(
      brainFolds,
      line
        ..strokeWidth = 6
        ..color = Palette.ink.withValues(alpha: 0.26),
    );
    if (moving) _paintSparks(canvas);
  }

  /// Sparks of light that run along the lines between the areas. A dark brain
  /// has faint ones.
  void _paintSparks(Canvas canvas) {
    final mean =
        light.values.reduce((sum, one) => sum + one) / Area.values.length;
    final strength = min(1, mean * mean * 2.2).toDouble();
    if (strength < 0.02) return;
    for (final (i, line) in _seamLines.indexed) {
      _paintSpark(canvas, line, i * 0.37, strength);
    }
  }

  /// One spark on [line], on its way for half of the time. [offset] keeps it
  /// from moving together with the others.
  void _paintSpark(
    Canvas canvas,
    ui.PathMetric line,
    double offset,
    double strength,
  ) {
    // A whole number of turns, so that it goes on smoothly when the time
    // starts again.
    const turns = 50 / _BrainViewState._loopSeconds;
    final way = (seconds.value * turns + offset) % 1 / 0.5;
    if (way >= 1) return;
    const tail = 64.0;
    const parts = 8;
    final head = Curves.easeInOutSine.transform(way) * (line.length + tail);
    Color shine(double alpha) =>
        const Color(0xFFFFFFFF).withValues(alpha: alpha * strength);
    final paint = Paint()..style = PaintingStyle.stroke;
    for (var part = 1; part <= parts; part++) {
      final end = head - tail * (parts - part) / parts;
      final start = end - tail / parts;
      if (end <= 0 || start >= line.length) continue;
      final near = part / parts;
      canvas.drawPath(
        line.extractPath(start, end),
        paint
          ..strokeWidth = 1 + 3 * near
          ..color = shine(0.9 * near * near),
      );
    }
    final tip = head < line.length ? line.getTangentForOffset(head) : null;
    if (tip == null) return;
    canvas
      ..drawCircle(
        tip.position,
        13,
        Paint()
          ..shader = ui.Gradient.radial(tip.position, 13, [
            shine(0.5),
            shine(0),
          ]),
      )
      ..drawCircle(tip.position, 2.6, Paint()..color = shine(1));
  }

  Paint _paintFor(Area area) {
    final strength = light[area]!;
    final colour = _colourOf(area, strength);
    final flash = flashes[area] ?? 0;
    final shader = shaders?[area];
    if (shader == null || !moving) {
      return Paint()
        ..color = Color.lerp(colour, const Color(0xFFFFFFFF), 0.6 * flash)!;
    }
    final beat = area == leader
        ? 0.3 * pow(max(0, sin(pi * seconds.value)), 3)
        : 0;
    final (finger, age) = touch() ?? (Offset.zero, 99.0);
    shader
      ..setFloat(0, seconds.value)
      ..setFloat(1, 0.2 + 0.8 * strength)
      ..setFloat(2, max(flash, beat).toDouble())
      ..setFloat(3, colour.r)
      ..setFloat(4, colour.g)
      ..setFloat(5, colour.b)
      ..setFloat(6, 1)
      ..setFloat(7, finger.dx)
      ..setFloat(8, finger.dy)
      ..setFloat(9, age);
    return Paint()..shader = shader;
  }

  @override
  bool shouldRepaint(_BrainPainter old) =>
      old.moving != moving ||
      old.ground != ground ||
      old.leader != leader ||
      !mapEquals(old.light, light) ||
      !mapEquals(old.flashes, flashes);
}

class _LabelPainter extends CustomPainter {
  const new({
    required this.light,
    required this.percents,
    required this.leader,
    required this.crownDrop,
    required this.flashes,
  });

  final Map<Area, double> light;
  final Map<Area, int> percents;
  final Area? leader;

  /// The leader's number grows as the crown lands.
  final double? crownDrop;
  final Map<Area, double> flashes;

  static const double _size = 23;
  static const double _leaderSize = 30;

  double _sizeOf(Area area) {
    final jump = 1 + 0.35 * (flashes[area] ?? 0);
    if (area != leader) return _size * jump;
    const landing = BrainView.crownLandsAt;
    final landed = (((crownDrop ?? 1) - landing) / (1 - landing)).clamp(0, 1);
    final grown = const Springy(11).transform(landed.toDouble());
    return (_size + (_leaderSize - _size) * grown) * jump;
  }

  @override
  void paint(Canvas canvas, Size size) {
    _enterView(canvas, size);
    for (final MapEntry(key: area, value: percent) in percents.entries) {
      final text = TextPainter(
        text: TextSpan(
          text: '$percent%',
          style: const TextStyle(
            fontFamily: 'Lexend',
            fontWeight: FontWeight.w700,
            fontSize: _leaderSize,
            color: Palette.ink,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final spot = _labelSpots[area]!;
      canvas
        ..save()
        ..translate(spot.dx, spot.dy)
        // Letters of one size, made smaller, grow without jumping.
        ..scale(_sizeOf(area) / _leaderSize);
      final pill = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: text.width + 26,
          height: text.height + 4,
        ),
        const Radius.circular(40),
      );
      canvas
        ..drawRRect(pill, Paint()..color = Palette.paper)
        ..drawRRect(
          pill,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = Palette.ink,
        );
      text
        ..paint(canvas, -text.size.center(Offset.zero))
        ..dispose();
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_LabelPainter old) =>
      old.leader != leader ||
      old.crownDrop != crownDrop ||
      !mapEquals(old.percents, percents) ||
      !mapEquals(old.light, light) ||
      !mapEquals(old.flashes, flashes);
}

/// The crown falls, squashes as it lands, and swings back into shape.
class _CrownPainter extends CustomPainter {
  const new(this.leader, this.drop);

  final Area leader;

  /// From 0, above the brain and invisible, to 1, in place.
  final double drop;

  /// The middle of the crown's lower edge, in its own units.
  static const _foot = Offset(36, 50);
  static const double _height = 190;

  @override
  void paint(Canvas canvas, Size size) {
    if (drop <= 0) return;
    _enterView(canvas, size);
    final fall = min(1, drop / BrainView.crownLandsAt).toDouble();
    final height = _height * (1 - fall * fall);
    final squash = _bounceAt(drop);
    final opacity = min(1, fall * 4).toDouble();
    final spot = _labelSpots[leader]!;
    canvas
      ..translate(spot.dx, spot.dy - 28 - height)
      ..rotate(-0.5 * (1 - fall))
      ..scale(1 + 0.34 * squash, 1 - 0.42 * squash)
      ..translate(-_foot.dx, -_foot.dy)
      ..drawPath(
        _crown,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeJoin = StrokeJoin.round
          ..color = Palette.ink.withValues(alpha: opacity),
      )
      ..drawPath(
        _crown,
        Paint()..color = const Color(0xFFFFD75E).withValues(alpha: opacity),
      );
  }

  @override
  bool shouldRepaint(_CrownPainter old) =>
      old.leader != leader || old.drop != drop;
}
