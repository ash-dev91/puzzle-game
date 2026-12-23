import 'dart:math';
import 'dart:ui' as ui;

import 'package:brain_crown/drawing/outline.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// How the coach feels.
enum Mood {
  /// Looks at the player and waits.
  calm,

  /// Laughs and waves the pointer.
  happy,

  /// Tilts its head and frowns a little.
  sorry,
}

/// Professor Owl, who explains the game and comments on the results. The owl
/// blinks and breathes, and stands still when less motion is on.
class Coach extends StatefulWidget {
  const new({this.mood = Mood.calm, super.key});

  final Mood mood;

  /// The width of the picture for each unit of its height.
  static double get aspectRatio => _view.width / _view.height;

  @override
  State<Coach> createState() => _CoachState();
}

/// The owl in the middle of a page. It stays away when the text is large
/// or the screen is short, and leaves the room to the words.
class CoachSpot extends StatelessWidget {
  const new({this.mood = Mood.calm, super.key});

  final Mood mood;

  /// Whether the words need all the room.
  static bool isTight(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(10) > 13 ||
      MediaQuery.sizeOf(context).height < 600;

  @override
  Widget build(BuildContext context) {
    if (isTight(context)) return const SizedBox.shrink();
    return Center(
      child: SizedBox(width: 190, child: Coach(mood: mood)),
    );
  }
}

class _CoachState extends State<Coach> with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _seconds = ValueNotifier(0);
  late final Ticker _ticker = createTicker(
    (time) => _seconds.value = time.inMicroseconds / 1e6,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (lessMotionOf(context)) {
      _ticker.stop();
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AspectRatio(
      aspectRatio: Coach.aspectRatio,
      child: RepaintBoundary(
        child: CustomPaint(painter: _CoachPainter(_seconds, widget.mood)),
      ),
    ),
  );
}

/// The drawing plane. The pointer needs room on the left.
const _view = Rect.fromLTRB(-34, 0, 230, 316);

const _ink = Color(0xFF14244A);
const _bark = Color(0xFF4A2C1A);
const _gold = Color(0xFFEDB944);
const _deepGold = Color(0xFF9A6D12);
const _navy = [Color(0xFF4468AE), Color(0xFF2B4A88), Color(0xFF1A2E5C)];
const _feather = [Color(0xFFB98458), Color(0xFF8E5C3A), Color(0xFF5F3A24)];

final Path _feet = outline(
  'M92 290c-4 8-14 10-18 14h38c2-6 0-10-2-14zM136 290c-2 6-2 10 0 14h38 '
  'c-6-4-14-6-18-14z',
);
final Path _gown = outline(
  'M64 176C44 206 38 256 44 290C70 302 172 302 200 290C206 250 200 206 178 '
  '176Z',
);
final Path _chest = outline(
  'M92 170C94 214 106 246 121 262C136 246 148 214 150 170Z',
);
final Path _down = outline(
  'M106 198q7 8 15 0q8 8 15 0M108 214q6 8 13 0q7 8 13 0M113 230q4 7 8 0 '
  'q5 7 9 0',
);
final Path _collar = outline(
  'M90 168C90 214 104 246 121 264L112 292M152 168C152 214 138 246 121 264',
);
final Path _farSleeve = outline(
  'M174 184C204 198 214 236 200 262C186 262 172 250 168 230Z',
);
final Path _farWing = outline('M190 236c8 2 12 10 8 18-8 2-16-2-18-8z');
final Path _sleeve = outline(
  'M70 184C48 188 20 200 8 218C16 238 40 244 62 236Z',
);
final Path _wing = outline(
  'M12 206c10-6 22-4 28 4 4 8 0 18-8 20-12 2-22-4-24-12 0-6 2-10 4-12z',
);
final Path _tufts = outline(
  'M48 82L34 52C52 56 66 62 74 74ZM194 82L208 52C190 56 176 62 168 74Z',
);
final Path _head = outline(
  'M121 58C70 58 44 90 46 128C48 166 82 186 121 186C160 186 194 166 196 128 '
  'C198 90 172 58 121 58Z',
);
final Path _face = outline(
  'M121 112C112 86 62 86 58 126C56 158 96 176 121 172C146 176 186 158 184 '
  '126C180 86 130 86 121 112Z',
);
final Path _brows = outline(
  'M112 100C100 84 78 82 62 98C78 94 94 98 108 110ZM130 100C142 84 164 82 '
  '180 98C164 94 148 98 134 110Z',
);
final Path _beak = outline(
  'M121 136C113 138 108 144 109 150C113 158 118 164 121 168C124 164 129 158 '
  '133 150C134 144 129 138 121 136Z',
);
final Path _capBand = outline(
  'M62 84C62 62 82 50 121 50C160 50 180 62 180 84C160 74 82 74 62 84Z',
);
final Path _capTop = outline('M121 6L222 40L121 72L20 40Z');
final Path _tassel = outline('M198 82h12l4 26q-10 5-20 0z');

class _CoachPainter extends CustomPainter {
  new(this.seconds, this.mood) : super(repaint: seconds);

