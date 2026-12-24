import 'dart:math';

import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/drawing/outline.dart';
import 'package:brain_crown/widgets/direction.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// How the coach feels.
enum Mood {
  /// Looks at the player and waits.
  calm,

  /// Laughs and waves the pointer.
  happy,

  /// Tilts his head and frowns a little.
  sorry,
}

/// The professor, who explains the game and comments on the results. He blinks
/// and breathes, and stands still when less motion is on.
class Coach extends StatefulWidget {
  const new({this.mood = Mood.calm, super.key});

  final Mood mood;

  /// The width of the picture for each unit of its height.
  static double get aspectRatio => _view.width / _view.height;

  @override
  State<Coach> createState() => _CoachState();
}

/// The professor in the middle of a page. He stays away when the text is large
/// or the screen is short, and leaves the room to the words.
class CoachSpot extends StatelessWidget {
  const new({this.mood = Mood.calm, super.key});

  final Mood mood;

  /// Whether the words need all the room.
  static bool isTight(BuildContext context) {
    final bars = MediaQuery.viewPaddingOf(context).vertical;
    return MediaQuery.textScalerOf(context).scale(10) > 13 ||
        MediaQuery.heightOf(context) - bars < 640;
  }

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
    // He points at the words beside him.
    child: Mirrored(
      child: AspectRatio(
        aspectRatio: Coach.aspectRatio,
        child: RepaintBoundary(
          child: CustomPaint(painter: _CoachPainter(_seconds, widget.mood)),
        ),
      ),
    ),
  );
}

/// The drawing plane. The pointer needs room on the left.
const _view = Rect.fromLTRB(-34, 0, 230, 316);

const _ink = Color(0xFF14244A);
const _hairLine = Color(0xFF15131A);
const _skinLine = Color(0xFF9A5B3C);
const _gold = Color(0xFFEDB944);
const _deepGold = Color(0xFF9A6D12);
const _navy = [Color(0xFF4468AE), Color(0xFF2B4A88), Color(0xFF1A2E5C)];
const _skin = [Color(0xFFFFDDBE), Color(0xFFF7C6A0), Color(0xFFE3A078)];
const _hair = [Color(0xFF55505E), Color(0xFF35313C), Color(0xFF211E27)];

final Path _legs = outline('M90 280h26v18h-26zM128 280h26v18h-26z');
final Path _shoes = outline(
  'M116 294C116 306 114 308 108 308H78C74 300 84 294 94 292ZM128 294C128 306 '
  '130 308 136 308H166C170 300 160 294 150 292Z',
);
final Path _gown = outline(
  'M88 172C60 178 38 250 44 290C70 302 172 302 200 290C206 250 184 178 154 '
  '172Z',
);
final Path _waistcoat = outline(
  'M90 172C94 214 106 246 121 262C136 246 148 214 152 172Z',
);
final Path _shirt = outline('M98 172L121 222L144 172Z');
final Path _bow = outline(
  'M121 200C112 190 102 190 99 192C97 200 97 208 99 214C104 216 113 212 121 '
  '204C129 212 138 216 143 214C145 208 145 200 143 192C140 190 130 190 121 '
  '200Z',
);
final Path _collar = outline(
  'M90 168C90 214 104 246 121 264L112 292M152 168C152 214 138 246 121 264',
);
final Path _farSleeve = outline(
  'M174 184C204 198 214 236 200 262C186 262 172 250 168 230Z',
);
final Path _farHand = outline(
  'M184 236C190 230 202 232 204 240C206 250 202 260 194 262C186 262 178 258 '
  '176 252C174 246 178 240 184 236Z',
);
final Path _sleeve = outline(
  'M70 184C48 188 20 200 8 218C16 238 40 244 62 236Z',
);
final Path _hand = outline(
  'M10 212C12 202 24 198 34 202C42 206 44 216 40 224C36 232 24 234 16 230C10 '
  '226 8 218 10 212Z',
);

