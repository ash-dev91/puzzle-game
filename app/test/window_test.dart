import 'package:brain_crown/app.dart';
import 'package:brain_crown/drawing/burst.dart';
import 'package:brain_crown/drawing/classic/balls_view.dart';
import 'package:brain_crown/drawing/scales_view.dart';
import 'package:brain_crown/flow/practice_game.dart';
import 'package:brain_crown/screens/classic/round_view.dart';
import 'package:brain_crown/screens/puzzle/question_view.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/upright.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/game_tester.dart';

const _phone = Size(390, 844);
const _tablet = Size(800, 1280);
const _halfScreen = Size(390, 420);

/// How the game gets along with tablets, folding phones and small windows.
/// The pages themselves are in screens_test.dart.
void main() {
  Future<ProviderContainer> open(WidgetTester tester, Size size) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    return await openApp(
      tester,
      database,
      clock: TestClock(DateTime(2027, 1, 5, 20)).call,
      size: size,
    );
  }

  testWidgets('phones stay upright and large screens turn', (tester) async {
    final asked = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemChrome.setPreferredOrientations') {
          asked.add(call.arguments);
        }
        return null;
      },
    );
    addTearDown(tester.view.reset);
    addTearDown(tester.view.display.reset);
    // The game's window can be narrower than the screen.
    void show(Size screen, [Size? window]) {
      tester.view.display
        ..devicePixelRatio = 2
        ..size = screen * 2;
      tester.view.physicalSize = (window ?? screen) * 2;
    }

    const upright = ['DeviceOrientation.portraitUp'];
    // The size is not known yet.
    tester.view.devicePixelRatio = 2;
    show(Size.zero);
    keepPhonesUpright();
    expect(asked, isEmpty);
    show(_phone.flipped);
    expect(asked, [upright]);
    show(_phone);
    expect(asked, [upright]);
    // The phone unfolds. Android first shows a game that wants to be upright in
    // a narrow window, with black on both sides.
    show(const Size(884, 851), const Size(568, 851));
    expect(asked, [upright, isEmpty]);
    show(const Size(884, 851));
    expect(asked, [upright, isEmpty]);
    // The phone folds again.
    show(_phone);
    expect(asked, [upright, isEmpty, upright]);
  });

  testWidgets('a puzzle goes on when the window changes', (tester) async {
    final app = await open(tester, _tablet);
    app.read(routerProvider).go(practiceRoute(Puzzle.scales));
    await play(tester, const Duration(seconds: 1));
    await tapSoon(tester, find.text('Go'));
    final game = practiceGameProvider(Puzzle.scales);
    for (final size in [_tablet.flipped, _halfScreen, _phone, _tablet]) {
      final question = app.read(game).question;
      final number = app.read(game).number;
      await play(tester, const Duration(milliseconds: 500));
      final view = tester.state(find.byType(QuestionView).last);
      tester.view.physicalSize = size;
      await play(tester, const Duration(milliseconds: 200));
      expect(tester.state(find.byType(QuestionView).last), view);
      expect(app.read(game).question, question);
      await giveAnswer(tester, question);
      await tester.pump();
      expect(find.text('Right!'), findsOneWidget);
      await seeFeedback(tester, question, () => app.read(game));
      expect(app.read(game).number, number + 1);
    }
  });

  testWidgets('a small window shows a whole puzzle', (tester) async {
    final app = await open(tester, _halfScreen);
    app.read(routerProvider).go(practiceRoute(Puzzle.scales));
    await play(tester, const Duration(seconds: 1));
    await tapSoon(tester, find.text('Go'));
    await play(tester, const Duration(milliseconds: 500));
    final picture = tester.getRect(find.byType(ScalesView).first);
    expect(picture.width, greaterThan(70));
    expect(picture.bottom, lessThan(_halfScreen.height));
  });

  testWidgets('the sparks fly from the winner in a small window', (
    tester,
  ) async {
    final app = await open(tester, _halfScreen);
    app.read(routerProvider).go('/classic/exercises/balls');
    await play(tester, const Duration(seconds: 1));
    await tapSoon(tester, find.text('Go'));
    await giveClassicAnswer(tester);
    await tester.pump();
    final sparks = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((one) => one.painter)
        .whereType<BurstPainter>()
        .single;
    final page = tester.renderObject<RenderBox>(find.byType(RoundView));
    final task = classicTask(tester) as BallsTask;
    final balls = tester.renderObject<RenderBox>(find.byType(BallsView).last);
    final winner = balls.localToGlobal(BallsView.winnerOf(task, balls.size));
    expect(
      page.localToGlobal(sparks.origin),
      within<Offset>(distance: 1, from: winner),
    );
    await closeApp(tester);
  });

  testWidgets('the bars of the phone let the game show through', (
    tester,
  ) async {
    tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 48);
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 48);
    final app = await open(tester, _phone);
    Future<void> expectSigns({
      required Brightness top,
      required Brightness bottom,
    }) async {
      await play(tester, const Duration(seconds: 1));
      final bars = SystemChrome.latestStyle!;
      expect(bars.statusBarColor, Colors.transparent);
      expect(bars.statusBarIconBrightness, top);
      expect(bars.systemNavigationBarColor, Colors.transparent);
      expect(bars.systemNavigationBarIconBrightness, bottom);
    }

    // Dark signs on the tray of the home page, and light ones on the board.
    await expectSigns(top: Brightness.light, bottom: Brightness.dark);
    app.read(routerProvider).go('/medals');
    await expectSigns(top: Brightness.light, bottom: Brightness.light);
    app.read(routerProvider).go(practiceRoute(Puzzle.missing));
    await expectSigns(top: Brightness.light, bottom: Brightness.dark);
    await tapSoon(tester, find.text('Go'));
    final game = practiceGameProvider(Puzzle.missing);
    await giveAnswer(tester, app.read(game).question);
    await tapSoon(tester, find.byTooltip('Stop'));
    // The question to the player is a piece of the board.
    await expectSigns(top: Brightness.light, bottom: Brightness.light);
    await closeApp(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
