import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// How each hidden object looks and what it is called.
extension HiddenObjectLook on HiddenObject {
  IconData get icon => switch (this) {
    HiddenObject.car => Icons.directions_car_rounded,
    HiddenObject.bus => Icons.directions_bus_rounded,
    HiddenObject.truck => Icons.local_shipping_rounded,
    HiddenObject.train => Icons.train_rounded,
    HiddenObject.motorbike => Icons.two_wheeler_rounded,
    HiddenObject.tractor => Icons.agriculture_rounded,
    HiddenObject.flower => Icons.local_florist_rounded,
    HiddenObject.tree => Icons.park_rounded,
    HiddenObject.leaf => Icons.eco_rounded,
    HiddenObject.cloud => Icons.cloud_rounded,
    HiddenObject.sun => Icons.wb_sunny_rounded,
    HiddenObject.paw => Icons.pets_rounded,
    HiddenObject.chair => Icons.chair_rounded,
    HiddenObject.sofa => Icons.weekend_rounded,
    HiddenObject.bed => Icons.bed_rounded,
    HiddenObject.cup => Icons.coffee_rounded,
    HiddenObject.house => Icons.house_rounded,
    HiddenObject.bulb => Icons.lightbulb_rounded,
    HiddenObject.key => Icons.key_rounded,
    HiddenObject.hammer => Icons.hardware_rounded,
    HiddenObject.spanner => Icons.build_rounded,
    HiddenObject.brush => Icons.brush_rounded,
    HiddenObject.pencil => Icons.edit_rounded,
    HiddenObject.scissors => Icons.content_cut_rounded,
    HiddenObject.cake => Icons.cake_rounded,
    HiddenObject.iceCream => Icons.icecream_rounded,
    HiddenObject.pizza => Icons.local_pizza_rounded,
    HiddenObject.burger => Icons.lunch_dining_rounded,
    HiddenObject.egg => Icons.egg_rounded,
    HiddenObject.glass => Icons.wine_bar_rounded,
    HiddenObject.plane => Icons.flight_rounded,
    HiddenObject.rocket => Icons.rocket_rounded,
    HiddenObject.umbrella => Icons.umbrella_rounded,
    HiddenObject.anchor => Icons.anchor_rounded,
    HiddenObject.headphones => Icons.headphones_rounded,
    HiddenObject.bell => Icons.notifications_rounded,
  };

  String get title => say(switch (this) {
    HiddenObject.chair => 'Armchair',
    HiddenObject.iceCream => 'Ice cream',
    HiddenObject.bulb => 'Light bulb',
    HiddenObject.paw => 'Paw print',
    _ => '${name[0].toUpperCase()}${name.substring(1)}',
  }, _inArabic);

  String get _inArabic => switch (this) {
    HiddenObject.car => 'سيارة',
    HiddenObject.bus => 'حافلة',
    HiddenObject.truck => 'شاحنة',
    HiddenObject.train => 'قطار',
    HiddenObject.motorbike => 'دراجة نارية',
    HiddenObject.tractor => 'جرار',
    HiddenObject.flower => 'زهرة',
    HiddenObject.tree => 'شجرة',
    HiddenObject.leaf => 'ورقة شجر',
    HiddenObject.cloud => 'سحابة',
    HiddenObject.sun => 'شمس',
    HiddenObject.paw => 'أثر قدم حيوان',
    HiddenObject.chair => 'كرسي',
    HiddenObject.sofa => 'أريكة',
    HiddenObject.bed => 'سرير',
    HiddenObject.cup => 'كوب',
    HiddenObject.house => 'بيت',
    HiddenObject.bulb => 'مصباح كهربائي',
    HiddenObject.key => 'مفتاح',
    HiddenObject.hammer => 'مطرقة',
    HiddenObject.spanner => 'مفتاح ربط',
    HiddenObject.brush => 'فرشاة',
    HiddenObject.pencil => 'قلم رصاص',
    HiddenObject.scissors => 'مقص',
    HiddenObject.cake => 'كعكة',
    HiddenObject.iceCream => 'مثلجات',
    HiddenObject.pizza => 'بيتزا',
    HiddenObject.burger => 'برغر',
    HiddenObject.egg => 'بيضة',
    HiddenObject.glass => 'كأس',
    HiddenObject.plane => 'طائرة',
    HiddenObject.rocket => 'صاروخ',
    HiddenObject.umbrella => 'مظلة',
    HiddenObject.anchor => 'مرساة',
    HiddenObject.headphones => 'سماعات رأس',
    HiddenObject.bell => 'جرس',
  };
}

