import 'package:brain_crown/widgets/transitions.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Every colour in the game.
abstract final class Palette {
  static const background = Color(0xFF17131F);
  static const card = Color(0xFF262032);
  static const unlit = Color(0xFF3A3249);
  static const text = Color(0xFFF6F2FB);
  static const quietText = Color(0xFFB9B0C9);
  static const wrong = Color(0xFFFF7B7B);

  /// Text on white buttons and on the four bright area colours.
  static const Color ink = background;

  static const logic = Color(0xFF35D08F);
  static const calculation = Color(0xFFFFB330);
  static const memory = Color(0xFFFF6A9B);
  static const visual = Color(0xFF58B0FF);

  /// The colours of Colour flood and Candy jars.
  static const tintRed = Color(0xFFFF6B6B);
  static const tintOrange = Color(0xFFFF9F45);
  static const tintYellow = Color(0xFFFFDD57);
  static const tintGreen = Color(0xFF4CD08A);
  static const tintBlue = Color(0xFF5AA9FF);
  static const tintPurple = Color(0xFFB98CFF);

  /// Stars and lamps that shine.
  static const glow = Color(0xFFFFE08A);
}

/// How each area looks and what it is called.
extension AreaLook on Area {
  Color get colour => switch (this) {
    Area.logic => Palette.logic,
    Area.calculation => Palette.calculation,
    Area.memory => Palette.memory,
    Area.visual => Palette.visual,
  };

  String get title => switch (this) {
    Area.logic => 'Logic',
    Area.calculation => 'Calculation',
    Area.memory => 'Memory',
    Area.visual => 'Visual',
  };
}

/// How each colour looks, and the mark that tells it apart without colour.
extension TintLook on Tint {
  Color get colour => switch (this) {
    Tint.red => Palette.tintRed,
    Tint.orange => Palette.tintOrange,
    Tint.yellow => Palette.tintYellow,
    Tint.green => Palette.tintGreen,
    Tint.blue => Palette.tintBlue,
    Tint.purple => Palette.tintPurple,
  };

  Shape get mark => switch (this) {
    Tint.red => Shape.heart,
    Tint.orange => Shape.circle,
    Tint.yellow => Shape.star,
    Tint.green => Shape.triangle,
    Tint.blue => Shape.square,
    Tint.purple => Shape.moon,
  };

  String get title => switch (this) {
    Tint.red => 'Red',
    Tint.orange => 'Orange',
    Tint.yellow => 'Yellow',
    Tint.green => 'Green',
    Tint.blue => 'Blue',
    Tint.purple => 'Purple',
  };
}

extension LevelName on Level {
  String get title => switch (this) {
    Level.junior => 'Junior',
    Level.master => 'Master',
    Level.genius => 'Genius',
  };
}

/// How each medal looks and what it is called.
extension MedalLook on Medal {
  Color get colour => switch (this) {
    Medal.bronze => const Color(0xFFE0995E),
    Medal.silver => const Color(0xFFD5DAE6),
    Medal.gold => const Color(0xFFFFD24A),
  };

  String get title => switch (this) {
    Medal.bronze => 'Bronze',
    Medal.silver => 'Silver',
    Medal.gold => 'Gold',
  };
}

/// Screens never grow wider than this, so tablets keep a phone layout.
const double maxContentWidth = 520;

ThemeData buildTheme() {
  const colours = ColorScheme.dark(
    primary: Palette.text,
    onPrimary: Palette.ink,
    secondary: Palette.logic,
    onSecondary: Palette.ink,
    surface: Palette.background,
    onSurface: Palette.text,
    onSurfaceVariant: Palette.quietText,
    surfaceContainerHighest: Palette.card,
    outline: Palette.unlit,
    error: Palette.wrong,
    onError: Palette.ink,
  );
  const base = TextStyle(
    fontFamily: 'Lexend',
    color: Palette.text,
    height: 1.35,
    leadingDistribution: TextLeadingDistribution.even,
  );
  const bold = FontWeight.w700;
  return ThemeData(
    colorScheme: colours,
    scaffoldBackgroundColor: Palette.background,
    fontFamily: 'Lexend',
    // Buttons sink under the finger, so they need no ripple as well.
    splashFactory: NoSplash.splashFactory,
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        // An iPhone keeps its own, with the swipe back from the edge.
        ...const PageTransitionsTheme().builders,
        TargetPlatform.android: const GamePageTransitions(),
        // The tests run on a computer.
        TargetPlatform.linux: const GamePageTransitions(),
      },
    ),
    switchTheme: SwitchThemeData(
      thumbColor: _forSwitch(on: Palette.ink, off: Palette.quietText),
      trackColor: _forSwitch(on: Palette.logic, off: Palette.card),
      trackOutlineColor: _forSwitch(on: Palette.logic, off: Palette.quietText),
    ),
    textTheme: TextTheme(
      headlineLarge: base.copyWith(fontSize: 32, fontWeight: bold, height: 1.1),
      headlineMedium: base.copyWith(
        fontSize: 28,
        fontWeight: bold,
        height: 1.15,
      ),
      headlineSmall: base.copyWith(fontSize: 27, fontWeight: bold),
      titleLarge: base.copyWith(fontSize: 22, fontWeight: bold),
      titleMedium: base.copyWith(fontSize: 18, fontWeight: bold),
      bodyLarge: base.copyWith(fontSize: 18),
      bodyMedium: base.copyWith(fontSize: 16),
      bodySmall: base.copyWith(fontSize: 14),
      labelLarge: base.copyWith(fontSize: 16, fontWeight: bold),
    ),
  );
}

WidgetStateProperty<Color> _forSwitch({
  required Color on,
  required Color off,
}) => WidgetStateProperty.resolveWith(
  (states) => states.contains(WidgetState.selected) ? on : off,
);
