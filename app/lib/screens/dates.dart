import 'package:brain_engine/brain_engine.dart';

/// Weekdays from Monday.
const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

const monthNames = [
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
];

extension DayInWords on Day {
  /// Such as `January 5`.
  String get inWords => '${monthNames[month - 1]} $dayOfMonth';

  /// Such as `January 5, 2027`.
  String get inFull => '$inWords, $year';
}

/// The week that starts on [monday], such as `January 4 to 10`.
String weekInWords(Day monday) {
  final sunday = monday + 6;
  return monday.month == sunday.month
      ? '${monday.inWords} to ${sunday.dayOfMonth}'
      : '${monday.inWords} to ${sunday.inWords}';
}

/// A time of day such as `19:05`, from minutes after midnight.
String clockTime(int minutes) {
  String two(int number) => '$number'.padLeft(2, '0');
  return '${two(minutes ~/ 60)}:${two(minutes % 60)}';
}
