import 'package:brain_crown/app.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/flow/challenge_game.dart';
import 'package:brain_crown/flow/classic_game.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/practice_game.dart';
import 'package:brain_crown/flow/welcome_game.dart';
import 'package:brain_crown/main.dart' as game;
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/support/game_tester.dart';

/// Plays the real game on a phone, with its own save file, sounds and light.
/// It needs a fresh install, and takes about eleven minutes.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a new player can play every puzzle', (tester) async {
    await game.main();
    await play(tester, const Duration(seconds: 1));
    final app = ProviderScope.containerOf(
      tester.element(find.byType(BrainCrownApp)),
    );

    Future<void> playQuestion(GameState Function() state) async {
      final question = state().question;
      await giveAnswer(tester, question);
      await seeFeedback(tester, question, state);
    }

    // A new player tries one easy question from each area first.
    await press(tester, 'Next');
    await press(tester, 'Next');
    await press(tester, 'Try one of each');
    for (final _ in Area.values) {
      await tapSoon(tester, find.text('Go'));
      await playQuestion(() => app.read(welcomeGameProvider));
    }
    await press(tester, 'Go to my brain');

    await press(tester, 'Start today’s test');
    await answerDaily(
      tester,
      app,
      until: DailyTest.length,
      right: (index) => index < 5 || index % 5 != 0,
    );
    await play(tester, const Duration(seconds: 5));
    expect(find.text('You’re a Logic brain'), findsOneWidget);
    await press(tester, 'Back to home');
    expect(find.text('See today’s brain'), findsOneWidget);

    await press(tester, 'Visual');
    await press(tester, 'Count what flies past');
    await tapSoon(tester, find.text('Go'));
    for (var i = 0; i < PracticeRun.length; i++) {
      await playQuestion(() => app.read(practiceGameProvider(Puzzle.sky)));
    }
    expect(find.text('8 of 8 right'), findsOneWidget);

    // A challenge with the four puzzles that today's test didn't have.
    final daily = TestSeed.day(app.read(progressProvider.notifier).today);
    final seed = [1, 2]
        .map(TestSeed.random)
        .firstWhere(
          (one) =>
              one.puzzleFor(Area.memory) != daily.puzzleFor(Area.memory) ||
              daily.rules != one.rules,
        );
    app.read(routerProvider).go('/challenge/play/$seed');
    await play(tester, const Duration(milliseconds: 600));
    final challenge = challengeGameProvider(seed);
    while (app.read(challenge).stage != GameStage.finished) {
      if (app.read(challenge).stage == GameStage.intro) {
        await tapSoon(tester, find.text('Go'));
      }
      await playQuestion(() => app.read(challenge));
    }
    await play(tester, const Duration(seconds: 5));

    // A Classic day. Every round goes a little worse than the one before.
    app.read(routerProvider).go('/');
    await play(tester, const Duration(seconds: 1));
    await press(tester, 'Play Classic');
    await press(tester, 'Start');
    for (final (place, exercise) in Exercise.values.indexed) {
      await press(tester, 'Go');
      await playClassicRound(tester, right: (index) => index % (6 - place) > 0);
      final round = app.read(classicGameProvider).finished.last;
      expect(round.exercise, exercise);
      expect(round.rightCount, greaterThan(3));
      await play(tester, const Duration(milliseconds: 1500));
      expect(find.text(roundCount(round)), findsOneWidget);
      if (place < Exercise.values.length - 1) {
        await press(tester, 'Next: ${Exercise.values[place + 1].title}');
      }
    }
    await press(tester, 'See your brain');
    await play(tester, const Duration(seconds: 7));
    expect(find.textContaining('of 4,000 points'), findsOneWidget);
    await press(tester, 'Back to home');
    expect(find.text('Play Classic'), findsOneWidget);

    // Everything also reached the save file.
    final saved = await app.read(databaseProvider).loadProgress();
    expect(saved.results, hasLength(1));
    expect(saved.bestPractice[Puzzle.sky], greaterThan(200));
    expect(saved.challenges[seed]!.overall, greaterThan(70));
  }, timeout: const Timeout(Duration(minutes: 20)));
}
