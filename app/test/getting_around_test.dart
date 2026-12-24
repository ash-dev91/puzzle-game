import 'package:brain_crown/app.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/game_tester.dart';
import 'support/sample_player.dart';

void main() {
  testWidgets('Back on an area goes to the four areas', (tester) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final app = await openApp(tester, database, clock: () => _evening);
    await press(tester, 'Practise');
    await press(tester, 'Memory');
    expect(app.read(routerProvider).state.uri.path, '/practise/memory');
    await tester.tap(find.byType(BackButton));
    await play(tester, const Duration(milliseconds: 600));
    expect(app.read(routerProvider).state.uri.path, '/practise');
  });

  testWidgets('an arrow leads to what is below', (tester) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final app = await openApp(
      tester,
      database,
      clock: () => _evening,
      size: const Size(360, 640),
      textScale: 1.3,
    );
    app.read(routerProvider).go('/medals');
    await play(tester, const Duration(milliseconds: 900));
    final arrow = find.byIcon(Icons.keyboard_arrow_down_rounded);
    final page = tester
        .state<ScrollableState>(find.byType(Scrollable).last)
        .position;
    double shown() => tester
        .widget<AnimatedOpacity>(
          find
              .ancestor(of: arrow, matching: find.byType(AnimatedOpacity))
              .first,
        )
        .opacity;
    expect(shown(), 1);
    for (var taps = 0; page.extentAfter > 0 && taps < 20; taps++) {
      await tester.tap(arrow);
      await play(tester, const Duration(milliseconds: 600));
    }
    expect(page.extentAfter, 0);
    expect(shown(), 0);
  });

  testWidgets('a streak that ended leaves the best one on the home page', (
    tester,
  ) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final progress = weekOfProgress();
    await saveProgress(database, progress);
    await openApp(tester, database, clock: () => DateTime(2027, 2, 5, 20));
    expect(find.textContaining('-day streak'), findsNothing);
    expect(
      find.text('Best streak: ${progress.streak.best} days'),
      findsOneWidget,
    );
  });

  testWidgets('the clock of the phone is dark on the wall and light on the '
      'board', (tester) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final progress = weekOfProgress();
    await saveProgress(database, progress);
    final app = await openApp(tester, database, clock: () => _evening);
    Brightness? clock() => SystemChrome.latestStyle?.statusBarIconBrightness;
    expect(clock(), Brightness.light);
    final played = progress.results.keys.last;
    app.read(routerProvider).go('/result/$played');
    await play(tester, const Duration(seconds: 1));
    expect(find.text('Back to home'), findsOneWidget);
    expect(clock(), Brightness.dark);
    app.read(routerProvider).go('/practise/${Area.logic.key}');
    await play(tester, const Duration(seconds: 1));
    expect(clock(), Brightness.light);
  });
}

final _evening = DateTime(2027, 1, 5, 20);