/// Hair that stands out below the cap on both sides.
final Path _curls = outline(
  'M66 78C48 82 40 96 46 106C34 110 34 126 44 132C38 142 46 154 58 152C62 160 '
  '74 160 80 152L162 152C168 160 180 160 184 152C196 154 204 142 198 132C208 '
  '126 208 110 196 106C202 96 194 82 176 78Z',
);
final Path _ears = outline(
  'M64 116C52 112 48 124 52 134C55 143 63 145 68 140ZM178 116C190 112 194 124 '
  '190 134C187 143 179 145 174 140Z',
);
final Path _face = outline(
  'M121 66C82 66 64 90 63 122C62 158 88 184 121 184C154 184 180 158 179 122 '
  'C178 90 160 66 121 66Z',
);
final Path _cheeks = outline(
  'M66 140a11 8 0 1 0 22 0a11 8 0 1 0 -22 0ZM154 140a11 8 0 1 0 22 0a11 8 0 '
  '1 0 -22 0Z',
);
final Path _nose = outline(
  'M121 121C112 121 105 130 106 138C107 146 115 149 121 149C127 149 135 '
  '146 136 138C137 130 130 121 121 121Z',
);

/// A broad moustache with its ends curled up.
final Path _moustache = outline(
  'M121 146C112 138 98 140 88 148C80 154 70 154 66 146C64 141 68 137 72 140 '
  'C68 132 56 136 56 147C57 164 78 170 94 166C106 164 116 160 121 154C126 160 '
  '136 164 148 166C164 170 185 164 186 147C186 136 174 132 170 140C174 137 178 '
  '141 176 146C172 154 162 154 154 148C144 140 130 138 121 146Z',
);
final Path _beard = outline(
  'M104 172C110 176 132 176 138 172C140 186 130 198 121 208C112 198 102 186 '
  '104 172Z',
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
          ..shader = Blend.linear(box.topLeft, box.bottomRight, colours, const [
            0,
            0.55,
            1,
          ]),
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
      ..drawPath(_legs, Paint()..color = const Color(0xFF3B3F4D))
      ..drawPath(_legs, _line(_ink, 2.5))
      ..drawPath(_shoes, Paint()..color = const Color(0xFF6B3A22))
      ..drawPath(_shoes, _line(_hairLine, 2.5));
    _fill(canvas, _gown, _navy);
    canvas
      ..drawPath(_waistcoat, Paint()..color = const Color(0xFF2F8A6B))
      ..drawPath(_shirt, Paint()..color = const Color(0xFFFFFDF6))
      ..drawPath(_shirt, _line(const Color(0xFF1C5A45), 2));
    for (final y in const [230.0, 244.0]) {
      canvas.drawCircle(Offset(121, y), 3, Paint()..color = _gold);
    }
    canvas
      ..drawPath(_collar, _line(_deepGold, 8))
      ..drawPath(_collar, _line(const Color(0xFFF0C04E), 5))
      ..drawPath(_bow, Paint()..color = const Color(0xFFD9483B))
      ..drawPath(_bow, _line(const Color(0xFF7C2A20), 2.5));
    _fill(canvas, _farSleeve, _navy);
    // A red book under his arm.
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
    _fill(canvas, _farHand, _skin, edge: _skinLine, width: 2.5);
    canvas.drawPath(outline('M180 246h12M182 254h10'), _line(_skinLine, 2));
  }

  /// The arm that holds the pointer.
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
    _fill(canvas, _hand, _skin, edge: _skinLine, width: 2.5);
    canvas.drawPath(
      outline('M12 214q9 4 17 1M12 222q8 3 16 1M34 203q-8 3-8 10'),
      _line(_skinLine, 2),
    );
  }

  void _paintHead(Canvas canvas, double now) {
    final isHappy = mood == Mood.happy;
    _fill(canvas, _curls, _hair, edge: _hairLine);
    _fill(canvas, _ears, _skin, edge: _skinLine, width: 2.5);
    _fill(canvas, _face, _skin, edge: _skinLine);
    canvas.drawPath(_cheeks, Paint()..color = const Color(0x66F0836B));
    for (final x in const [95.0, 147.0]) {
      _paintEye(canvas, Offset(x, 119), now);
    }
    // The glasses hang together over the nose.
    canvas.drawPath(
      outline('M111 118q10-8 20 0M79 117l-14-4M163 117l14-4'),
      _line(_deepGold, 3.5),
    );
    _paintBrows(canvas);
    _fill(
      canvas,
      _nose,
      const [Color(0xFFFFD0AE), Color(0xFFF2AE86), Color(0xFFDB8E68)],
      edge: _skinLine,
      width: 2.5,
    );
    if (mood == Mood.sorry) {
      canvas.drawPath(outline('M110 171q11-7 22 0'), _line(_skinLine, 4));
    } else {
      _paintMouth(canvas, isOpen: isHappy);
    }
    _fill(canvas, _beard, _hair, edge: _hairLine, width: 2.5);
    canvas
      ..save()
      ..translate(121, 150)
      ..scale(1, mood == Mood.sorry ? 0.92 : 1)
      ..translate(-121, isHappy ? -152 : -150);
    _fill(canvas, _moustache, _hair, edge: _hairLine, width: 2.5);
    canvas
      ..drawPath(
        outline(
          'M112 150C102 146 94 152 86 157M130 150C140 146 148 152 156 157',
        ),
        _line(const Color(0x66FFFFFF), 2.5),
      )
      ..restore();
    _paintCap(canvas, now);
  }

  /// The mouth below the moustache.
  void _paintMouth(Canvas canvas, {required bool isOpen}) => canvas
    ..save()
    ..translate(121, 160)
    ..scale(1, isOpen ? 1 : 0.55)
    ..drawOval(
      Rect.fromCenter(center: const Offset(0, 6), width: 30, height: 22),
      Paint()..color = const Color(0xFF7A2A2A),
    )
    ..drawOval(
      Rect.fromCenter(center: const Offset(0, 13), width: 18, height: 9),
      Paint()..color = const Color(0xFFF08A80),
    )
    ..restore();

  void _paintBrows(Canvas canvas) {
    final brow = _line(_hairLine, 8);
    final (outer, inner, top) = switch (mood) {
      Mood.calm => (97.0, 96.0, 89.0),
      Mood.happy => (95.0, 93.0, 84.0),
      Mood.sorry => (101.0, 91.0, 91.0),
    };
    for (final way in const [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(121 + way * 42, outer)
          ..quadraticBezierTo(121 + way * 27, top, 121 + way * 14, inner),
        brow,
      );
    }
  }

  /// How far the eyes are closed, from 0 to 1. They blink every few seconds.
  static double _blinkAt(double now) {
    final since = (now + 1.2) % 3.7;
    return since < 0.16 ? sin(since / 0.16 * pi) : 0;
  }

  void _paintEye(Canvas canvas, Offset middle, double now) {
    const radius = 16.0;
    final ball = Rect.fromCircle(center: middle, radius: radius);
    canvas
      ..drawOval(ball, Paint()..color = const Color(0xFFFFFDF4))
      ..save()
      ..clipPath(Path()..addOval(ball));
    if (mood == Mood.happy) {
      // Eyes that laugh.
      canvas.drawPath(
        Path()
          ..moveTo(middle.dx - 8, middle.dy + 4)
          ..quadraticBezierTo(
            middle.dx,
            middle.dy - 11,
            middle.dx + 8,
            middle.dy + 4,
          ),
        _line(const Color(0xFF1D1410), 4.5),
      );
    } else {
      final pupil =
          middle +
          (mood == Mood.sorry
              ? const Offset(-1, 4)
              : Offset(-2.5 + 1.5 * sin(now * 0.7), 1));
      canvas
        ..drawCircle(pupil, 7.5, Paint()..color = const Color(0xFF1D1410))
        ..drawCircle(
          pupil + const Offset(-2.5, -3),
          2.8,
          Paint()..color = Colors.white,
        )
        ..drawCircle(
          pupil + const Offset(2.5, 3),
          1.3,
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
          Paint()..color = const Color(0xFFEDB48C),
        );
    }
    canvas
      ..restore()
      ..drawOval(ball, _line(_deepGold, 5))
      ..drawOval(ball, _line(_gold, 2.5));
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
