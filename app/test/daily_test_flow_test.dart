import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/flow/daily_game.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_tester.dart';

final _day = Day(2027, 1, 5);

void main() {
  late TestClock clock;

  setUp(() => clock = TestClock(DateTime(2027, 1, 5, 20)));

  GameState state(ProviderContainer app) => app.read(dailyGameProvider);

  testWidgets('a whole test ends at the brain, which survives a restart', (
    tester,
  ) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final app = await openApp(tester, database, clock: clock.call);
    await tester.tap(find.text('Start today’s test'));
    await play(tester, const Duration(milliseconds: 500));

    // Every Logic answer right, and one wrong in each other area.
    await answerDaily(
      tester,
      app,
      until: DailyTest.length,
      right: (index) => index < 5 || index % 5 != 0,
    );
    await play(tester, const Duration(seconds: 4));
    expect(find.text('You’re a Logic brain'), findsOneWidget);
    expect(find.textContaining('% overall, Junior level'), findsOneWidget);

    final progress = app.read(progressProvider);
    final result = progress.results[_day]!;
    expect(result.scores[Area.logic], closeTo(100, 0.5));
    expect(result.scores[Area.memory], closeTo(90, 0.5));
    expect(result.crown, Area.logic);
    expect(progress.areas[Area.logic]!.growth, closeTo(4, 0.05));
    expect(progress.areas[Area.logic]!.step, 3);
    expect(progress.streak.current, 1);
    expect(progress.badges.keys, contains(Badge.firstLight));

    await tester.ensureVisible(find.text('Back to home'));
    await tester.tap(find.text('Back to home'));
    await play(tester, const Duration(milliseconds: 500));
    expect(find.text('See today’s brain'), findsOneWidget);
    // The number counts up while the brain fills with light.
    await play(tester, const Duration(milliseconds: 1200));
    expect(find.text('Your brain is 3% lit'), findsOneWidget);

    // Open the same save file again.
    await closeApp(tester);
    final reopened = await openApp(tester, database, clock: clock.call);
    final saved = reopened.read(progressProvider);
    expect(find.text('See today’s brain'), findsOneWidget);
    expect(find.text('Your brain is 3% lit'), findsOneWidget);
    expect(saved.results[_day]!.scores, result.scores);
    expect(saved.areas[Area.logic]!.step, 3);
    expect(saved.streak.current, 1);
    expect(saved.badges, progress.badges);
    expect(saved.quickRun, progress.quickRun);
    expect(saved.run, isNull);
  });

  testWidgets('leaving the app swaps the question once, then counts as wrong', (
    tester,
  ) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final app = await openApp(tester, database, clock: clock.call);
    await tester.tap(find.text('Start today’s test'));
    await play(tester, const Duration(milliseconds: 500));
    await answerDaily(tester, app, until: 1);

    final before = state(app).question.describe();
    expect(before, DailyTest.questionAt(_day, 1).describe());
    await leaveAndReturn(tester);
    expect(state(app).stage, GameStage.waiting);
    expect(find.textContaining('we swapped it'), findsOneWidget);
    expect(
      state(app).question.describe(),
      DailyTest.questionAt(_day, 1, replacement: 1).describe(),
    );
    await answerDaily(tester, app, until: 2);

    await leaveAndReturn(tester);
    expect(find.textContaining('it counted as wrong'), findsOneWidget);
    final outcomes = app.read(progressProvider).run!.outcomes;
    expect(outcomes, hasLength(3));
    expect(outcomes.last.right, isFalse);
    expect(state(app).number, 4);
  });

  testWidgets('closing the app mid-question continues at the next one', (
    tester,
  ) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final app = await openApp(tester, database, clock: clock.call);
    await tester.tap(find.text('Start today’s test'));
    await play(tester, const Duration(milliseconds: 500));
    await answerDaily(tester, app, until: 2);
    expect(state(app).stage, GameStage.playing);

    // The phone kills the app with question 3 on screen.
    await closeApp(tester);
    final reopened = await openApp(tester, database, clock: clock.call);
    expect(find.text('2 of 20 questions done'), findsOneWidget);
    expect(reopened.read(progressProvider).run!.replacedIndex, 2);
    await tester.tap(find.text('Continue today’s test'));
    await play(tester, const Duration(milliseconds: 500));
    expect(
      state(reopened).question.describe(),
      DailyTest.questionAt(_day, 2, replacement: 1).describe(),
    );
    await answerDaily(tester, reopened, until: 4);

    // It happens again, in the last question of the first puzzle. The swap is
    // used, so the player hears that the question counted as wrong.
    await closeApp(tester);
    final last = await openApp(tester, database, clock: clock.call);
    expect(find.text('5 of 20 questions done'), findsOneWidget);
    await tester.tap(find.text('Continue today’s test'));
    await play(tester, const Duration(milliseconds: 500));
    expect(find.textContaining('it counted as wrong'), findsOneWidget);
    expect(find.text('Next: Calculation, question 1 of 5'), findsOneWidget);
    // A new puzzle still starts with its rule.
    await tester.tap(find.text('Continue'));
    await play(tester, const Duration(milliseconds: 500));
    expect(state(last).stage, GameStage.intro);
    await tapSoon(tester, find.text('Go'));
    expect(state(last).stage, GameStage.playing);
  });

  testWidgets('an unfinished test is dropped at midnight', (tester) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final app = await openApp(tester, database, clock: clock.call);
    await tester.tap(find.text('Start today’s test'));
    await play(tester, const Duration(milliseconds: 500));
    await answerDaily(tester, app, until: 2);
    await closeApp(tester);

    clock.now = DateTime(2027, 1, 6, 0, 1);
    final next = await openApp(tester, database, clock: clock.call);
    expect(find.text('Start today’s test'), findsOneWidget);
    await tester.tap(find.text('Start today’s test'));
    await play(tester, const Duration(milliseconds: 500));
    expect(next.read(dailyGameProvider.notifier).day, Day(2027, 1, 6));
  });

  testWidgets('a test that is still open can be finished after midnight', (
    tester,
  ) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    clock.now = DateTime(2027, 1, 5, 23, 58);
    final app = await openApp(tester, database, clock: clock.call);
    await tester.tap(find.text('Start today’s test'));
    await play(tester, const Duration(milliseconds: 500));
    await answerDaily(tester, app, until: 6);
    clock.now = DateTime(2027, 1, 6, 0, 1);
    await answerDaily(tester, app, until: DailyTest.length);
    await play(tester, const Duration(seconds: 4));
    expect(app.read(progressProvider).results.keys, [_day]);
    await tester.ensureVisible(find.text('Back to home'));
    await tester.tap(find.text('Back to home'));
    await play(tester, const Duration(milliseconds: 500));
    expect(find.text('Start today’s test'), findsOneWidget);
  });

  testWidgets('running out of time counts as wrong', (tester) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final app = await openApp(tester, database, clock: clock.call);
    await tester.tap(find.text('Start today’s test'));
    await play(tester, const Duration(milliseconds: 500));
    await tester.tap(find.text('Go'));
    await play(tester, const Duration(milliseconds: 12200));
    expect(find.textContaining('Time’s up'), findsOneWidget);
    final outcome = app.read(progressProvider).run!.outcomes.single;
    expect(outcome.right, isFalse);
    expect(outcome.usedMs, outcome.limitMs);
  });

  testWidgets('the X asks first, then uses up the open question', (
    tester,
  ) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final app = await openApp(tester, database, clock: clock.call);
    await tester.tap(find.text('Start today’s test'));
    await play(tester, const Duration(milliseconds: 500));
    await tapSoon(tester, find.text('Go'));
    await tapSoon(tester, find.byTooltip('Stop'));
    await play(tester, const Duration(milliseconds: 500));
    await tester.tap(find.text('Keep playing'));
    await play(tester, const Duration(milliseconds: 500));
    expect(app.read(progressProvider).run!.replacedIndex, isNull);

    await tapSoon(tester, find.byTooltip('Stop'));
    await play(tester, const Duration(milliseconds: 500));
    await tester.tap(find.text('Stop'));
    await play(tester, const Duration(milliseconds: 500));
    expect(find.text('Start today’s test'), findsOneWidget);
    expect(app.read(progressProvider).run!.replacedIndex, 0);
  });
}
