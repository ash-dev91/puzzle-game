import 'dart:io';

import 'package:brain_engine/brain_engine.dart';
import 'package:brain_engine/src/saved_questions.dart';
import 'package:test/test.dart';

void main() {
  test('30 dates still give the same questions', () {
    // If this fails on purpose, raise rulesVersion from a future date and run
    // tool/save_daily_questions.dart.
    final saved = File('test/saved/daily_$rulesVersion.txt').readAsStringSync();
    expect(
      describeDailyTests(first: Day(2027, 1, 1), days: 30),
      saved.replaceAll('\r\n', '\n'),
    );
  });

  test('has 20 questions, five an area, on the climbing steps', () {
    final questions = [
      for (var i = 0; i < DailyTest.length; i++)
        DailyTest.questionAt(Day(2027, 1, 5), i),
    ];
    expect(questions, hasLength(20));
    for (final area in Area.values) {
      expect(
        [
          for (final one in questions)
            if (one.area == area) one.step,
        ],
        [1, 3, 5, 7, 9],
      );
    }
    expect(DailyTest.points.reduce((a, b) => a + b), 100);
  });

  test('a replacement is a different question at the same step', () {
    for (var day = Day(2027, 1, 1); day < Day(2028, 1, 1); day += 1) {
      for (var i = 0; i < DailyTest.length; i++) {
        final first = DailyTest.questionAt(day, i);
        final second = DailyTest.questionAt(day, i, replacement: 1);
        expect(second.step, first.step);
        expect(second.describe(), isNot(first.describe()));
      }
    }
  });
}