  final ValueNotifier<double> seconds;
  final Mood mood;

  static Paint _line(Color colour, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = colour;

  /// Fills [path] with [colours] from the top left, inside an edge.
  static void _fill(
    Canvas canvas,
    Path path,
    List<Color> colours, {
    Color edge = _ink,
    double width = 3,
  }) {
    final box = path.getBounds();
    canvas
      ..drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(
            box.topLeft,
            box.bottomRight,
            colours,
            const [0, 0.55, 1],
          ),
      )
      ..drawPath(path, _line(edge, width));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final now = seconds.value;
    canvas
      ..scale(size.width / _view.width)
      ..translate(-_view.left, -_view.top)
      ..drawOval(
        Rect.fromCenter(center: const Offset(122, 304), width: 172, height: 20),
        Paint()..color = const Color(0x381F2B2B),
      );
    _paintBody(canvas);
    _paintArm(canvas, now);
    canvas
      ..save()
      ..translate(121, 180 + 0.9 * sin(now * 1.9))
      ..rotate(switch (mood) {
        Mood.calm => 0.012 * sin(now * 0.9),
        Mood.happy => 0.045 * sin(now * 5),
        Mood.sorry => 0.1,
      })
      ..translate(-121, -180);
    _paintHead(canvas, now);
    canvas.restore();
  }

