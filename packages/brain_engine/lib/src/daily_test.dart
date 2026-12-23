import 'package:brain_engine/src/day.dart';
import 'package:brain_engine/src/puzzles/area.dart';
import 'package:brain_engine/src/puzzles/calculation.dart';
import 'package:brain_engine/src/puzzles/candy.dart';
import 'package:brain_engine/src/puzzles/flood.dart';
import 'package:brain_engine/src/puzzles/lamps.dart';
import 'package:brain_engine/src/puzzles/logic.dart';
import 'package:brain_engine/src/puzzles/memory.dart';
import 'package:brain_engine/src/puzzles/number.dart';
import 'package:brain_engine/src/puzzles/path.dart';
import 'package:brain_engine/src/puzzles/picture.dart';
import 'package:brain_engine/src/puzzles/puzzle.dart';
import 'package:brain_engine/src/puzzles/question.dart';
import 'package:brain_engine/src/puzzles/spotlight.dart';
import 'package:brain_engine/src/puzzles/untangle.dart';
import 'package:brain_engine/src/puzzles/visual.dart';
import 'package:brain_engine/src/seeded_random.dart';
import 'package:brain_engine/src/test_seed.dart';

/// Makes a question for [puzzle] at [step] from a text [key].
///
/// The same key always gives the same question, on every phone.
Question makeQuestion(Puzzle puzzle, int step, String key) {
  final random = SeededRandom.fromKey(key);
  return switch (puzzle) {
    Puzzle.scales => LogicQuestion.generate(step, random),
    Puzzle.picture => PictureQuestion.generate(step, random),
    Puzzle.missing => CalculationQuestion.generate(step, random),
    Puzzle.path => PathQuestion.generate(step, random),
    Puzzle.shapes => MemoryQuestion.generate(step, random),
    Puzzle.number => NumberQuestion.generate(step, random),
    Puzzle.sky => VisualQuestion.generate(step, random),
    Puzzle.spotlight => SpotlightQuestion.generate(step, random),
    Puzzle.flood => FloodQuestion.generate(step, random),
    Puzzle.candy => CandyQuestion.generate(step, random),
    Puzzle.untangle => UntangleQuestion.generate(step, random),
    Puzzle.lamps => LampsQuestion.generate(step, random),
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
    TestSeed seed,
    Area area,
    int number, {
    int replacement = 0,
  }) {
    final puzzle = seed.puzzleFor(area).key;
    return '${seed.rules.name}|$seed|$puzzle|$number|$replacement';
  }

  /// The question at [index] on [day], or its [replacement].
  static Question questionAt(Day day, int index, {int replacement = 0}) =>
      questionFor(TestSeed.day(day), index, replacement: replacement);

  /// The question at [index] of the test that grows from [seed].
  ///
  /// A replacement is never the same as the question it replaces.
  static Question questionFor(TestSeed seed, int index, {int replacement = 0}) {
    final area = areaAt(index);
    final place = placeInArea(index);
    Question make(int replacement) => makeQuestion(
      seed.puzzleFor(area),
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
