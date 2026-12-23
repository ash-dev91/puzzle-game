// Saves the questions of 30 dates for test/daily_test_test.dart.
//
// Run it only together with new rules:
//   dart run tool/save_daily_questions.dart
import 'dart:io';

import 'package:brain_engine/brain_engine.dart';
import 'package:brain_engine/src/saved_questions.dart';

void main() {
  const rules = Rules.newest;
  File('test/saved/daily_${rules.name}.txt')
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(describeDailyTests(first: savedDays[rules]!, days: 30));
}
