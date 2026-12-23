import 'dart:io';

import 'package:brain_engine/brain_engine.dart';
import 'package:brain_engine/src/saved_questions.dart';
import 'package:test/test.dart';

void main() {
  for (final MapEntry(key: rules, value: first) in savedDays.entries) {
    test('30 dates with the ${rules.name} rules keep their questions', () {
      // If this fails on purpose, add new rules from a future date, and run
      // tool/save_daily_questions.dart.
      final file = File('test/saved/daily_${rules.name}.txt');
      expect(
        describeDailyTests(first: first, days: 30),
        file.readAsStringSync().replaceAll('\r\n', '\n'),
      );
      expect(Rules.on(first), rules);
      expect(Rules.on(first + 29), rules);
    });
  }

  test('each area alternates between its two puzzles', () {
    for (var day = Day(2027, 1, 1); day < Day(2027, 3, 1); day += 1) {
      final today = TestSeed.day(day);
      final tomorrow = TestSeed.day(day + 1);
      for (final area in Area.values) {
        expect(today.puzzleFor(area).area, area);
        expect(today.puzzleFor(area), isNot(tomorrow.puzzleFor(area)));
      }
      final newer = [
        for (final area in Area.values)
          if (today.puzzleFor(area) == Puzzle.testedIn(area).last) area,
      ];
      expect(newer, hasLength(2));
    }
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
