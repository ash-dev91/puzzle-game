import 'package:brain_crown/app.dart';
import 'package:brain_crown/main.dart' as game;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/support/game_tester.dart';

/// Plays only a Classic day of the real game on a phone, in about four
/// minutes. It needs a fresh install.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a new player can play a Classic day', (tester) async {
    await game.main();
    await play(tester, const Duration(seconds: 1));
    await press(tester, 'Skip');
    await playClassicDay(
      tester,
      ProviderScope.containerOf(tester.element(find.byType(BrainCrownApp))),
    );
  }, timeout: const Timeout(Duration(minutes: 10)));
}
