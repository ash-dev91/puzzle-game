import 'package:brain_engine/src/daily_test.dart';
import 'package:brain_engine/src/day.dart';

/// Every question of [days] daily tests from [first], as text.
///
/// The result is kept in `test/saved` to prove that no change to the code
/// alters a day's questions by accident.
String describeDailyTests({required Day first, required int days}) {
  final lines = StringBuffer();
  for (var day = first; day < first + days; day += 1) {
    lines.writeln('# $day');
    for (var index = 0; index < DailyTest.length; index++) {
      lines
        ..writeln(DailyTest.questionAt(day, index).describe())
        ..writeln(DailyTest.questionAt(day, index, replacement: 1).describe());
    }
  }
  return lines.toString();
}
