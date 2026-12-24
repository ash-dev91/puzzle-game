import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Colours that run into each other. Every drawing uses this and never
/// Flutter's own gradients.
///
/// On phones with older graphics, those send room for 256 colours to the
/// graphics chip for every shape in every frame. The virtual phone crashed on
/// that within a minute on the home page. This sends four colours.
abstract final class Blend {
  static const _most = 4;
  static ui.FragmentProgram? _program;

  /// Gets the program ready. Before that, Flutter's gradients draw the same.
  static Future<void> load() async =>
      _program = await ui.FragmentProgram.fromAsset('shaders/blend.frag');

  /// Goes back to Flutter's gradients.
  @visibleForTesting
  static void unload() => _program = null;

  /// Two to four [colours] on the line between two points. The [stops] say
  /// where each one is on the way, from 0 to 1.
  static ui.Shader linear(
    Offset from,
    Offset to,
    List<Color> colours, [
    List<double>? stops,
  ]) =>
      _shader(from, to - from, colours, stops, isRound: false) ??
      ui.Gradient.linear(from, to, colours, stops);

  /// Two to four [colours] from the [middle] of a circle to its edge.
  static ui.Shader radial(
    Offset middle,
    double radius,
    List<Color> colours, [
    List<double>? stops,
  ]) =>
      _shader(middle, Offset(radius, 0), colours, stops, isRound: true) ??
      ui.Gradient.radial(middle, radius, colours, stops);

  static ui.Shader? _shader(
    Offset from,
    Offset way,
    List<Color> colours,
    List<double>? stops, {
    required bool isRound,
  }) {
    assert(
      colours.length >= 2 && colours.length <= _most,
      'The program has room for two to four colours',
    );
    assert(
      stops == null ? colours.length == 2 : stops.length == colours.length,
      'Every colour needs a stop, or there are two colours',
    );
    final shader = _program?.fragmentShader();
    if (shader == null) return null;
    final places = stops ?? const [0.0, 1.0];
    var index = 0;
    void send(double number) => shader.setFloat(index++, number);
    send(from.dx);
    send(from.dy);
    send(way.dx);
    send(way.dy);
    send(isRound ? 1 : 0);
    // The last colour fills the places that are left.
    for (var i = 0; i < _most; i++) {
      send(i < places.length ? places[i] : 1);
    }
    for (var i = 0; i < _most; i++) {
      final colour = i < colours.length ? colours[i] : colours.last;
      send(colour.r);
      send(colour.g);
      send(colour.b);
      send(colour.a);
    }
    return shader;
  }
}

/// A [LinearGradient] for decorations that is drawn as a [Blend].
class LinearBlend extends LinearGradient {
  const new({
    required super.colors,
    super.begin = Alignment.topCenter,
    super.end = Alignment.bottomCenter,
    super.stops,
  });

  @override
  ui.Shader createShader(Rect rect, {TextDirection? textDirection}) =>
      Blend.linear(
        begin.resolve(textDirection).withinRect(rect),
        end.resolve(textDirection).withinRect(rect),
        colors,
        stops,
      );
}

/// A [RadialGradient] for decorations that is drawn as a [Blend].
class RadialBlend extends RadialGradient {
  const new({required super.colors, super.center, super.radius});

  @override
  ui.Shader createShader(Rect rect, {TextDirection? textDirection}) =>
      Blend.radial(
        center.resolve(textDirection).withinRect(rect),
        radius * rect.shortestSide,
        colors,
      );
}
