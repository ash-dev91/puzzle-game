@Tags(['screens'])
library;

import 'dart:math';

import 'package:brain_crown/app.dart';
import 'package:brain_crown/data/account/accounts.dart';
import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/share_card.dart';
import 'package:brain_crown/flow/classic_game.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/practice_game.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/name.dart';
import 'package:brain_crown/screens/dates.dart';
import 'package:brain_crown/screens/practice_screen.dart';
import 'package:brain_crown/screens/puzzle/question_view.dart';
import 'package:brain_crown/screens/trial_screen.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/widgets/google_button.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'support/fake_accounts.dart';
import 'support/game_tester.dart';
import 'support/sample_player.dart';

/// Words that stay in Latin letters: names, and the shape of a code.
final _latinNames = RegExp(
  '$gameName|English|Google|Apple|Firebase|firebase.google.com/support/privacy|'
  r'\S+@\S+|[A-Z0-9]{4}(-[A-Z0-9]{4})+',
);

/// Fails when anything on the screen is still in English, both what players
/// see and what a screen reader says.
void _expectArabic(WidgetTester tester) {
  final words = <String>{
    for (final text in tester.widgetList<RichText>(find.byType(RichText)))
      // Icons are letters of their own font.
      if (text.text.style?.fontFamily != 'MaterialIcons')
        text.text.toPlainText(),
    for (final spoken in tester.widgetList<Semantics>(find.byType(Semantics)))
      ?spoken.properties.label,
    for (final tip in tester.widgetList<Tooltip>(find.byType(Tooltip)))
      ?tip.message,
  };
  expect([
    for (final one in words)
      if (one.replaceAll(_latinNames, '').contains(RegExp('[A-Za-z]'))) one,
  ], isEmpty);
}