/// A dark square with an object in it. Only a small round light shows it.
class SpotlightView extends StatelessWidget {
  const new({
    required this.question,
    required this.shownMs,
    required this.lessMotion,
    required this.isLit,
    super.key,
  });

  final SpotlightQuestion question;

  /// How long the light has been on.
  final ValueListenable<num> shownMs;

  /// Whether the light fades from stop to stop instead of moving.
  final bool lessMotion;

  /// Whether the whole object shows.
  final bool isLit;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Semantics(
        image: true,
        label: isLit
            ? say(
                'The object was ${question.object.title}',
                'كان الشيء ${question.object.title}',
              )
            : say(
                'A dark picture with a small light moving over it',
                'صورة مظلمة يتحرك فوقها ضوء صغير',
              ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: isLit ? 1 : 0),
          duration: lessMotion
              ? Duration.zero
              : const Duration(milliseconds: 460),
          curve: Curves.easeInOutCubic,
          builder: (context, lit, _) => CustomPaint(
            painter: _SpotlightPainter(
              question,
              shownMs,
              lessMotion: lessMotion,
              lit: lit,
            ),
          ),
        ),
      ),
    ),
  );
}

class _SpotlightPainter extends CustomPainter {
  const new(
    this.question,
    this.shownMs, {
    required this.lessMotion,
    required this.lit,
  }) : super(repaint: shownMs);

  final SpotlightQuestion question;
  final ValueListenable<num> shownMs;
  final bool lessMotion;

  /// How far the light has opened over the whole picture, from 0 to 1.
  final double lit;

  static const _dark = Color(0xFF0B0910);
  static const _light = Color(0xFFFFF0C2);

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 100;
    canvas.drawRect(Offset.zero & size, Paint()..color = _dark);
    final (Offset middle, double strength) = _lightAt(shownMs.value);
    final beam = Rect.fromCircle(
      center: middle * unit,
      radius: question.radius * unit,
    );
    canvas
      ..drawCircle(
        beam.center,
        beam.width * 0.8,
        Paint()
          ..shader = Blend.radial(
            beam.center,
            beam.width * 0.8,
            [
              _light.withValues(alpha: 0.2 * strength),
              _light.withValues(alpha: 0),
            ],
            const [0.55, 1],
          ),
      )
      ..save()
      ..clipPath(Path()..addOval(beam))
      ..drawRect(beam, Paint()..color = _light.withValues(alpha: strength));
    _paintObject(canvas, unit, strength);
    canvas.restore();
    if (lit > 0) _open(canvas, size, beam);
  }

  /// The light grows from the beam until it fills the picture.
  void _open(Canvas canvas, Size size, Rect beam) {
    final whole = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.width * 0.75,
    );
    canvas
      ..save()
      ..clipPath(Path()..addOval(Rect.lerp(beam, whole, lit)!))
      ..drawRect(Offset.zero & size, Paint()..color = Palette.visual);
    _paintObject(canvas, size.width / 100, 1);
    canvas.restore();
  }

  (Offset, double) _lightAt(num ms) {
    if (!lessMotion) {
      final (x, y) = question.lightAt(ms);
      return (Offset(x, y), 1);
    }
    final way = ms / question.paceMs;
    final (x, y) = question.stops[way.floor() % question.stops.length];
    // Dark at both ends of a stop, and bright in between.
    final part = way - way.floor();
    final strength = (4 * (part < 0.5 ? part : 1 - part)).clamp(0, 1);
    return (Offset(x.toDouble(), y.toDouble()), strength.toDouble());
  }

  void _paintObject(Canvas canvas, double unit, double strength) {
    final icon = question.object.icon;
    // The drawing of an icon fills about 5/6 of its box.
    final drawing = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: 84 * unit,
          height: 1,
          color: Palette.ink.withValues(alpha: strength),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas
      ..save()
      ..translate(50 * unit, 50 * unit)
      ..rotate(question.turn * 3.14159265 / 180);
    drawing
      ..paint(canvas, Offset(-drawing.width / 2, -drawing.height / 2))
      ..dispose();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SpotlightPainter old) =>
      old.question != question ||
      old.lessMotion != lessMotion ||
      old.lit != lit ||
      old.shownMs != shownMs;
}
