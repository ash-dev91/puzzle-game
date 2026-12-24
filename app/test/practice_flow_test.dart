import 'package:brain_crown/app.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/practice_game.dart';
import 'package:brain_crown/screens/practice_screen.dart';
import 'package:brain_crown/screens/puzzle/logic_board.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/game_tester.dart';

void main() {
  testWidgets('eight quick answers climb eight steps and fill the area once', (
    tester,
  ) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final clock = TestClock(DateTime(2027, 1, 5, 20));
    final app = await openApp(tester, database, clock: clock.call);

    Future<void> playEight({required bool right}) async {
      final questions = <String>{};
      for (var i = 0; i < PracticeRun.length; i++) {
        final question = app
            .read(practiceGameProvider(Puzzle.missing))
            .question;
        questions.add(question.describe());
        await giveAnswer(tester, question, right: right);
        await play(tester, const Duration(milliseconds: 2100));
      }
      expect(questions, hasLength(PracticeRun.length));
    }

    AreaProgress area() => app.read(progressProvider).areas[Area.calculation]!;

    await press(tester, 'Practise');
    await press(tester, 'Calculation');
    await play(tester, const Duration(milliseconds: 500));
    await tester.tap(find.text('Missing number'));
    await play(tester, const Duration(milliseconds: 500));
    await tapSoon(tester, find.text('Go'));
    await playEight(right: true);
    // The points count up.
    await play(tester, const Duration(milliseconds: 1100));
    expect(find.text('440'), findsOneWidget);
    expect(find.text('160 more points for gold'), findsOneWidget);
    expect(find.text('Next time starts harder, at step 10'), findsOneWidget);
    expect(area().step, 10);
    expect(area().growth, 1.5);

    expect(find.text('Calculation is now 1% lit'), findsOneWidget);

    await tester.tap(find.text('Play again'));
    await tester.pump();
    await playEight(right: false);
    expect(
      find.text('Only the first practice in Calculation each day adds light'),
      findsOneWidget,
    );
    expect(find.text('0 of 8 right'), findsOneWidget);
    expect(find.text('Next time starts easier, at step 2'), findsOneWidget);
    expect(area().step, 2);
    expect(area().highestStep, 10);
    expect(area().growth, 1.5);
    expect(
      app.read(progressProvider).bestPractice[Puzzle.missing],
      closeTo(440, 1),
    );

    await closeApp(tester);
    final saved = (await openApp(
      tester,
      database,
      clock: clock.call,
    )).read(progressProvider);
    expect(saved.areas[Area.calculation]!.step, 2);
    expect(saved.areas[Area.calculation]!.highestStep, 10);
    expect(saved.steps, {Puzzle.missing: 2});
    expect(saved.lastPractice[Area.calculation], Day(2027, 1, 5));
  });

  testWidgets('each puzzle follows the player by itself', (tester) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final app = await openApp(
      tester,
      database,
      clock: () => DateTime(2027, 1, 5, 20),
    );
    Future<int> start(Puzzle puzzle) async {
      final open = app.listen(practiceGameProvider(puzzle), (_, _) {});
      final step = open.read().question.step;
      open.close();
      await tester.pump();
      return step;
    }

    final keeper = app.read(progressProvider.notifier);
    expect(await start(Puzzle.scales), 2);
    keeper
      ..finishPractice(Puzzle.scales, const PracticeRun.start(8))
      ..finishPractice(Puzzle.sky, const PracticeRun.start(1));
    expect(await start(Puzzle.scales), 8);
    expect(await start(Puzzle.sky), 1);
    // A puzzle that is new to a good player starts in between.
    expect(await start(Puzzle.candy), 5);
    keeper.finishPractice(Puzzle.candy, const PracticeRun.start(3));
    expect(await start(Puzzle.candy), 3);
    expect(await start(Puzzle.scales), 8);
    app.read(routerProvider).go('/practise/logic');
    await play(tester, const Duration(seconds: 1));
    expect(find.textContaining('Step 8. Best'), findsOneWidget);
    expect(find.textContaining('Step 3. Best'), findsOneWidget);
    expect((await database.loadProgress()).steps, {
      Puzzle.scales: 8,
      Puzzle.candy: 3,
      Puzzle.sky: 1,
    });
  });

  testWidgets('a practice without a right answer leaves the light of the day', (
    tester,
  ) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final app = await openApp(
      tester,
      database,
      clock: () => DateTime(2027, 1, 5, 20),
    );
    final keeper = app.read(progressProvider.notifier);
    Outcome outcome({required bool right}) => Outcome(
      puzzle: Puzzle.shapes,
      step: 2,
      right: right,
      usedMs: 4000,
      limitMs: 10000,
    );
    PracticeRun run(int rightCount) =>
        [for (var i = 0; i < PracticeRun.length; i++) i < rightCount].fold(
          const PracticeRun.start(2),
          (run, right) => run.after(outcome(right: right)),
        );
    double growth() => app.read(progressProvider).areas[Area.memory]!.growth;

    keeper.finishPractice(Puzzle.shapes, run(0));
    expect(growth(), 0);
    expect(bestPractice(0), 'Best 0 points');
    keeper.finishPractice(Puzzle.shapes, run(4));
    expect(growth(), 0.75);
    keeper.finishPractice(Puzzle.shapes, run(8));
    expect(growth(), 0.75);
  });

  testWidgets('scrambled pictures change from one to the next', (tester) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final app = await openApp(
      tester,
      database,
      clock: () => DateTime(2027, 1, 5, 20),
    );
    final provider = practiceGameProvider(Puzzle.picture);
    final keep = app.listen(provider, (_, _) {});
    addTearDown(keep.close);
    final game = app.read(provider.notifier)..begin();
    final scenes = <Enum>[];
    for (var i = 0; i < PracticeRun.length; i++) {
      final question = app.read(provider).question;
      scenes.add(question.subject!);
      game
        ..answer(
          Outcome(
            puzzle: question.puzzle,
            step: question.step,
            right: true,
            usedMs: 4000,
            limitMs: question.limitMs,
          ),
        )
        ..next();
    }
    for (var i = 0; i + 5 <= scenes.length; i++) {
      expect(scenes.skip(i).take(5).toSet(), hasLength(5));
    }
  });

  testWidgets('the question waits, unseen, while the player is asked to stop', (
    tester,
  ) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final clock = TestClock(DateTime(2027, 1, 5, 20));
    final app = await openApp(tester, database, clock: clock.call);
    await press(tester, 'Practise');
    await press(tester, 'Logic');
    await press(tester, 'Balance the scales');
    await tapSoon(tester, find.text('Go'));
    GameState state() => app.read(practiceGameProvider(Puzzle.scales));
    bool isSeen() => tester
        .widget<Visibility>(
          find
              .ancestor(
                of: find.byType(LogicBoard),
                matching: find.byType(Visibility),
              )
              .first,
        )
        .visible;

    await tapSoon(tester, find.byTooltip('Stop'));
    await play(tester, const Duration(minutes: 1));
    expect(state().number, 1);
    expect(isSeen(), isFalse);
    await tester.tap(find.text('Keep playing'));
    await play(tester, const Duration(milliseconds: 500));
    expect(find.textContaining('Time’s up'), findsNothing);
    expect(isSeen(), isTrue);

    await giveAnswer(tester, state().question);
    expect(find.text('Right!'), findsOneWidget);
    await tester.tap(find.byTooltip('Stop'));
    await play(tester, const Duration(seconds: 10));
    expect(state().number, 1);
    await tester.tap(find.text('Keep playing'));
    await play(tester, const Duration(seconds: 2));
    expect(state().number, 2);
  });

  testWidgets('points are cut off, never rounded up', (tester) async {
    var run = const PracticeRun.start(4);
    for (var i = 0; i < PracticeRun.length; i++) {
      run = run.after(
        Outcome(
          puzzle: Puzzle.sky,
          step: run.step,
          right: i != 2,
          usedMs: 2970,
          limitMs: 6000,
        ),
      );
    }
    expect(run.score % 1, greaterThan(0.5));
    const before = AreaProgress(area: Area.visual);
    await tester.pumpWidget(
      MaterialApp(
        home: PracticeResult(
          puzzle: Puzzle.sky,
          summary: PracticeSummary(
            run: run,
            before: before,
            after: before.afterPractice(run, grows: true),
            bestBefore: 0,
            couldGrow: true,
          ),
          onPlayAgain: () {},
        ),
      ),
    );
    await play(tester, const Duration(seconds: 3));
    expect(find.text('${run.score.floor()}'), findsOneWidget);
    expect(find.textContaining('You won the'), findsOneWidget);
  });

  testWidgets('stopping a practice changes nothing', (tester) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final clock = TestClock(DateTime(2027, 1, 5, 20));
    final app = await openApp(tester, database, clock: clock.call);
    await press(tester, 'Practise');
    await press(tester, 'Memory');
    await play(tester, const Duration(milliseconds: 500));
    await tester.tap(find.text('Phone number'));
    await play(tester, const Duration(milliseconds: 500));
    await tapSoon(tester, find.text('Go'));
    await tapSoon(tester, find.byTooltip('Stop'));
    await play(tester, const Duration(milliseconds: 500));
    await tester.tap(find.text('Stop'));
    await play(tester, const Duration(milliseconds: 500));
    expect(find.text('Phone number'), findsOneWidget);
    expect(app.read(progressProvider).lastPractice, isEmpty);
  });
}