void main() {
  setUpAll(() async {
    await loadFonts();
    pretendVersion();
  });
  tearDown(() => spokenLanguage = Language.english);

  test('counts in Arabic', () {
    expect(Arabic.points(1), 'نقطة واحدة');
    expect(Arabic.points(2), 'نقطتان');
    expect(Arabic.points(3), '3 نقاط');
    expect(Arabic.points(11), '11 نقطة');
    expect(Arabic.streak(10), '10 أيام متتالية');
    expect(Arabic.streak(11), '11 يومًا متتاليًا');
    expect(Arabic.streak(100), '100 يوم متتالٍ');
    expect(Arabic.streak(103), '103 أيام متتالية');
    expect(Arabic.points(1234), '1,234 نقطة');
  });

  testWidgets('starts in the language of the phone', (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('ar', 'SA');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    final database = memoryDatabase();
    addTearDown(database.close);
    await openApp(
      tester,
      database,
      clock: () => DateTime(2027, 1, 5, 9),
      isWelcomed: false,
    );
    await play(tester, const Duration(seconds: 1));
    expect(find.text('التالي'), findsOneWidget);
    // The other language is one tap away, in its own words.
    await tester.tap(find.text('English'));
    await play(tester, const Duration(seconds: 1));
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
  });

  testWidgets('changes the language in the settings and keeps it', (
    tester,
  ) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    DateTime clock() => DateTime(2027, 1, 5, 9);
    final app = await openApp(tester, database, clock: clock);
    app.read(routerProvider).go('/settings');
    await play(tester, const Duration(seconds: 1));
    await tester.tap(find.text('العربية'));
    await play(tester, const Duration(seconds: 1));
    expect(find.text('الإعدادات'), findsOneWidget);
    _expectArabic(tester);
    await tester.tap(find.byType(BackButton));
    await play(tester, const Duration(seconds: 1));
    expect(find.text('ابدأ اختبار اليوم'), findsOneWidget);
    _expectArabic(tester);

    await closeApp(tester);
    await openApp(tester, database, clock: clock);
    expect(find.text('ابدأ اختبار اليوم'), findsOneWidget);

    // Erasing everything doesn't change the language.
    final again = await openApp(tester, database, clock: clock);
    await again.read(progressProvider.notifier).eraseAll();
    expect(again.read(settingsProvider).language, Language.arabic);
  });

  test('the picture that players share', () async {
    spokenLanguage = Language.arabic;
    final progress = weekOfProgress();
    final png = await drawShareCard(
      result: progress.results.values.first,
      level: progress.level,
      date: Day(2027, 1, 5).inFull,
    );
    await expectLater(png, matchesGoldenFile('pictures/arabic/share_card.png'));
  });

  for (final (name, size, textScale) in const [
    ('phone', Size(390, 844), 1.0),
    ('small', Size(360, 640), 2.0),
  ]) {
    group(name, () {
      /// Compares the pictures of the ordinary phone. The small one only has
      /// to have room for every word.
      Future<void> look(WidgetTester tester, String screen) async {
        _expectArabic(tester);
        if (name != 'phone') return;
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('pictures/arabic/$screen.png'),
        );
      }

      Future<ProviderContainer> open(
        WidgetTester tester, {
        Progress? progress,
        String? path,
        bool isWelcomed = true,
        Accounts? accounts,
      }) async {
        final database = memoryDatabase();
        addTearDown(database.close);
        if (progress != null) await saveProgress(database, progress);
        final app = await openApp(
          tester,
          database,
          clock: () => DateTime(2027, 1, 5, 9),
          size: size,
          textScale: textScale,
          isWelcomed: isWelcomed,
          language: Language.arabic,
          random: Random(12),
          accounts: accounts,
        );
        if (path != null) app.read(routerProvider).go(path);
        await play(tester, const Duration(milliseconds: 1800));
        return app;
      }

      /// Shows one part of a game without playing up to it.
      Future<void> show(
        WidgetTester tester,
        ProviderContainer app,
        Widget screen,
      ) async {
        final theme = Theme.of(tester.element(find.byType(Scaffold)));
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: app,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              locale: Language.arabic.locale,
              supportedLocales: [Language.arabic.locale],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              home: screen,
            ),
          ),
        );
        await play(tester, const Duration(milliseconds: 1800));
      }

      testWidgets('home for a new player', (tester) async {
        await open(tester);
        await look(tester, 'home_new');
      });

      for (final (screen, path) in const [
        ('home', '/'),
        ('settings', '/settings'),
        ('privacy', '/settings/privacy'),
        ('practise', '/practise'),
        ('area', '/practise/logic'),
        ('area_trial', '/practise/calc'),
        ('calendar', '/calendar'),
        ('report', '/calendar/report/2026-12-28'),
        ('medals', '/medals'),
        ('challenge', '/challenge'),
        ('result', '/result/2027-01-05'),
        ('classic_start', '/classic'),
        ('classic_exercises', '/classic/exercises'),
      ]) {
        testWidgets(screen, (tester) async {
          await open(tester, progress: weekOfProgress(), path: path);
          await look(tester, screen);
        });
      }

      testWidgets('welcome pages', (tester) async {
        await open(tester, isWelcomed: false);
        await look(tester, 'welcome_1');
        for (var page = 2; page <= 3; page++) {
          await tester.ensureVisible(find.text('التالي'));
          await tester.tap(find.text('التالي'));
          await play(tester, const Duration(milliseconds: 1800));
          await look(tester, 'welcome_$page');
        }
      });

      testWidgets('account', (tester) async {
        final accounts = FakeAccounts(FakeCloud());
        final app = await open(
          tester,
          path: '/settings/account',
          accounts: accounts,
        );
        await look(tester, 'account_signed_out');
        accounts.delay = const Duration(seconds: 1);
        await tester.ensureVisible(find.textContaining('Google').last);
        await tester.tap(find.byType(GoogleButton));
        await play(tester, const Duration(milliseconds: 600));
        await look(tester, 'account_busy');
        await play(tester, const Duration(seconds: 3));
        await look(tester, 'account_signed_in');
        for (final button in ['تسجيل الخروج', 'حذف الحساب']) {
          await press(tester, button);
          _expectArabic(tester);
          Navigator.of(
            tester.element(find.byType(Dialog)),
            rootNavigator: true,
          ).pop();
          await play(tester, const Duration(milliseconds: 600));
        }
        app.read(routerProvider).go('/settings');
        await play(tester, const Duration(seconds: 6));
        await look(tester, 'settings_account');
      });

      testWidgets('the name of the player', (tester) async {
        final app = await open(
          tester,
          isWelcomed: false,
          path: '/welcome/name',
          accounts: FakeAccounts(FakeCloud()),
          progress: weekOfProgress(),
        );
        await look(tester, 'name_ask');
        await tester.enterText(find.byType(TextField), 'آدم');
        await tester.pump();
        await press(tester, 'هذا أنا');
        await play(tester, const Duration(milliseconds: 1800));
        await look(tester, 'name_home');
        for (final (screen, path) in const [
          ('name_result', '/result/2027-01-05'),
          ('name_classic', '/classic'),
        ]) {
          app.read(routerProvider).go(path);
          await play(tester, const Duration(milliseconds: 1800));
          await look(tester, screen);
        }
        app.read(routerProvider).go('/settings');
        await play(tester, const Duration(milliseconds: 600));
        await press(tester, 'اسمك');
        await look(tester, 'name_change');
      });

      testWidgets('two brains after a challenge', (tester) async {
        final code = ChallengeCode(
          seed: TestSeed.day(Day(2027, 1, 5)),
          scores: const {
            Area.logic: 71,
            Area.calculation: 83,
            Area.memory: 90,
            Area.visual: 44,
          },
        );
        await open(tester, progress: weekOfProgress(), path: '/duel/$code');
        await look(tester, 'duel');
      });

      testWidgets('the end of a trial', (tester) async {
        final app = await open(tester, progress: weekOfProgress());
        await show(
          tester,
          app,
          const LevelUp(
            area: Area.logic,
            level: Level.master,
            marks: [true, true, false, true, true],
            overallBefore: Level.junior,
          ),
        );
        await play(tester, const Duration(seconds: 2));
        await look(tester, 'level_up');
      });

      testWidgets('a trial that was not passed', (tester) async {
        final app = await open(tester);
        await show(
          tester,
          app,
          const TrialFailed(
            area: Area.visual,
            trial: Trial.genius,
            marks: [true, false, true, false, true],
          ),
        );
        await look(tester, 'trial_failed');
      });

      testWidgets('practice result', (tester) async {
        var run = const PracticeRun.start(4);
        for (var i = 0; i < PracticeRun.length; i++) {
          run = run.after(
            Outcome(
              puzzle: Puzzle.sky,
              step: run.step,
              right: i != 2,
              usedMs: 3000,
              limitMs: 6000,
            ),
          );
        }
        const before = AreaProgress(area: Area.visual, growth: 8.6, step: 4);
        final app = await open(tester);
        await show(
          tester,
          app,
          PracticeResult(
            puzzle: Puzzle.sky,
            summary: PracticeSummary(
              run: run,
              before: before,
              after: before.afterPractice(run, grows: true),
              bestBefore: 212,
              couldGrow: true,
            ),
            onPlayAgain: () {},
          ),
        );
        await look(tester, 'practice_result');
      });

      testWidgets('coming back and stopping', (tester) async {
        final app = await open(tester);
        final keeper = app.read(progressProvider.notifier);
        var run = TestRun.daily(keeper.today);
        for (var i = 0; i < 7; i++) {
          run = keeper.answerDaily(run, missedOutcome(run.nextQuestion));
        }
        app.read(routerProvider).go('/test');
        await play(tester, const Duration(milliseconds: 1800));
        await look(tester, 'welcome_back');
        await tester.ensureVisible(find.text('متابعة'));
        await tester.tap(find.text('متابعة'));
        await play(tester, const Duration(milliseconds: 500));
        await tester.tap(find.byTooltip('توقّف'));
        await play(tester, const Duration(milliseconds: 500));
        await look(tester, 'stop');
      });

      for (final puzzle in Puzzle.values) {
        testWidgets('the puzzle ${puzzle.key}', (tester) async {
          final app = await open(tester, path: practiceRoute(puzzle));
          await play(tester, const Duration(milliseconds: 1500));
          await look(tester, 'intro_${puzzle.key}');
          final question = makeQuestion(puzzle, 7, 'picture');
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: app,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                locale: Language.arabic.locale,
                supportedLocales: [Language.arabic.locale],
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                home: QuestionView(
                  state: GameState(
                    stage: GameStage.playing,
                    question: question,
                    number: 3,
                    count: 5,
                  ),
                  onAnswer: (_) {},
                  onDone: () {},
                  onInterrupted: () {},
                  onQuit: () {},
                ),
              ),
            ),
          );
          await play(tester, const Duration(milliseconds: 600));
          _expectArabic(tester);
          await playUntil(
            tester,
            () => tester.any(find.text(askFor(question, answering: true))),
          );
          await play(tester, const Duration(milliseconds: 500));
          await look(tester, puzzle.key);
          await giveAnswer(
            tester,
            question,
            right: false,
            // The show is over by now.
            wait: (ms) => ms == question.showMs + 100
                ? Future.value()
                : play(tester, Duration(milliseconds: ms)),
          );
          await play(tester, const Duration(milliseconds: 900));
          await look(tester, '${puzzle.key}_wrong');
        });
      }

      for (final exercise in Exercise.values) {
        testWidgets('Classic ${exercise.key}', (tester) async {
          final app = await open(tester);
          playSomeClassic(app);
          if (exercise.opensAt > 0) openAllExercises(app);
          final provider = classicGameProvider(exercise);
          final game = app.listen(provider.notifier, (_, _) {}).read();
          app.read(routerProvider).go('/classic/exercises/${exercise.key}');
          await play(tester, const Duration(milliseconds: 3300));
          await look(tester, 'classic_${exercise.key}_intro');
          game.go();
          await play(tester, const Duration(milliseconds: 900));
          await look(tester, 'classic_${exercise.key}');
          await giveClassicAnswer(tester, right: false);
          await play(tester, const Duration(milliseconds: 950));
          await look(tester, 'classic_${exercise.key}_wrong');
          game.finish(classicRound(exercise, exercise.fullRound(.junior) ~/ 2));
          await play(tester, const Duration(milliseconds: 1800));
          await look(tester, 'classic_${exercise.key}_score');
        });
      }

      testWidgets('a Classic level that gives way', (tester) async {
        final app = await open(tester);
        final provider = classicGameProvider(Exercise.stars);
        final game = app.listen(provider.notifier, (_, _) {}).read();
        app.read(progressProvider.notifier)
          ..finishRound(classicRound(Exercise.stars, 30), day: null)
          ..finishRound(classicRound(Exercise.stars, 1, .master), day: null);
        app.read(routerProvider).go('/classic/exercises/stars');
        await play(tester, const Duration(seconds: 3));
        game.finish(classicRound(Exercise.stars, 0, .master));
        await play(tester, const Duration(seconds: 3));
        await look(tester, 'classic_level_eases');
        game.next();
        await play(tester, const Duration(seconds: 3));
        await play(tester, const Duration(milliseconds: 1500));
        await look(tester, 'classic_level_eased');
      });

      testWidgets('new Classic exercises', (tester) async {
        final app = await open(tester);
        playClassicDays(app, 4, score: 425);
        final provider = classicGameProvider(null);
        final game = app.listen(provider.notifier, (_, _) {}).read()..start();
        app.read(routerProvider).go('/classic');
        await play(tester, const Duration(milliseconds: 1800));
        for (final exercise in app.read(provider).exercises) {
          game.finish(classicRound(exercise, 30));
        }
        game.next();
        await play(tester, const Duration(seconds: 8));
        await look(tester, 'classic_brain');
        await tester.ensureVisible(find.text('شاهد ما فتحته'));
        await tester.tap(find.text('شاهد ما فتحته'));
        await play(tester, const Duration(seconds: 5));
        await look(tester, 'classic_unlocked');
      });
    });
  }
}
