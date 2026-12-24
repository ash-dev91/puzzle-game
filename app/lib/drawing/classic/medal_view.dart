import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// A medal on a ribbon.
class MedalView extends StatelessWidget {
  const new(this.medal, {required this.size, super.key});

  final Medal medal;

  /// The height. It is a little narrower than that.
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: say('${medal.title} medal', 'الميدالية ال${medal.title}'),
    child: CustomPaint(
      size: Size(size * 0.72, size),
      painter: _MedalPainter(medal),
    ),
  );
}

class _MedalPainter extends CustomPainter {
  const new(this.medal);

  final Medal medal;

  /// It is drawn in a box of this size.
  static const _box = Size(72, 100);
  static const _middle = Offset(36, 66);

  @override
  void paint(Canvas canvas, Size size) {
    final light = Color.lerp(medal.colour, Colors.white, 0.45)!;
    final dark = Color.lerp(medal.colour, Palette.ink, 0.32)!;
    Path band(double from, double to) => Path()
      ..moveTo(from, 0)
      ..lineTo(from + 20, 0)
      ..lineTo(to + 10, 50)
      ..lineTo(to - 10, 50)
      ..close();
    canvas
      ..save()
      ..scale(size.width / _box.width, size.height / _box.height)
      ..drawPath(band(46, 34), Paint()..color = const Color(0xFFB62F5E))
      ..drawPath(band(6, 38), Paint()..color = const Color(0xFFE84C7F))
      ..drawCircle(
        _middle + const Offset(0, 3),
        33,
        Paint()..color = const Color(0x55000000),
      )
      ..drawCircle(_middle, 32, Paint()..color = dark)
      ..drawCircle(_middle, 29, Paint()..color = medal.colour)
      ..drawCircle(
        _middle,
        22.5,
        Paint()
          ..color = dark
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      )
      // A star in relief.
      ..save()
      ..translate(_middle.dx, _middle.dy)
      ..drawPath(_star.shift(const Offset(0, 1.6)), Paint()..color = dark)
      ..drawPath(_star, Paint()..color = light)
      ..restore()
      ..drawArc(
        Rect.fromCircle(center: _middle, radius: 26),
        3.5,
        1.1,
        false,
        Paint()
          ..color = light
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 3.5,
      )
      ..restore();
  }

  static final Path _star = Path()
    ..addPolygon([
      for (var i = 0; i < 10; i++)
        Offset.fromDirection((i / 5 - 0.5) * 3.14159265, i.isEven ? 16.5 : 7.4),
    ], true);

  @override
  bool shouldRepaint(_MedalPainter old) => old.medal != medal;
}

/// A small round medal with a star.
class MedalDot extends StatelessWidget {
  const new(this.medal, {this.size = 26, super.key});

  final Medal medal;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: medal.colour,
      border: Border.all(color: Palette.ink, width: 1.5),
    ),
    child: Icon(Icons.star_rounded, size: size * 0.7, color: Palette.ink),
  );
}
