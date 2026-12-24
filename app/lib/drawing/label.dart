import 'package:brain_crown/theme.dart';
import 'package:material_ui/material_ui.dart';

typedef _Look = ({String text, double size, Color colour});

final Map<_Look, TextPainter> _ready = {};

/// Writes [text] in bold with its middle at [middle].
///
/// Finished letters are kept, because moving pictures write the same few words
/// in every frame.
Size paintLabel(
  Canvas canvas,
  String text,
  Offset middle, {
  required double size,
  required Color colour,
}) {
  final look = (text: text, size: size, colour: colour);
  if (_ready.length > 200) {
    for (final old in _ready.values) {
      old.dispose();
    }
    _ready.clear();
  }
  final label = _ready[look] ??= TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: 'Lexend',
        fontFamilyFallback: plainFallback,
        fontWeight: FontWeight.w700,
        fontSize: size,
        color: colour,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  label.paint(canvas, middle - label.size.center(Offset.zero));
  return label.size;
}
