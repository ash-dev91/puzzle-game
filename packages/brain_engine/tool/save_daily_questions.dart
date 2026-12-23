// Saves the questions of 30 dates for test/daily_test_test.dart.
//
// Run it only together with a new rulesVersion:
//   dart run tool/save_daily_questions.dart
import 'dart:io';

import 'package:brain_engine/brain_engine.dart';
import 'package:brain_engine/src/saved_questions.dart';

void main() {
  File('test/saved/daily_$rulesVersion.txt')
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(describeDailyTests(first: Day(2027, 1, 1), days: 30));
}
