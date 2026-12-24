import 'package:brain_crown/language.dart';
import 'package:brain_crown/widgets/transitions.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Every colour in the game.
///
/// Menus and lists are chalk on a green board. Puzzles and results stand on a
/// pale wall, see [WallTheme].
abstract final class Palette {
  /// The board.
  static const background = Color(0xFF2E5B4F);
  static const deepBoard = Color(0xFF214439);
  static const card = Color(0xFF244B41);
  static const unlit = Color(0xFF4B786C);

  /// White chalk.
  static const text = Color(0xFFF4F7EE);
  static const quietText = Color(0xFFCCDDD3);
  static const wrong = Color(0xFFFF9D8F);

  /// The red chalk that ticks things off.
  static const redChalk = Color(0xFFFF8A7A);

  /// Text on paper and on the four area colours.
  static const ink = Color(0xFF1F2B2B);
  static const quietInk = Color(0xFF4A5757);
  static const wall = Color(0xFFE6ECD5);
  static const paper = Color(0xFFFFFFFF);

  /// The metal around the board and the pictures.
  static const metal = Color(0xFFC9C9DA);
  static const lightMetal = Color(0xFFE2E1EC);
  static const darkMetal = Color(0xFF8586A0);

  /// Marks of right and wrong answers on paper.
  static const right = Color(0xFF55BB70);
  static const wrongOnPaper = Color(0xFFC62F45);

  static const logic = Color(0xFF5CC579);
  static const calculation = Color(0xFFF46C89);
  static const memory = Color(0xFF62B2EE);
  static const visual = Color(0xFFF6BD4B);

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

  /// The same colour as a piece of chalk, for words on the board.
  Color get chalk => Color.lerp(colour, Colors.white, 0.42)!;

  String get title => switch (this) {
    Area.logic => say('Logic', 'المنطق'),
    Area.calculation => say('Calculation', 'الحساب'),
    Area.memory => say('Memory', 'الذاكرة'),
    Area.visual => say('Visual', 'الملاحظة'),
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
    Tint.red => say('Red', 'أحمر'),
    Tint.orange => say('Orange', 'برتقالي'),
    Tint.yellow => say('Yellow', 'أصفر'),
    Tint.green => say('Green', 'أخضر'),
    Tint.blue => say('Blue', 'أزرق'),
    Tint.purple => say('Purple', 'بنفسجي'),
  };
}

/// The colours in Arabic when they describe several things, such as in `red
/// circles`.
extension TintOfMany on Tint {
  String get ofMany => switch (this) {
    Tint.red => 'حمراء',
    Tint.orange => 'برتقالية',
    Tint.yellow => 'صفراء',
    Tint.green => 'خضراء',
    Tint.blue => 'زرقاء',
    Tint.purple => 'بنفسجية',
  };
}

extension LevelName on Level {
  String get title => switch (this) {
    Level.junior => say('Junior', 'مبتدئ'),
    Level.master => say('Master', 'خبير'),
    Level.genius => say('Genius', 'عبقري'),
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
    Medal.bronze => say('Bronze', 'برونزية'),
    Medal.silver => say('Silver', 'فضية'),
    Medal.gold => say('Gold', 'ذهبية'),
  };
}

/// Letters that the fonts of the game don't have. The first belongs to Lexend,
/// and the second looks written by hand, like Patrick Hand.
const List<String> plainFallback = ['Readex Pro'];
const List<String> handFallback = ['Playpen Sans Arabic'];

/// Screens never grow wider than this, so tablets keep a phone layout.
const double maxContentWidth = 520;

/// Shows [child] on the pale wall, with dark words.
class WallTheme extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  static final ThemeData _data = buildTheme(onWall: true);

  @override
  Widget build(BuildContext context) => Theme(data: _data, child: child);
}

extension SurfaceLook on BuildContext {
  /// Whether this is on the pale wall and not on the board.
  bool get isOnWall => Theme.of(this).brightness == Brightness.light;

  /// Words that matter less.
  Color get quietColour => Theme.of(this).colorScheme.onSurfaceVariant;
}

/// Digits and other words that must be easy to read fast.
TextStyle plainStyle(double size, Color colour) => TextStyle(
  fontFamily: 'Lexend',
  fontFamilyFallback: plainFallback,
  fontSize: size,
  fontWeight: FontWeight.w700,
  color: colour,
  height: 1.25,
  leadingDistribution: TextLeadingDistribution.even,
);

ThemeData buildTheme({bool onWall = false}) {
  final colours = onWall
      ? const ColorScheme.light(
          primary: Palette.background,
          onPrimary: Palette.text,
          secondary: Palette.logic,
          onSecondary: Palette.ink,
          surface: Palette.wall,
          onSurface: Palette.ink,
          onSurfaceVariant: Palette.quietInk,
          surfaceContainerHighest: Palette.paper,
          outline: Palette.darkMetal,
          error: Palette.wrongOnPaper,
        )
      : const ColorScheme.dark(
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
  final base = TextStyle(
    fontFamily: 'Lexend',
    fontFamilyFallback: plainFallback,
    color: colours.onSurface,
    height: 1.35,
    leadingDistribution: TextLeadingDistribution.even,
  );
  // Titles look written by hand. This font has one weight.
  final hand = base.copyWith(
    fontFamily: 'Patrick Hand',
    fontFamilyFallback: handFallback,
    color: onWall ? Palette.deepBoard : Palette.text,
    height: 1.15,
  );
  return ThemeData(
    colorScheme: colours,
    scaffoldBackgroundColor: colours.surface,
    fontFamily: 'Lexend',
    fontFamilyFallback: plainFallback,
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
      headlineLarge: hand.copyWith(fontSize: 38, height: 1.05),
      headlineMedium: hand.copyWith(fontSize: 32, height: 1.1),
      headlineSmall: hand.copyWith(fontSize: 34),
      titleLarge: hand.copyWith(fontSize: 26),
      titleMedium: hand.copyWith(fontSize: 22),
      bodyLarge: base.copyWith(fontSize: 18),
      bodyMedium: base.copyWith(fontSize: 16),
      bodySmall: base.copyWith(fontSize: 14),
      labelLarge: base.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
    ),
  );
}

WidgetStateProperty<Color> _forSwitch({
  required Color on,
  required Color off,
}) => WidgetStateProperty.resolveWith(
  (states) => states.contains(WidgetState.selected) ? on : off,
);
