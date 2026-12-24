import 'dart:math';

import 'package:brain_crown/drawing/candy_view.dart';
import 'package:brain_crown/drawing/flood_view.dart';
import 'package:brain_crown/drawing/lamps_view.dart';
import 'package:brain_crown/drawing/untangle_view.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/practice_game.dart';
import 'package:brain_crown/screens/puzzle/question_view.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/game_tester.dart';

const Tint _red = Tint.red;
const Tint _blue = Tint.blue;

const _flood = FloodQuestion(
  step: 1,
  limitMs: 30000,
  side: 3,
  tints: [_red, Tint.green, _blue],
  start: [_red, _blue, _blue, _red, _red, _blue, _red, Tint.green, _red],
  answer: [_blue, Tint.green, _red],
  moves: 4,
);

const _candy = CandyQuestion(
  step: 1,
  limitMs: 30000,
  height: 3,
  start: [
    [_red, _blue, _blue],
    [_blue, _red, _red],
    [],
  ],
  answer: [(0, 2), (1, 0), (1, 2)],
);

/// Two crossing lines.
const _untangle = UntangleQuestion(
  step: 1,
  limitMs: 30000,
  lines: [(0, 1), (2, 3)],
  start: [(100, 100), (900, 900), (900, 100), (100, 900)],
  answer: [(100, 100), (900, 100), (900, 900), (100, 900)],
);

/// A battery between two lamps. One is turned away.
const _lamps = LampsQuestion(
  step: 1,
  limitMs: 30000,
  columns: 3,
  battery: 1,
  start: [2, 10, 4],
  answer: [2, 10, 8],
);

