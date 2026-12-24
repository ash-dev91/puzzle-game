import 'package:flutter/widgets.dart';

/// The languages of the game.
enum Language {
  english('en', 'English', TextDirection.ltr),
  arabic('ar', 'العربية', TextDirection.rtl);

  new(this.code, this.ownName, this.direction);

  final String code;

  /// What its speakers call it.
  final String ownName;
  final TextDirection direction;

  Locale get locale => Locale(code);

  static Language? fromCode(String? code) =>
      values.where((one) => one.code == code).firstOrNull;

  /// The language of the phone, or English when the game doesn't speak it.
  static Language ofPhone() {
    final phone = WidgetsBinding.instance.platformDispatcher.locale;
    return fromCode(phone.languageCode) ?? english;
  }
}

/// The language that [say] uses. Only the settings change it, and the app
/// builds all of its screens again when they do.
Language spokenLanguage = Language.english;

/// The words in the player's language.
///
/// Both stand side by side, so that no text can go without its translation.
/// Arabic speaks to the player in the masculine, as most games do.
String say(String english, String arabic) => switch (spokenLanguage) {
  Language.english => english,
  Language.arabic => arabic,
};

/// Keeps [text] in one piece from left to right inside Arabic words, such as
/// a sum, a number with a sign, or digits in groups.
String leftToRight(String text) => say(text, '\u2066$text\u2069');

/// Such as `82%`, for use inside Arabic words.
String percent(num number) => leftToRight('${number.floor()}%');

/// Stands between the parts of a list.
String get comma => say(', ', '، ');

/// Arabic has its own forms of a word for one, two, a few and many things.
abstract final class Arabic {
  /// [count] things in words, such as `3 نقاط`. The words for [one] and [two]
  /// already say how many there are.
  static String count(
    int count, {
    required String one,
    required String two,
    required String few,
    required String many,
    required String other,
  }) => switch (count) {
    1 => one,
    2 => two,
    _ => switch (count % 100) {
      >= 3 && <= 10 => '${_written(count)} $few',
      >= 11 => '${_written(count)} $many',
      _ => '${_written(count)} $other',
    },
  };

  static String points(int number) => count(
    number,
    one: 'نقطة واحدة',
    two: 'نقطتان',
    few: 'نقاط',
    many: 'نقطة',
    other: 'نقطة',
  );

  /// The word that follows a [number] of points written by itself.
  static String pointWord(int number) => switch (number % 100) {
    >= 3 && <= 10 => 'نقاط',
    _ => 'نقطة',
  };

  /// Points as the object of a verb, such as in "you need two points".
  static String pointsNeeded(int number) =>
      number == 2 ? 'نقطتين' : points(number);

  static String questions(int number) => count(
    number,
    one: 'سؤال واحد',
    two: 'سؤالان',
    few: 'أسئلة',
    many: 'سؤالًا',
    other: 'سؤال',
  );

  static String streak(int days) => count(
    days,
    one: 'يوم واحد',
    two: 'يومان متتاليان',
    few: 'أيام متتالية',
    many: 'يومًا متتاليًا',
    other: 'يوم متتالٍ',
  );

  static String _written(int number) => number < 1000
      ? '$number'
      : '${number ~/ 1000},${'${number % 1000}'.padLeft(3, '0')}';
}
