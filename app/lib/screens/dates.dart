import 'package:brain_crown/language.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Weekdays from Monday.
List<String> get weekdayNames => switch (spokenLanguage) {
  Language.english => const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
  Language.arabic => const [
    'اثنين',
    'ثلاثاء',
    'أربعاء',
    'خميس',
    'جمعة',
    'سبت',
    'أحد',
  ],
};

/// One letter for each weekday, from Monday.
List<String> get weekdayLetters => switch (spokenLanguage) {
  Language.english => const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
  Language.arabic => const ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'],
};

List<String> get monthNames => switch (spokenLanguage) {
  Language.english => const [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ],
  Language.arabic => const [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ],
};

extension DayInWords on Day {
  /// Such as `5 January`.
  String get inWords => '$dayOfMonth ${monthNames[month - 1]}';

  /// Such as `5 January 2027`.
  String get inFull => '$inWords $year';
}

/// The week that starts on [monday], such as `4 to 10 January`.
String weekInWords(Day monday) {
  final sunday = monday + 6;
  final start = monday.month == sunday.month
      ? '${monday.dayOfMonth}'
      : monday.inWords;
  return say('$start to ${sunday.inWords}', 'من $start إلى ${sunday.inWords}');
}

/// A time of day from minutes after midnight, such as `19:05` or `7:05 PM`, as
/// the phone shows its own times.
String clockTime(BuildContext context, int minutes) =>
    TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);
