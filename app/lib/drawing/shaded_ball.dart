import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Paints a ball that is lit from the upper left.
///
/// The light and the shade are two fades over one colour. A single fade
/// through three colours left stray light dots on a phone with Android 14.
void paintBall(
  Canvas canvas,
  Offset middle,
  double radius,
  Color colour, {
  double alpha = 1,
}) {
  final light = middle + Offset(-radius * 0.35, -radius * 0.45);
  Paint fade(double reach, Color from, Color to) =>
      Paint()..shader = Blend.radial(light, reach, [from, to]);
  canvas
    ..drawCircle(
      middle,
      radius,
      Paint()..color = colour.withValues(alpha: alpha),
    )
    ..drawCircle(
      middle,
      radius,
      fade(
        radius * 0.75,
        Colors.white.withValues(alpha: 0.55 * alpha),
        Colors.white.withValues(alpha: 0),
      ),
    )
    ..drawCircle(
      middle,
      radius,
      fade(
        radius * 1.6,
        Palette.ink.withValues(alpha: 0),
        Palette.ink.withValues(alpha: 0.38 * alpha),
      ),
    );
}
