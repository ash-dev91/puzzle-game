import 'package:meta/meta.dart';

/// A date on the player's calendar, with no time and no time zone.
///
/// Days are counted in whole numbers, so a clock change or a leap day can
/// never make a day longer or shorter.
@immutable
class Day implements Comparable<Day> {
  /// A calendar date.
  factory(int year, int month, int day) => Day.fromNumber(
    DateTime.utc(year, month, day).millisecondsSinceEpoch ~/ 86400000,
  );

  /// The day [number] days after January 1, 1970.
  const new fromNumber(this.number);

  /// The day on the calendar of [time], in that time's own time zone.
  factory of(DateTime time) => Day(time.year, time.month, time.day);

  /// Reads a date written like `2027-01-05`.
  factory parse(String text) {
    final [year, month, day] = [...text.split('-').map(int.parse)];
    return Day(year, month, day);
  }

  static final _date = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// Reads a date as [Day.parse] does, or gives null if there is no such day.
  static Day? tryParse(String text) {
    if (!_date.hasMatch(text)) return null;
    final day = Day.parse(text);
    return '$day' == text ? day : null;
  }

  /// Days since January 1, 1970.
  final int number;

  DateTime get _utc => DateTime.utc(1970).add(Duration(days: number));

  /// The year.
  int get year => _utc.year;

  /// The month, from 1 to 12.
  int get month => _utc.month;

  /// The day of the month.
  int get dayOfMonth => _utc.day;

  /// The weekday, from 1 for Monday to 7 for Sunday.
  int get weekday => _utc.weekday;

  /// The day [days] later.
  Day operator +(int days) => Day.fromNumber(number + days);

  /// Days from [other] to this one.
  int operator -(Day other) => number - other.number;

  /// Whether this day is after [other].
  bool operator >(Day other) => number > other.number;

  /// Whether this day is before [other].
  bool operator <(Day other) => number < other.number;

  @override
  int compareTo(Day other) => number.compareTo(other.number);

  @override
  bool operator ==(Object other) => other is Day && other.number == number;

  @override
  int get hashCode => number.hashCode;

  /// The date written like `2027-01-05`.
  @override
  String toString() =>
      '${'$year'.padLeft(4, '0')}-${'$month'.padLeft(2, '0')}-'
      '${'$dayOfMonth'.padLeft(2, '0')}';
}
