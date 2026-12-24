import 'package:brain_crown/app.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/game_tester.dart';
import 'support/sample_player.dart';

/// What has to fit on a small phone.
void main() {
  setUpAll(loadFonts);

  Future<ProviderContainer> open(
    WidgetTester tester,
    String path, {
    double textScale = 1.3,
    bool isAllOpen = false,
  }) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final app = await openApp(
      tester,
      database,
      clock: TestClock(DateTime(2027, 1, 5, 20)).call,
      size: const Size(360, 640),
      textScale: textScale,
    );
    tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 24);
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
    if (isAllOpen) openAllExercises(app);
    app.read(routerProvider).go(path);
    await play(tester, const Duration(milliseconds: 1500));
    return app;
  }

  void expectAboveGo(WidgetTester tester, String rule) => expect(
    tester.getBottomLeft(find.text(rule)).dy,
    lessThan(
      tester
          .getTopLeft(
            find.ancestor(
              of: find.text('Go'),
              matching: find.byType(BigButton),
            ),
          )
          .dy,
    ),
  );

  // Ordinary phones: with three buttons below, and with a thin line.
  for (final (size, bars) in const [
    (Size(393, 851), FakeViewPadding(top: 24, bottom: 48)),
    (Size(360, 780), FakeViewPadding(top: 28, bottom: 16)),
  ]) {
    testWidgets('the home page fits on $size', (tester) async {
      final database = memoryDatabase();
      addTearDown(database.close);
      tester.view.viewPadding = bars;
      tester.view.padding = bars;
      await openApp(
        tester,
        database,
        clock: TestClock(DateTime(2027, 1, 5, 20)).call,
        size: size,
      );
      final page = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      expect(page.extentAfter, 0);
    });
  }

  for (final puzzle in Puzzle.values) {
    testWidgets('the rule of ${puzzle.key} is above Go', (tester) async {
      await open(tester, practiceRoute(puzzle));
      expectAboveGo(tester, ruleOf(puzzle));
    });
  }

  for (final exercise in Exercise.values) {
    testWidgets('the rule of ${exercise.key} is above Go', (tester) async {
      await open(
        tester,
        '/classic/exercises/${exercise.key}',
        isAllOpen: exercise.opensAt > 0,
      );
      expectAboveGo(tester, exercise.ruleAt(Level.junior));
    });
  }

  for (final path in [
    '/',
    '/practise',
    '/practise/logic',
    '/calendar',
    '/medals',
    '/challenge',
    '/settings',
    '/settings/privacy',
    '/classic',
    '/classic/exercises',
    '/classic/exercises/balls',
    practiceRoute(Puzzle.scales),
  ]) {
    testWidgets('every button on $path is large enough', (tester) async {
      final spoken = tester.ensureSemantics();
      await open(tester, path, textScale: 1);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      spoken.dispose();
    });
  }
}
