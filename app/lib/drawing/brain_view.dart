import 'dart:math';
import 'dart:ui' as ui;

import 'package:brain_crown/drawing/outline.dart';
import 'package:brain_crown/theme.dart';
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

final Path _outline = outline(
  'M70 200C30 190 25 140 60 125C50 80 95 50 130 62C150 25 215 20 235 45 '
  'C275 25 330 50 335 90C380 105 388 165 354 190C356 230 312 250 282 235 '
  'C260 262 215 262 195 240C165 262 120 255 112 228C90 232 72 220 70 200Z',
);

final Path _stem = outline('M212 235c4 20 0 30-6 38h40c-4-14 2-28 6-44z');

final Map<Area, Path> _regions = {
  Area.logic: outline(
    'M0 0H190C170 50 200 90 165 150C130 150 100 165 40 195H0Z',
  ),
  Area.calculation: outline(
    'M190 0H320C300 60 310 110 285 165C250 165 210 150 165 150 '
    'C200 90 170 50 190 0Z',
  ),
  Area.memory: outline(
    'M40 195C100 165 130 150 165 150C210 150 250 165 285 165 '
    'C270 200 300 240 290 320H0V195Z',
  ),
  Area.visual: outline(
    'M320 0H420V320H290C300 240 270 200 285 165C310 110 300 60 320 0Z',
  ),
};

final Path _folds = outline(
  'M128 78c18-6 32 6 22 20M70 160c8 10 22 8 26-2M212 58c-6 14 8 24 22 16 '
  'M268 62c16 0 22 14 10 22M318 104c16 2 22 14 14 24M350 172c6 12-2 22-14 22 '
  'M100 200c8 14 24 12 30 2M246 186c8 12 22 10 28 2',
);

final Path _crown = outline('M6 50L0 10l19 16L36 0l17 26 19-16-6 40z');

/// Where the percentage of each area is written.
const Map<Area, Offset> _labelSpots = {
  Area.logic: Offset(110, 128),
  Area.calculation: Offset(238, 104),
  Area.memory: Offset(202, 206),
  Area.visual: Offset(332, 150),
};

/// How bright each area is for the [scores] of one test. The crowned area gets
/// its full colour.
Map<Area, double> lightOf(Map<Area, num> scores, Area? crown) => {
  for (final area in Area.values)
    area: area == crown ? 1 : 0.3 + 0.6 * scores[area]! / 100,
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
    _GlowPainter(light),
    _BrainPainter(
      light: light,
      leader: crown,
      shaders: null,
      seconds: const AlwaysStoppedAnimation(0),
      moving: false,
    ),
    _LabelPainter(light: light, percents: percents, leader: crown),
    if (crown != null) _CrownPainter(crown, 1),
  ]) {
    canvas.save();
    painter.paint(canvas, size);
    canvas.restore();
  }
}

/// The brain, lit area by area.
class BrainView extends ConsumerStatefulWidget {
  const new({
    required this.light,
    required this.label,
    this.percents,
    this.leader,
    this.crownDrop,
    this.lessMotion = false,
    super.key,
  });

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

  final bool lessMotion;

  @override
  ConsumerState<BrainView> createState() => _BrainViewState();
}

