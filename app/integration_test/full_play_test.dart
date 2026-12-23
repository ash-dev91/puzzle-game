import 'package:brain_crown/app.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/flow/practice_game.dart';
import 'package:brain_crown/flow/welcome_game.dart';
import 'package:brain_crown/main.dart' as game;
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/support/game_tester.dart';

/// Plays the real game on a phone, with its own save file, sounds and light.
/// It needs a fresh install, and takes about three minutes.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('today’s test and a practice can be played to the end', (
    tester,
  ) async {
    await game.main();
    await play(tester, const Duration(seconds: 1));
    final app = ProviderScope.containerOf(
      tester.element(find.byType(BrainCrownApp)),
    );

    // A new player tries one easy question of each puzzle first.
    await tester.tap(find.text('Next'));
    await play(tester, const Duration(milliseconds: 300));
    await tester.tap(find.text('Next'));
    await play(tester, const Duration(milliseconds: 300));
    await tester.tap(find.text('Try one of each'));
    await play(tester, const Duration(milliseconds: 600));
    for (final _ in Area.values) {
      await tester.tap(find.text('Go'));
      await tester.pump();
      await giveAnswer(tester, app.read(welcomeGameProvider).question);
      await play(tester, const Duration(milliseconds: 1700));
    }
    await tester.tap(find.text('Go to my brain'));
    await play(tester, const Duration(milliseconds: 600));

    await tester.tap(find.text('Start today’s test'));
    await play(tester, const Duration(milliseconds: 600));
    await answerDaily(
      tester,
      app,
      until: DailyTest.length,
      right: (index) => index < 5 || index % 5 != 0,
    );
    await play(tester, const Duration(seconds: 5));
    expect(find.text('You’re a Logic brain'), findsOneWidget);
    await tester.ensureVisible(find.text('Back to home'));
    await tester.tap(find.text('Back to home'));
    await play(tester, const Duration(milliseconds: 600));
    expect(find.text('See today’s brain'), findsOneWidget);

    await tester.ensureVisible(find.text('Visual'));
    await tester.tap(find.text('Visual'));
    await play(tester, const Duration(milliseconds: 600));
    await tester.ensureVisible(find.text('Practise'));
    await tester.tap(find.text('Practise'));
    await play(tester, const Duration(milliseconds: 600));
    await tester.tap(find.text('Go'));
    await tester.pump();
    for (var i = 0; i < PracticeRun.length; i++) {
      await giveAnswer(
        tester,
        app.read(practiceGameProvider(Area.visual)).question,
      );
      await play(tester, const Duration(milliseconds: 1700));
    }
    expect(find.text('8 of 8 right'), findsOneWidget);

    // Everything also reached the save file.
    final saved = await app.read(databaseProvider).loadProgress();
    expect(saved.results, hasLength(1));
    expect(saved.bestPractice[Area.visual], greaterThan(200));
  }, timeout: const Timeout(Duration(minutes: 8)));
}