void main() {
  // Some tests open the game once for each step.
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  Future<List<Outcome>> ask(
    WidgetTester tester,
    Question question, {
    Size size = const Size(390, 844),
    VoidCallback? onDone,
  }) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final app = await openApp(
      tester,
      database,
      clock: DateTime.now,
      size: size,
    );
    final outcomes = <Outcome>[];
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app,
        child: MaterialApp(
          theme: buildTheme(),
          home: QuestionView(
            key: UniqueKey(),
            state: GameState(
              stage: GameStage.playing,
              question: question,
              number: 1,
              count: 8,
            ),
            onAnswer: outcomes.add,
            onDone: onDone ?? () {},
            onInterrupted: () {},
            onQuit: () {},
          ),
        ),
      ),
    );
    await play(tester, const Duration(milliseconds: 500));
    return outcomes;
  }

  for (final puzzle in Puzzle.values.where((one) => one.isOnlyPractice)) {
    testWidgets('${puzzle.key} can be solved by hand on every step', (
      tester,
    ) async {
      for (var step = firstStep; step <= lastStep; step++) {
        final question = makeQuestion(puzzle, step, 'by hand');
        final outcomes = await ask(
          tester,
          question,
          size: const Size(360, 640),
        );
        await giveAnswer(tester, question);
        expect(outcomes.single.right, isTrue, reason: '$question');
        expect(outcomes.single.puzzle, puzzle);
      }
    });

    testWidgets('a whole practice of ${puzzle.key} wins a medal', (
      tester,
    ) async {
      final database = memoryDatabase();
      addTearDown(database.close);
      final app = await openApp(
        tester,
        database,
        clock: TestClock(DateTime(2027, 1, 5, 20)).call,
        random: Random(3),
      );
      await press(tester, 'Practise');
      await press(tester, puzzle.area.title);
      await press(tester, puzzle.title);
      await tapSoon(tester, find.text('Go'));
      GameState state() => app.read(practiceGameProvider(puzzle));
      for (var i = 0; i < PracticeRun.length; i++) {
        final question = state().question;
        await giveAnswer(tester, question);
        await seeFeedback(tester, question, state);
      }
      expect(find.text('8 of 8 right'), findsOneWidget);
      expect(find.textContaining('medal!'), findsOneWidget);
      await play(tester, const Duration(seconds: 2));
      final saved = await database.loadProgress();
      expect(saved.bestPractice[puzzle], greaterThan(150));
    });
  }

  testWidgets('Colour flood counts moves, and stops after the last', (
    tester,
  ) async {
    final outcomes = await ask(tester, _flood);
    List<Tint> tiles() =>
        tester.widget<FloodView>(find.byType(FloodView)).tiles;
    // The colour that the corner already has is no move.
    await tapSpot(tester, 'Red');
    expect(find.text('4'), findsOneWidget);
    // A tap on a tile picks its colour.
    await tapPlace(tester, find.byType(FloodView), 2, (3, 3));
    expect(find.text('3'), findsOneWidget);
    expect(tiles().first, _blue);
    for (final tint in ['Red', 'Blue', 'Red']) {
      expect(outcomes, isEmpty);
      await tapSpot(tester, tint);
    }
    expect(outcomes.single.right, isFalse);
    // Then it plays the shortest answer, and shows its colours in order.
    expect(find.text('No moves left. It takes 3'), findsOneWidget);
    expect(
      find.bySemanticsLabel('The colours in order: blue, green, red'),
      findsOneWidget,
    );
    await play(tester, const Duration(milliseconds: 1100));
    expect(FloodQuestion.isSolved(tiles()), isTrue);
  });

  testWidgets('candies only go where they fit, and can go back', (
    tester,
  ) async {
    final outcomes = await ask(tester, _candy);
    CandyView view() => tester.widget(find.byType(CandyView));
    await tapSpot(tester, 'Jar 3,');
    expect(view().lifted, isEmpty);
    await tapSpot(tester, 'Jar 1,');
    expect(view().lifted, {1, 2});
    // The second jar is full, so the choice moves there.
    await tapSpot(tester, 'Jar 2,');
    expect(view().lifted, {4, 5});
    await tapSpot(tester, 'Jar 2, chosen');
    expect(view().lifted, isEmpty);
    await tapSpot(tester, 'Jar 1,');
    await tapSpot(tester, 'Jar 3,');
    expect(view().jars, [
      [0],
      [3, 4, 5],
      [1, 2],
    ]);
    // Undo takes back one move, and Start over all of them.
    await tapSpot(tester, 'Jar 1,');
    await tapSpot(tester, 'Jar 3,');
    expect(view().jars.first, [0]);
    await tester.tap(find.text('Undo'));
    await tester.pump();
    final start = [
      [0, 1, 2],
      [3, 4, 5],
      <int>[],
    ];
    expect(view().jars, start);
    await tapSpot(tester, 'Jar 1,');
    await tapSpot(tester, 'Jar 3,');
    expect(view().jars, isNot(start));
    await tester.tap(find.text('Start over'));
    await tester.pump();
    expect(view().jars, start);
    await giveAnswer(tester, _candy);
    expect(outcomes.single.right, isTrue);
  });

  testWidgets('a star only counts once the finger lets go', (tester) async {
    final outcomes = await ask(tester, _untangle);
    final box = tester.getRect(find.byType(UntangleView));
    Offset at(double x, double y) =>
        box.topLeft + UntangleView.toScreen(Offset(x, y), box.width);
    // Far from any star.
    await tester.dragFrom(at(500, 300), const Offset(80, 0));
    UntangleView view() => tester.widget(find.byType(UntangleView));
    expect(view().crossed, {0, 1});
    final finger = await tester.startGesture(at(900, 900));
    await finger.moveTo(at(700, 500));
    await finger.moveTo(at(500, 100));
    await tester.pump();
    expect(view().spots[1].dx, closeTo(500, 2));
    expect(view().crossed, isEmpty);
    expect(outcomes, isEmpty);
    await finger.up();
    await tester.pump();
    expect(outcomes.single.right, isTrue);
  });

  testWidgets('a star stays on the board', (tester) async {
    await ask(tester, _untangle);
    final box = tester.getRect(find.byType(UntangleView));
    await tester.dragFrom(
      box.topLeft + UntangleView.toScreen(const Offset(100, 100), box.width),
      const Offset(-300, -300),
    );
    await tester.pump();
    expect(
      tester.widget<UntangleView>(find.byType(UntangleView)).spots.first,
      Offset.zero,
    );
  });

  testWidgets('a wire turns a quarter with each tap', (tester) async {
    final outcomes = await ask(tester, _lamps);
    LampsView view() => tester.widget(find.byType(LampsView));
    await tapSpot(tester, 'Row 1, column 3, lamp, dark, open to the bottom');
    expect(view().turns, [0, 0, 1]);
    expect(outcomes.single.right, isTrue);
  });

  testWidgets('dark lamps light up when the time is over', (tester) async {
    final outcomes = await ask(tester, _lamps);
    // Turned past its place, it goes on round to the answer.
    await giveAnswer(tester, _lamps, right: false);
    await tester.pump();
    expect(outcomes.single.right, isFalse);
    expect(tester.widget<LampsView>(find.byType(LampsView)).turns, [0, 0, 1]);
    expect(find.textContaining('This lights every lamp'), findsOneWidget);
  });

  testWidgets('a tap leaves the right answer, but not at once', (tester) async {
    var doneCount = 0;
    await ask(tester, _lamps, onDone: () => doneCount++);
    await giveAnswer(tester, _lamps, right: false);
    await tester.tapAt(const Offset(200, 400));
    await play(tester, const Duration(milliseconds: 1500));
    expect(doneCount, 0);
    await tester.tapAt(const Offset(200, 400));
    await play(tester, const Duration(milliseconds: 300));
    expect(doneCount, 1);
  });

  test('every colour has its own mark', () {
    expect({for (final tint in Tint.values) tint.mark}, hasLength(6));
    expect({for (final tint in Tint.values) tint.colour}, hasLength(6));
  });
}