class _BrainViewState extends ConsumerState<BrainView>
    with SingleTickerProviderStateMixin {
  /// Every wave in the shader repeats after this many seconds.
  static const double _loopSeconds = 40 * pi;

  /// Frames ignored at the start, while the screen is still opening.
  static const _warmUpFrames = 30;
  static const _testFrames = 120;
  static const _frameBudget = Duration(microseconds: 16700);

  final ValueNotifier<double> _seconds = ValueNotifier(0);
  late final Ticker _ticker = createTicker(
    (elapsed) => _seconds.value = elapsed.inMicroseconds / 1e6 % _loopSeconds,
  );
  late final Map<Area, ui.FragmentShader>? _shaders;
  int _framesSeen = 0;
  int _slowFrames = 0;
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
      _framesSeen = 0;
      _slowFrames = 0;
      _watchFrames(on: true);
    } else {
      _ticker.stop();
      _watchFrames(on: false);
    }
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
    if (_ticker.muted) return;
    for (final frame in frames) {
      if (++_framesSeen <= _warmUpFrames) continue;
      final slow =
          frame.buildDuration > _frameBudget ||
          frame.rasterDuration > _frameBudget;
      if (slow) _slowFrames++;
    }
    if (_framesSeen < _warmUpFrames + _testFrames) return;
    _watchFrames(on: false);
    if (_slowFrames * 4 > _framesSeen - _warmUpFrames) {
      ref.read(brainMayMoveProvider.notifier).stop();
    }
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
    return Semantics(
      image: true,
      label: widget.label,
      child: ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: _view.width / _view.height,
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              RepaintBoundary(
                child: CustomPaint(painter: _GlowPainter(widget.light)),
              ),
              RepaintBoundary(
                child: CustomPaint(
                  painter: _BrainPainter(
                    light: widget.light,
                    leader: widget.leader,
                    shaders: _shaders,
                    seconds: _seconds,
                    moving: _ticker.isActive,
                  ),
                ),
              ),
              if (percents != null)
                CustomPaint(
                  painter: _LabelPainter(
                    light: widget.light,
                    percents: percents,
                    leader: widget.leader,
                  ),
                ),
              if (widget.leader case final leader? when drop != null)
                CustomPaint(painter: _CrownPainter(leader, drop)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Maps the drawing plane onto the widget.
void _enterView(Canvas canvas, Size size) => canvas
  ..scale(size.width / _view.width)
  ..translate(-_view.left, -_view.top);

Color _colourOf(Area area, double light) =>
    Color.lerp(Palette.unlit, area.colour, light)!;

/// A soft glow behind the brain. It moves only when the light changes.
class _GlowPainter extends CustomPainter {
  const new(this.light);

  final Map<Area, double> light;

  @override
  void paint(Canvas canvas, Size size) {
    _enterView(canvas, size);
    for (final area in Area.values) {
      final strength = light[area]!;
      final spot = _labelSpots[area]!;
      canvas.drawCircle(
        spot,
        120,
        Paint()
          ..shader = ui.Gradient.radial(
            spot,
            120,
            [
              area.colour.withValues(alpha: 0.30 * strength * strength),
              area.colour.withValues(alpha: 0),
            ],
            const [0.35, 1],
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_GlowPainter old) => !mapEquals(old.light, light);
}

class _BrainPainter extends CustomPainter {
  new({
    required this.light,
    required this.leader,
    required this.shaders,
    required this.seconds,
    required this.moving,
  }) : super(repaint: moving ? seconds : null);

  final Map<Area, double> light;
  final Area? leader;
  final Map<Area, ui.FragmentShader>? shaders;
  final ValueListenable<double> seconds;
  final bool moving;

  @override
  void paint(Canvas canvas, Size size) {
    _enterView(canvas, size);
    canvas
      ..drawPath(_stem, Paint()..color = Palette.unlit)
      ..clipPath(_outline);
    for (final MapEntry(key: area, value: region) in _regions.entries) {
      canvas.drawPath(region, _paintFor(area));
    }
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8
      ..color = Palette.background;
    for (final region in _regions.values) {
      canvas.drawPath(region, line);
    }
    canvas.drawPath(
      _folds,
      line
        ..strokeWidth = 6
        ..color = Palette.background.withValues(alpha: 0.32),
    );
  }

  Paint _paintFor(Area area) {
    final strength = light[area]!;
    final colour = _colourOf(area, strength);
    final shader = shaders?[area];
    if (shader == null) return Paint()..color = colour;
    final beat = area == leader && moving
        ? pow(max(0, sin(pi * seconds.value)), 3).toDouble()
        : 0.0;
    shader
      ..setFloat(0, seconds.value)
      ..setFloat(1, 0.25 + 0.75 * strength)
      ..setFloat(2, beat)
      ..setFloat(3, colour.r)
      ..setFloat(4, colour.g)
      ..setFloat(5, colour.b)
      ..setFloat(6, 1);
    return Paint()..shader = shader;
  }

  @override
  bool shouldRepaint(_BrainPainter old) =>
      old.moving != moving ||
      old.leader != leader ||
      !mapEquals(old.light, light);
}

class _LabelPainter extends CustomPainter {
  const new({
    required this.light,
    required this.percents,
    required this.leader,
  });

  final Map<Area, double> light;
  final Map<Area, int> percents;
  final Area? leader;

  @override
  void paint(Canvas canvas, Size size) {
    _enterView(canvas, size);
    for (final MapEntry(key: area, value: percent) in percents.entries) {
      final bright = _colourOf(area, light[area]!).computeLuminance() > 0.18;
      final text = TextPainter(
        text: TextSpan(
          text: '$percent%',
          style: TextStyle(
            fontFamily: 'Lexend',
            fontWeight: FontWeight.w700,
            fontSize: area == leader ? 36 : 27,
            color: bright ? Palette.ink : Palette.text,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text
        ..paint(canvas, _labelSpots[area]! - text.size.center(Offset.zero))
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(_LabelPainter old) =>
      old.leader != leader ||
      !mapEquals(old.percents, percents) ||
      !mapEquals(old.light, light);
}

class _CrownPainter extends CustomPainter {
  const new(this.leader, this.drop);

  final Area leader;

  /// From 0, above the brain and invisible, to 1, in place.
  final double drop;

  @override
  void paint(Canvas canvas, Size size) {
    if (drop <= 0) return;
    _enterView(canvas, size);
    final opacity = min(1, drop * 3).toDouble();
    canvas
      ..translate(
        _labelSpots[leader]!.dx - 36,
        _labelSpots[leader]!.dy - 78 - 90 * (1 - drop),
      )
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
        Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: opacity),
      );
  }

  @override
  bool shouldRepaint(_CrownPainter old) =>
      old.leader != leader || old.drop != drop;
}
