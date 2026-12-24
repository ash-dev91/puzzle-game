import 'dart:io';

import 'package:brain_crown/app.dart';
import 'package:brain_crown/data/database.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/flow/challenge_game.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/trial_game.dart';
import 'package:brain_crown/flow/welcome_game.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'support/game_tester.dart';

final _day = Day(2027, 1, 5);

void main() {
  late TestClock clock;

  setUp(() => clock = TestClock(DateTime(2027, 1, 5, 20)));

  AppDatabase newDatabase() {
    final database = memoryDatabase();
    addTearDown(database.close);
    return database;
  }

  /// Saves a player who is ready for the Master trial in Logic.
  Future<void> saveTrialReady(AppDatabase database) async {
    final progress = await database.loadProgress();
    await database.saveProgress(
      progress.copyWith(
        areas: {
          ...progress.areas,
          Area.logic: const AreaProgress(
            area: Area.logic,
            growth: 30,
            step: 5,
            highestStep: 5,
          ),
        },
      ),
    );
  }

  Future<void> playTrial(
    WidgetTester tester,
    ProviderContainer app, {
    required int rightCount,
  }) async {
    for (var i = 0; i < Trial.length; i++) {
      // Three questions from one puzzle of the area, and two from the other.
      if (i == 0 || i == 3) await press(tester, 'Go');
      final question = app.read(trialGameProvider(Area.logic)).question;
      expect(question.step, 6);
      await giveAnswer(tester, question, right: i < rightCount);
      await play(tester, const Duration(milliseconds: 2100));
    }
    await play(tester, const Duration(seconds: 2));
  }

  AreaProgress logic(ProviderContainer app) =>
      app.read(progressProvider).areas[Area.logic]!;

  testWidgets('passing a trial gives the new level, and it is saved', (
    tester,
  ) async {
    final database = newDatabase();
    await saveTrialReady(database);
    final app = await openApp(tester, database, clock: clock.call);
    expect(find.text('Trial open'), findsOneWidget);
    await press(tester, 'Practise');
    await press(tester, 'Logic');
    await press(tester, 'Take the Master trial');
    await playTrial(tester, app, rightCount: 4);
    expect(find.text('Logic Master'), findsOneWidget);
    expect(logic(app).level, Level.master);
    await press(tester, 'Continue');
    expect(find.text('Master level, 30% lit'), findsOneWidget);

    await closeApp(tester);
    final reopened = await openApp(tester, database, clock: clock.call);
    expect(logic(reopened).level, Level.master);
    expect(logic(reopened).trialResting, isFalse);
  });

  testWidgets('a failed trial opens again after one practice', (tester) async {
    final database = newDatabase();
    await saveTrialReady(database);
    final app = await openApp(tester, database, clock: clock.call);
    app.read(routerProvider).go('/practise/logic/trial');
    await play(tester, const Duration(milliseconds: 500));
    await playTrial(tester, app, rightCount: 3);
    expect(find.text('Not this time'), findsOneWidget);
    await press(tester, 'Back to Logic');
    expect(find.textContaining('opens again after'), findsOneWidget);
    expect(logic(app).openTrial, isNull);

    app
        .read(progressProvider.notifier)
        .finishPractice(Puzzle.scales, const PracticeRun.start(5));
    await play(tester, const Duration(milliseconds: 100));
    expect(find.text('Take the Master trial'), findsOneWidget);
  });

  testWidgets('closing the game in a trial counts as failed', (tester) async {
    final database = newDatabase();
    await saveTrialReady(database);
    final app = await openApp(tester, database, clock: clock.call);
    app.read(routerProvider).go('/practise/logic/trial');
    await play(tester, const Duration(milliseconds: 500));
    await press(tester, 'Go');
    await closeApp(tester);
    final reopened = await openApp(tester, database, clock: clock.call);
    expect(logic(reopened).openTrial, isNull);
    expect(logic(reopened).level, Level.junior);
  });

  Future<void> playChallenge(
    WidgetTester tester,
    ProviderContainer app,
    TestSeed seed, {
    required bool Function(int index) right,
  }) async {
    for (var i = 0; i < DailyTest.length; i++) {
      GameState state() => app.read(challengeGameProvider(seed));
      if (state().stage == GameStage.intro) await press(tester, 'Go');
      expect(
        state().question.describe(),
        DailyTest.questionFor(seed, i).describe(),
      );
      final question = state().question;
      await giveAnswer(tester, question, right: right(i));
      await seeFeedback(tester, question, state);
    }
    await play(tester, const Duration(seconds: 5));
  }

  testWidgets('two friends play the same new challenge and compare', (
    tester,
  ) async {
    // The first friend makes a challenge.
    final firstShare = TestSharer();
    final firstDatabase = newDatabase();
    final first = await openApp(
      tester,
      firstDatabase,
      clock: clock.call,
      sharer: firstShare,
    );
    await press(tester, 'Challenge');
    await press(tester, 'Play a new test');
    final seed = TestSeed.parse(
      first
          .read(routerProvider)
          .routerDelegate
          .currentConfiguration
          .uri
          .pathSegments
          .last,
    );
    expect(seed.day, isNull);
    await playChallenge(tester, first, seed, right: (i) => i % 5 != 4);
    await press(tester, 'Challenge');
    final code = firstShare.lastCode;
    expect(code.seed, seed);
    expect(first.read(progressProvider).growth, 0);
    expect(first.read(progressProvider).streak.current, 0);
    expect(first.read(progressProvider).results, isEmpty);
    await closeApp(tester);

    // The second friend types the code and does better.
    final secondShare = TestSharer();
    final second = await openApp(
      tester,
      newDatabase(),
      clock: clock.call,
      sharer: secondShare,
    );
    await press(tester, 'Challenge');
    await tester.enterText(find.byType(TextField), '$code'.toLowerCase());
    await press(tester, 'Use this code');
    await playChallenge(tester, second, seed, right: (_) => true);
    await press(tester, 'Compare with your friend');
    expect(find.text('You win'), findsOneWidget);
    expect(find.text('${Duel.overall(code.scores)}%'), findsWidgets);
    await press(tester, 'Send your code back');
    final answer = secondShare.lastCode;
    expect(answer.seed, seed);
    await closeApp(tester);

    // The first friend pastes the whole message, and sees both brains without
    // playing again.
    await openApp(tester, firstDatabase, clock: clock.call);
    await press(tester, 'Challenge');
    expect(
      tester.getSemantics(find.byType(TextField)).label,
      contains('Your friend’s code'),
    );
    await tester.enterText(find.byType(TextField), secondShare.texts.last);
    await press(tester, 'Use this code');
    expect(find.text('Your friend wins'), findsOneWidget);
  });

  testWidgets('a code for today plays the daily test, which counts', (
    tester,
  ) async {
    final code = ChallengeCode(
      seed: TestSeed.day(_day),
      scores: {for (final area in Area.values) area: 40},
    );
    final app = await openApp(tester, newDatabase(), clock: clock.call);
    await press(tester, 'Challenge');
    await tester.enterText(find.byType(TextField), '$code');
    await press(tester, 'Use this code');
    await answerDaily(tester, app, until: DailyTest.length);
    await play(tester, const Duration(seconds: 5));
    expect(app.read(progressProvider).streak.current, 1);
    await press(tester, 'Compare with your friend');
    expect(find.text('You win'), findsOneWidget);
  });

  testWidgets('a code for tomorrow has to wait', (tester) async {
    final code = ChallengeCode(
      seed: TestSeed.day(_day + 1),
      scores: {for (final area in Area.values) area: 50},
    );
    await openApp(tester, newDatabase(), clock: clock.call);
    await press(tester, 'Challenge');
    await tester.enterText(find.byType(TextField), '$code');
    await press(tester, 'Use this code');
    expect(find.textContaining('That test is for 6 January'), findsOneWidget);
  });

  testWidgets('the welcome pages show once and lead to the first test', (
    tester,
  ) async {
    final database = newDatabase();
    final app = await openApp(
      tester,
      database,
      clock: clock.call,
      isWelcomed: false,
    );
    await press(tester, 'Next');
    await press(tester, 'Next');
    await press(tester, 'Try one of each');
    for (final area in Area.values) {
      await press(tester, 'Go');
      final question = app.read(welcomeGameProvider).question;
      expect((question.area, question.step), (area, 1));
      await giveAnswer(tester, question, right: area != Area.memory);
      await play(tester, const Duration(milliseconds: 2100));
    }
    await press(tester, 'Go to my brain');
    await press(tester, 'Go on without a name');
    expect(find.text('Start today’s test'), findsOneWidget);
    expect(app.read(progressProvider).growth, 0);

    await closeApp(tester);
    await openApp(tester, database, clock: clock.call, isWelcomed: false);
    expect(find.text('Start today’s test'), findsOneWidget);
  });

  testWidgets('a reminder comes back at the time the player chose', (
    tester,
  ) async {
    final database = newDatabase();
    final app = await openApp(tester, database, clock: clock.call);
    await tester.tap(find.byTooltip('Settings'));
    await play(tester, const Duration(seconds: 1));
    await press(tester, 'Daily reminder');
    expect(find.text('7:00 PM'), findsOneWidget);
    app.read(settingsProvider.notifier).turnReminder(8 * 60 + 30);
    await press(tester, 'Daily reminder');
    expect(app.read(settingsProvider).reminder, isNull);

    await closeApp(tester);
    await openApp(tester, database, clock: clock.call);
    await tester.tap(find.byTooltip('Settings'));
    await play(tester, const Duration(seconds: 1));
    await press(tester, 'Daily reminder');
    expect(find.text('8:30 AM'), findsOneWidget);
  });

  testWidgets('erasing leaves a new player and an empty save file', (
    tester,
  ) async {
    final database = newDatabase();
    await saveTrialReady(database);
    final app = await openApp(tester, database, clock: clock.call);
    app.read(settingsProvider.notifier).turnReminder(600);
    await tester.tap(find.byTooltip('Settings'));
    await play(tester, const Duration(seconds: 1));
    await tester.scrollUntilVisible(find.text('Erase my data'), 200);
    await press(tester, 'Erase my data');
    await press(tester, 'Erase');
    expect(find.text('Skip'), findsOneWidget);
    expect(app.read(progressProvider).growth, 0);
    expect(app.read(settingsProvider).reminder, isNull);

    await closeApp(tester);
    final reopened = await openApp(
      tester,
      database,
      clock: clock.call,
      isWelcomed: false,
    );
    expect(logic(reopened).growth, 0);
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('a save file from the first test build still opens', (
    tester,
  ) async {
    final bytes = File('test/saved/progress_v1.sqlite').readAsBytesSync();
    final folder = Directory.systemTemp.createTempSync('brain_crown');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/save.sqlite')..writeAsBytesSync(bytes);
    final database = AppDatabase(NativeDatabase(file));
    addTearDown(database.close);
    clock.now = DateTime(2026, 12, 23, 20);

    final app = await openApp(
      tester,
      database,
      clock: clock.call,
      isWelcomed: false,
    );
    final progress = app.read(progressProvider);
    // A player with saved answers doesn't need the welcome pages.
    expect(find.text('See today’s brain'), findsOneWidget);
    expect(progress.streak.current, 1);
    expect(logic(app).growth, 4);
    expect(progress.bestPractice[Puzzle.sky], closeTo(311, 1));
    expect(progress.challenges, isEmpty);
    // Practice goes on at the step of the last answer.
    final last = (await database.loadLog()).answers
        .lastWhere(
          (one) => one.mode == 'practice' && one.outcome.puzzle == Puzzle.sky,
        )
        .outcome;
    expect(progress.steps, {
      Puzzle.sky: last.right ? last.step : last.step - 1,
    });

    // The newer tables work too.
    const seed = TestSeed.random(7);
    await database.saveChallenge(seed, progress.results.values.first);
    final again = await database.loadProgress();
    expect(again.challenges.keys, [seed]);
    expect(progress.classic.days, isEmpty);
    final round = ClassicRound.start(Exercise.web).after(right: true).result;
    app
        .read(progressProvider.notifier)
        .finishRound(round, day: Day(2026, 12, 23));
    final saved = await database.loadProgress();
    expect(saved.classic.bestOf(Exercise.web, Level.junior), round.score);
    expect(saved.classic.skills, app.read(progressProvider).classic.skills);
    // Rounds from before skills were saved count too.
    await database.delete(database.classicSkillRows).go();
    final replayed = await database.loadProgress();
    expect(replayed.classic.skills, saved.classic.skills);
  });

  testWidgets('a test player can send every answer', (tester) async {
    final sharer = TestSharer();
    final app = await openApp(
      tester,
      newDatabase(),
      clock: clock.call,
      sharer: sharer,
      isTestBuild: true,
    );
    app.read(routerProvider).go('/test');
    await play(tester, const Duration(milliseconds: 300));
    await answerDaily(tester, app, until: DailyTest.length);
    app.read(routerProvider).go('/settings');
    await play(tester, const Duration(milliseconds: 600));
    await press(tester, 'Send my results');

    final log = PlayerLog.parse('${sharer.logs.single}');
    expect(log.answers, hasLength(DailyTest.length));
    final saved = app.read(progressProvider).results[_day]!;
    expect(log.results[_day]!.scores, saved.scores);
  });

  testWidgets('players of the finished game don’t see it', (tester) async {
    final app = await openApp(tester, newDatabase(), clock: clock.call);
    app.read(routerProvider).go('/settings');
    await play(tester, const Duration(milliseconds: 600));
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Send my results'), findsNothing);
  });

  testWidgets('sharing the picture gives a PNG', (tester) async {
    final database = newDatabase();
    final sharer = TestSharer();
    final app = await openApp(
      tester,
      database,
      clock: clock.call,
      sharer: sharer,
    );
    final keeper = app.read(progressProvider.notifier);
    app.read(routerProvider).go('/test');
    await play(tester, const Duration(milliseconds: 300));
    await answerDaily(tester, app, until: DailyTest.length);
    await play(tester, const Duration(seconds: 5));
    expect(keeper.today, _day);
    await tester.ensureVisible(find.text('Share'));
    await tester.runAsync(() async {
      await tester.tap(find.text('Share'));
      for (var i = 0; i < 100 && sharer.pictures.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    expect(sharer.pictures.single.take(4), [0x89, 0x50, 0x4E, 0x47]);
  });
}