  void _paintBody(Canvas canvas) {
    canvas
      ..drawPath(_feet, Paint()..color = const Color(0xFFE9962E))
      ..drawPath(_feet, _line(const Color(0xFFA8611A), 2));
    _fill(canvas, _gown, _navy);
    canvas
      ..drawPath(_chest, Paint()..color = const Color(0xFFF4E2C0))
      ..drawPath(_down, _line(const Color(0xFFC49A68), 3))
      ..drawPath(_collar, _line(const Color(0xFFF0C04E), 5));
    _fill(canvas, _farSleeve, _navy);
    // A red book under the wing.
    final book = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-25, -20, 50, 40),
      const Radius.circular(4),
    );
    canvas
      ..save()
      ..translate(171, 242)
      ..rotate(-0.157)
      ..drawRRect(book, Paint()..color = const Color(0xFFC9503F))
      ..drawRRect(book, _line(const Color(0xFF7C2A20), 2.5))
      ..drawLine(
        const Offset(-21, 13),
        const Offset(23, 13),
        _line(const Color(0xFFFFF3DC), 5)..strokeCap = StrokeCap.butt,
      )
      ..drawLine(
        const Offset(-13, -9),
        const Offset(13, -9),
        _line(const Color(0xFFF8D27A), 4),
      )
      ..restore();
    _fill(canvas, _farWing, _feather, edge: _bark, width: 2);
  }

  /// The wing that holds the pointer.
  void _paintArm(Canvas canvas, double now) {
    final wave = switch (mood) {
      Mood.calm => 0.025 * sin(now * 1.3),
      Mood.happy => 0.14 * sin(now * 7),
      Mood.sorry => -0.2,
    };
    const tip = Offset(-50, -130);
    canvas
      ..save()
      ..translate(24, 222)
      ..rotate(wave)
      ..drawLine(const Offset(20, 14), tip, _line(const Color(0xFF6E4526), 7))
      ..drawLine(const Offset(20, 14), tip, _line(const Color(0xFFD9A566), 3.5))
      ..drawCircle(tip, 5, Paint()..color = const Color(0xFFFFF8E6))
      ..drawCircle(tip, 5, _line(const Color(0xFF6E4526), 2))
      ..restore();
    _fill(canvas, _sleeve, _navy);
    _fill(canvas, _wing, _feather, edge: _bark, width: 2.5);
    canvas
      ..drawLine(const Offset(18, 212), const Offset(34, 216), _line(_bark, 2))
      ..drawLine(const Offset(17, 220), const Offset(32, 223), _line(_bark, 2));
  }

  void _paintHead(Canvas canvas, double now) {
    _fill(canvas, _tufts, _feather, edge: _bark, width: 2.5);
    _fill(canvas, _head, _feather, edge: _bark);
    canvas.drawPath(
      _face,
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(115, 118),
          88,
          const [Color(0xFFFFF8E6), Color(0xFFF2DDB8), Color(0xFFD3AC7B)],
          const [0, 0.7, 1],
        ),
    );
    for (final x in const [91.0, 151.0]) {
      _paintEye(canvas, Offset(x, 128), now);
    }
    final rim = _line(const Color(0xFFC98F1F), 4.5);
    canvas
      ..drawPath(outline('M116 126q5-5 10 0M66 124l-16-6M176 124l16-6'), rim)
      ..drawPath(_brows, Paint()..color = const Color(0xFFFFFBEF))
      ..drawPath(_brows, _line(const Color(0xFFA98B63), 2))
      ..drawPath(_beak, Paint()..color = const Color(0xFFF0A034))
      ..drawPath(_beak, _line(const Color(0xFF9A5A14), 2.5));
    _paintCap(canvas, now);
  }

  /// How far the eyes are closed, from 0 to 1. They blink every few seconds.
  static double _blinkAt(double now) {
    final since = (now + 1.2) % 3.7;
    return since < 0.16 ? sin(since / 0.16 * pi) : 0;
  }

  void _paintEye(Canvas canvas, Offset middle, double now) {
    const radius = 24.0;
    final ball = Rect.fromCircle(center: middle, radius: radius);
    canvas
      ..drawOval(ball, Paint()..color = const Color(0xFFFFFDF4))
      ..save()
      ..clipPath(Path()..addOval(ball));
    if (mood == Mood.happy) {
      // Eyes that laugh.
      canvas.drawPath(
        Path()
          ..moveTo(middle.dx - 12, middle.dy + 5)
          ..quadraticBezierTo(
            middle.dx,
            middle.dy - 15,
            middle.dx + 12,
            middle.dy + 5,
          ),
        _line(const Color(0xFF1D1410), 6),
      );
    } else {
      final pupil =
          middle +
          (mood == Mood.sorry
              ? const Offset(-1, 5)
              : Offset(-2.5 + 1.5 * sin(now * 0.7), 1));
      canvas
        ..drawCircle(pupil, 14.5, Paint()..color = const Color(0xFFF0A93A))
        ..drawCircle(pupil, 9, Paint()..color = const Color(0xFF1D1410))
        ..drawCircle(
          pupil + const Offset(-4, -5),
          4,
          Paint()..color = Colors.white,
        )
        ..drawCircle(
          pupil + const Offset(4, 5),
          2,
          Paint()..color = Colors.white,
        )
        // The lid comes down over the eye.
        ..drawRect(
          Rect.fromLTWH(
            ball.left,
            ball.top,
            ball.width,
            ball.height * _blinkAt(now),
          ),
          Paint()..color = const Color(0xFFD9B187),
        );
    }
    canvas
      ..restore()
      ..drawOval(ball, _line(const Color(0xFFC98F1F), 4.5));
  }

  void _paintCap(Canvas canvas, double now) {
    _fill(canvas, _capBand, const [
      Color(0xFF2B4A88),
      Color(0xFF1F356A),
      Color(0xFF1A2E5C),
    ]);
    canvas
      ..save()
      ..translate(0, 6)
      ..drawPath(_capTop, Paint()..color = _ink)
      ..drawPath(_capTop, _line(_ink, 4))
      ..restore();
    _fill(canvas, _capTop, const [
      Color(0xFF5478BE),
      Color(0xFF3A599A),
      Color(0xFF22396E),
    ]);
    canvas
      ..drawPath(
        outline('M34 40L121 12L200 39'),
        _line(const Color(0xCC8FAAE0), 2.5),
      )
      ..drawPath(outline('M121 38C150 34 186 38 200 46'), _line(_gold, 4))
      ..drawOval(
        Rect.fromCenter(center: const Offset(121, 38), width: 16, height: 9),
        Paint()..color = _gold,
      )
      ..save()
      ..translate(200, 46)
      ..rotate(0.08 * sin(now * 1.9 + 0.6))
      ..translate(-200, -46)
      ..drawPath(outline('M200 46C206 56 204 72 204 82'), _line(_gold, 4))
      ..drawPath(_tassel, Paint()..color = _gold)
      ..drawPath(_tassel, _line(_deepGold, 2))
      ..drawPath(
        outline('M201 90l-1 17M205 90v18M209 90l1 17'),
        _line(_deepGold, 1.3),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_CoachPainter old) => old.mood != mood;
}
