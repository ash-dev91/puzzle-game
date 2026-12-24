import 'package:brain_crown/app.dart';
import 'package:brain_crown/main.dart' as game;
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/support/game_tester.dart';
import '../test/support/sample_player.dart';

/// Plays a Classic day of the real game on a phone, and then a part of every
/// exercise that opens later, in about eight minutes. It needs a fresh install.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a new player can play a Classic day', (tester) async {
    await game.main();
    await play(tester, const Duration(seconds: 1));
    await press(tester, 'Skip');
    await press(tester, 'Go on without a name');
    final app = ProviderScope.containerOf(
      tester.element(find.byType(BrainCrownApp)),
    );
    await playClassicDay(tester, app);

    openAllExercises(app);
    for (final exercise in Exercise.values) {
      if (exercise.opensAt == 0) continue;
      app.read(routerProvider).go('/classic/exercises/${exercise.key}');
      await play(tester, const Duration(milliseconds: 900));
      expect(find.text(exercise.title), findsWidgets);
      await press(tester, 'Go');
      for (final right in [true, true, false, true]) {
        final task = classicTask(tester);
        await play(tester, const Duration(milliseconds: 1500));
        await giveClassicAnswer(tester, right: right);
        await playUntil(tester, () => classicTask(tester) != task);
      }
      await tapSoon(tester, find.byTooltip('Stop'));
      await press(tester, 'Stop');
      expect(find.text('All exercises'), findsOneWidget);
    }
  }, timeout: const Timeout(Duration(minutes: 20)));
}
