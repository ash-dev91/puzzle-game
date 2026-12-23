import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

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
  /// Such as `5 January`.
  String get inWords => '$dayOfMonth ${monthNames[month - 1]}';

  /// Such as `5 January 2027`.
  String get inFull => '$inWords $year';
}

/// The week that starts on [monday], such as `4 to 10 January`.
String weekInWords(Day monday) {
  final sunday = monday + 6;
  return monday.month == sunday.month
      ? '${monday.dayOfMonth} to ${sunday.inWords}'
      : '${monday.inWords} to ${sunday.inWords}';
}

/// A time of day from minutes after midnight, such as `19:05` or `7:05 PM`, as
/// the phone shows its own times.
String clockTime(BuildContext context, int minutes) =>
    TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);
