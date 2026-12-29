import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/data/vibration.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/game_tester.dart';

void main() {
  late List<String> felt;

  setUp(() {
    felt = [];
    pretendVersion();
  });

  /// Opens the settings on a phone that writes down each vibration.
  Future<ProviderContainer> openSettings(WidgetTester tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      Vibration.channel,
      (call) async {
        felt.add(call.method);
        return null;
      },
    );
    final database = memoryDatabase();
    addTearDown(database.close);
    final app = await openApp(
      tester,
      database,
      clock: TestClock(DateTime(2027, 1, 5, 12)).call,
    );
    await tester.tap(find.byTooltip('Settings'));
    await play(tester, const Duration(seconds: 1));
    felt.clear();
    return app;
  }

  testWidgets('each answer has its own vibration', (tester) async {
    final app = await openSettings(tester);
    app.read(feedbackProvider)
      ..tap()
      ..right()
      ..wrong()
      ..thud();
    await tester.pump();
    expect(felt, ['tap', 'right', 'wrong', 'thud']);
    await closeApp(tester);
  });

  testWidgets('the switch turns it off, and shows it when it is back on', (
    tester,
  ) async {
    final app = await openSettings(tester);
    final vibration = find.widgetWithText(SwitchListTile, 'Vibration');
    await tester.tap(vibration);
    await tester.pump();
    app.read(feedbackProvider).right();
    await tester.pump();
    expect(felt, isEmpty);

    await tester.tap(vibration);
    await tester.pump();
    expect(felt, ['tap']);
    await closeApp(tester);
  });
}
