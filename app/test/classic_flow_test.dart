import 'dart:math';

import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/flow/classic_game.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/screens/classic/round_header.dart';
import 'package:brain_crown/screens/classic/round_view.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_tester.dart';

void main() {
  final clock = TestClock(DateTime(2027, 1, 5, 20));

  Future<ProviderContainer> openClassic(WidgetTester tester) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final app = await openApp(
      tester,
      database,
      clock: clock.call,
      random: Random(5),
    );
    await press(tester, 'Play Classic');
    await press(tester, 'Start');
    return app;
  }

  double leftMs(WidgetTester tester) =>
      tester.widget<RoundHeader>(find.byType(RoundHeader)).leftMs.value;

  testWidgets('a day has four rounds and ends with the brain', (tester) async {
    final app = await openClassic(tester);
    final before = app.read(progressProvider);
    ClassicState state() => app.read(classicGameProvider);

    for (final (place, exercise) in Exercise.values.indexed) {
      expect(find.text(exercise.title), findsOneWidget);
      await press(tester, 'Go');
      // Each round goes a little worse than the one before.
      await playClassicRound(tester, right: (index) => index % (6 - place) > 0);
      expect(state().stage, ClassicStage.score);
      final round = state().finished.last;
      expect(round.exercise, exercise);
      expect(round.rightCount, greaterThan(4));
      expect(round.wrongCount, greaterThan(0));
      await play(tester, const Duration(milliseconds: 1500));
      expect(find.text(roundCount(round)), findsOneWidget);
      if (place < 3) {
        await press(tester, 'Next: ${Exercise.values[place + 1].title}');
      }
    }
    await press(tester, 'See your brain');
    await play(tester, const Duration(seconds: 6));
    final brain = ClassicBrain(state().finished);
    expect(
      find.text('${withComma(brain.total)} of 4,000 points'),
      findsOneWidget,
    );
    // It is only there to try, so nothing is saved.
    expect(app.read(progressProvider), same(before));

    await press(tester, 'Play again');
    expect(find.text('Highest ball'), findsOneWidget);
    expect(state().finished, isEmpty);
  });

  testWidgets('a tap skips the show at the end', (tester) async {
    final app = await openClassic(tester);
    final game = app.read(classicGameProvider.notifier);
    for (final exercise in Exercise.values) {
      game.finish(ClassicRound.start(exercise).after(right: true));
    }
    game.next();
    await play(tester, const Duration(milliseconds: 900));
    expect(find.text('Play again').hitTestable(), findsNothing);
    await tester.tapAt(const Offset(200, 300));
    await play(tester, const Duration(milliseconds: 1100));
    expect(find.text('Play again').hitTestable(), findsOneWidget);
  });

  testWidgets('the time stands still while the player is asked to stop', (
    tester,
  ) async {
    final app = await openClassic(tester);
    await press(tester, 'Go');
    await play(tester, const Duration(seconds: 2));
    final task = classicTask(tester);
    await tapSoon(tester, find.byTooltip('Stop'));
    final left = leftMs(tester);
    await play(tester, const Duration(seconds: 5));
    expect(leftMs(tester), closeTo(left, 60));
    await press(tester, 'Keep playing');
    expect(leftMs(tester), closeTo(left, 1200));
    // They could have looked at the old question for too long.
    expect(classicTask(tester), isNot(task));

    await tapSoon(tester, find.byTooltip('Stop'));
    await press(tester, 'Stop');
    expect(find.text('Play Classic'), findsOneWidget);
    expect(app.read(classicGameProvider).stage, ClassicStage.start);
  });

  testWidgets('leaving the app stops the time', (tester) async {
    await openClassic(tester);
    await press(tester, 'Go');
    await play(tester, const Duration(seconds: 2));
    final left = leftMs(tester);
    await leaveAndReturn(tester);
    await play(tester, const Duration(seconds: 4));
    expect(leftMs(tester), closeTo(left, 60));
    expect(find.text('Stop for now?'), findsOneWidget);
    await press(tester, 'Keep playing');
    await giveClassicAnswer(tester);
    await play(tester, const Duration(milliseconds: 300));
    expect(
      tester.widget<RoundHeader>(find.byType(RoundHeader)).round.rightCount,
      1,
    );
  });

  testWidgets('a tap after an answer brings the next question sooner', (
    tester,
  ) async {
    await openClassic(tester);
    await press(tester, 'Go');
    final task = classicTask(tester);
    await giveClassicAnswer(tester, right: false);
    await play(tester, const Duration(milliseconds: 450));
    expect(classicTask(tester), task);
    await tester.tapAt(const Offset(200, 500));
    await play(tester, const Duration(milliseconds: 250));
    expect(classicTask(tester), isNot(task));
    expect(find.byType(RoundView), findsOneWidget);
  });

  testWidgets('a round of only wrong answers still ends', (tester) async {
    final app = await openClassic(tester);
    await press(tester, 'Go');
    while (isClassicOpen(tester)) {
      final task = classicTask(tester);
      await giveClassicAnswer(tester, right: false);
      await playUntil(
        tester,
        () => !isClassicOpen(tester) || classicTask(tester) != task,
      );
    }
    await play(tester, const Duration(seconds: 3));
    expect(app.read(classicGameProvider).finished.single.score, 0);
    expect(find.text('It gets easier with practice'), findsOneWidget);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
