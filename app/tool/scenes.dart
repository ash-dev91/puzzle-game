import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:brain_crown/drawing/brain_view.dart';
import 'package:brain_crown/drawing/coach.dart';
import 'package:brain_crown/main.dart' as game;
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Shows one part of the drawing without a break, to find the part that a
/// virtual phone can't take. Without a name it is the whole game:
///
///     adb shell setprop debug.scene coach
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final answer = await Process.run('getprop', ['debug.scene']);
  final scene = '${answer.stdout}'.trim();
  if (scene.isEmpty || scene == 'game') return await game.main();
  _blend = (await ui.FragmentProgram.fromAsset('shaders/blend.frag'))
      .fragmentShader();
  final shader = await ui.FragmentProgram.fromAsset(
    'shaders/living_brain.frag',
  );
  runApp(
    ProviderScope(
      overrides: [brainShaderProvider.overrideWithValue(shader)],
      child: MaterialApp(
        initialRoute: '/',
        home: Material(color: Palette.background, child: _sceneOf(scene)),
      ),
    ),
  );
}

late final ui.FragmentShader _blend;

Widget _sceneOf(String scene) => switch (scene) {
  'coach' => const Center(child: SizedBox(width: 190, child: Coach())),
  'brain' => Center(
    child: BrainView(
      light: {for (final area in Area.values) area: 0.8},
      label: '',
    ),
  ),
  'board' => const Ground(child: _Moving(_paintDot)),
  'linear' => const _Moving(_paintLinear),
  'radial' => const _Moving(_paintRadial),
  'blend' => const _Moving(_paintBlend),
  'paths' => const _Moving(_paintPaths),
  'clips' => const _Moving(_paintClips),
  'words' => const _Words(),
  _ => throw ArgumentError(scene),
};

class _Moving extends StatefulWidget {
  const new(this.paint);

  final void Function(Canvas canvas, Size size, double seconds) paint;

  @override
  State<_Moving> createState() => _MovingState();
}

class _MovingState extends State<_Moving> with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _seconds = ValueNotifier(0);
  late final _ticker = createTicker(
    (time) => _seconds.value = time.inMicroseconds / 1e6,
  );

  @override
  void initState() {
    super.initState();
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.infinite,
    painter: _Painter(widget.paint, _seconds),
  );
}

class _Painter extends CustomPainter {
  new(this.draw, this.seconds) : super(repaint: seconds);

  final void Function(Canvas canvas, Size size, double seconds) draw;
  final ValueNotifier<double> seconds;

  @override
  void paint(Canvas canvas, Size size) => draw(canvas, size, seconds.value);

  @override
  bool shouldRepaint(_Painter old) => true;
}

Offset _spot(Size size, int i, double seconds) => Offset(
  size.width * (0.5 + 0.35 * sin(i * 1.7 + seconds)),
  size.height * (0.5 + 0.4 * cos(i * 2.3 + 0.7 * seconds)),
);

void _paintDot(Canvas canvas, Size size, double seconds) => canvas.drawCircle(
  _spot(size, 1, seconds),
  12,
  Paint()..color = Palette.logic,
);

const _three = [Color(0xFF5478BE), Color(0xFFF7C6A0), Color(0x0022396E)];
const _stops = [0.0, 0.55, 1.0];

Path _shapeAt(Offset at) => Path()
  ..moveTo(at.dx, at.dy)
  ..cubicTo(at.dx + 60, at.dy - 40, at.dx + 80, at.dy + 60, at.dx, at.dy + 70)
  ..cubicTo(at.dx - 60, at.dy + 40, at.dx - 50, at.dy - 30, at.dx, at.dy)
  ..close();

void _paintLinear(Canvas canvas, Size size, double seconds) {
  for (var i = 0; i < 40; i++) {
    final at = _spot(size, i, seconds);
    canvas.drawPath(
      _shapeAt(at),
      Paint()
        ..shader = ui.Gradient.linear(
          at,
          at + const Offset(50, 70),
          _three,
          _stops,
        ),
    );
  }
}

void _paintRadial(Canvas canvas, Size size, double seconds) {
  for (var i = 0; i < 40; i++) {
    final at = _spot(size, i, seconds);
    canvas.drawCircle(
      at,
      40,
      Paint()..shader = ui.Gradient.radial(at, 40, _three, _stops),
    );
  }
}

/// The same as [_paintLinear] and [_paintRadial], with our own program.
void _paintBlend(Canvas canvas, Size size, double seconds) {
  for (var i = 0; i < 40; i++) {
    final at = _spot(size, i, seconds);
    final isRound = i.isOdd;
    final to = at + (isRound ? const Offset(40, 0) : const Offset(50, 70));
    final numbers = [
      ...[at.dx, at.dy, to.dx, to.dy, if (isRound) 1.0 else 0.0],
      ..._stops,
      for (final colour in _three) ...[colour.r, colour.g, colour.b, colour.a],
    ];
    for (final (index, number) in numbers.indexed) {
      _blend.setFloat(index, number);
    }
    final paint = Paint()..shader = _blend;
    if (isRound) {
      canvas.drawCircle(at, 40, paint);
    } else {
      canvas.drawPath(_shapeAt(at), paint);
    }
  }
}

/// As many filled and stroked curves as the professor has.
void _paintPaths(Canvas canvas, Size size, double seconds) {
  for (var i = 0; i < 40; i++) {
    final path = _shapeAt(_spot(size, i, seconds));
    canvas
      ..drawPath(path, Paint()..color = Palette.visual)
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round
          ..color = Palette.ink,
      );
  }
}

void _paintClips(Canvas canvas, Size size, double seconds) {
  for (var i = 0; i < 12; i++) {
    final ball = Rect.fromCircle(center: _spot(size, i, seconds), radius: 30);
    canvas
      ..save()
      ..clipPath(Path()..addOval(ball))
      ..drawRect(ball.translate(10, 10), Paint()..color = Palette.memory)
      ..restore();
  }
}

/// Words that change and glide, as on a page that comes in.
class _Words extends StatefulWidget {
  const new();

  @override
  State<_Words> createState() => _WordsState();
}

class _WordsState extends State<_Words> with SingleTickerProviderStateMixin {
  late final _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );

  @override
  void initState() {
    super.initState();
    _loop.repeat(reverse: true);
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _loop,
    builder: (context, _) => Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final size in const [16.0, 24.0, 34.0, 60.0])
          Transform.scale(
            scale: 0.8 + 0.4 * _loop.value,
            child: Text(
              'Brain puzzles ${(_loop.value * 1000).round()}',
              style: TextStyle(fontFamily: 'Patrick Hand', fontSize: size),
            ),
          ),
      ],
    ),
  );
}
