import 'package:brain_engine/src/day.dart';
import 'package:brain_engine/src/puzzles/area.dart';
import 'package:brain_engine/src/puzzles/calculation.dart';
import 'package:brain_engine/src/puzzles/logic.dart';
import 'package:brain_engine/src/puzzles/memory.dart';
import 'package:brain_engine/src/puzzles/question.dart';
import 'package:brain_engine/src/puzzles/visual.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// The version of the question rules.
///
/// Raise it, starting on a future date, whenever a change alters the
/// questions of any day. The saved test file shows when that happens.
const String rulesVersion = 'v1';

/// Makes a question for [area] at [step] from a text [key].
///
/// The same key always gives the same question, on every phone.
Question makeQuestion(Area area, int step, String key) {
  final random = SeededRandom.fromKey(key);
  return switch (area) {
    Area.logic => LogicQuestion.generate(step, random),
    Area.calculation => CalculationQuestion.generate(step, random),
    Area.memory => MemoryQuestion.generate(step, random),
    Area.visual => VisualQuestion.generate(step, random),
  };
}

/// The test everyone in the world gets on the same date.
abstract final class DailyTest {
  /// The difficulty step of each question.
  static const List<int> steps = [1, 3, 5, 7, 9];

  /// What each question is worth. Together they make 100.
  static const List<int> points = [10, 15, 20, 25, 30];

  /// Questions in each area.
  static int get questionsPerArea => steps.length;

  /// Questions in the whole test.
  static int get length => Area.values.length * questionsPerArea;

  /// The area of the question at [index], counted from 0 across the test.
  static Area areaAt(int index) => Area.values[index ~/ questionsPerArea];

  /// The place of the question at [index] within its area, from 0.
  static int placeInArea(int index) => index % questionsPerArea;

  /// The text key of one question. [number] counts from 1.
  static String key(
    String seed,
    Area area,
    int number, {
    int replacement = 0,
  }) => '$rulesVersion|$seed|${area.key}|$number|$replacement';

  /// The question at [index] on [day], or its [replacement].
  static Question questionAt(Day day, int index, {int replacement = 0}) =>
      questionFor('$day', index, replacement: replacement);

  /// The question at [index] of the test grown from any [seed] text.
  ///
  /// A replacement is never the same as the question it replaces.
  static Question questionFor(String seed, int index, {int replacement = 0}) {
    final area = areaAt(index);
    final place = placeInArea(index);
    Question make(int replacement) => makeQuestion(
      area,
      steps[place],
      key(seed, area, place + 1, replacement: replacement),
    );
    if (replacement == 0) return make(0);
    final replaced = make(0).describe();
    var question = make(replacement);
    for (var n = replacement + 1; question.describe() == replaced; n++) {
      question = make(n);
    }
    return question;
  }
}
