@Tags(['screens'])
library;

import 'dart:convert';

import 'package:brain_crown/app.dart';
import 'package:brain_crown/data/database.dart';
import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/share_card.dart';
import 'package:brain_crown/drawing/spotlight_view.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/practice_game.dart';
import 'package:brain_crown/screens/dates.dart';
import 'package:brain_crown/screens/practice_screen.dart';
import 'package:brain_crown/screens/puzzle/question_view.dart';
import 'package:brain_crown/screens/trial_screen.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'support/game_tester.dart';

/// Pictures of every screen, compared after each change.
///
/// After a change on purpose, run `flutter test --update-goldens`, look at the
/// new pictures in test/pictures and commit them.
void main() {
  setUpAll(_loadFonts);

  testWidgets('every hidden object', (tester) async {
    tester.view
      ..physicalSize = const Size(1000, 660)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final clock = ValueNotifier(0);
    addTearDown(clock.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Material(
          child: GridView.count(
            crossAxisCount: 9,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            childAspectRatio: 0.7,
            children: [
              for (final object in HiddenObject.values)
                Column(
                  children: [
                    SpotlightView(
                      question: SpotlightQuestion(
                        step: 1,
                        limitMs: 1000,
                        object: object,
                        options: [object],
                        turn: 0,
                        radius: 20,
                        stops: const [(50, 50)],
                        paceMs: 1000,
                      ),
                      shownMs: clock,
                      lessMotion: false,
                      isLit: true,
                    ),
                    OneLine(object.title),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(GridView),
      matchesGoldenFile('pictures/hidden_objects.png'),
    );
  });

  test('the picture that players share', () async {
    final progress = _weekOfProgress();
    final png = await drawShareCard(
      result: progress.results.values.first,
      level: progress.level,
      date: Day(2027, 1, 5).inFull,
    );
    await expectLater(png, matchesGoldenFile('pictures/share_card.png'));
  });

  const sizes = {
    'phone': (Size(390, 844), 1.0),
    'small_large_text': (Size(360, 640), 2.0),
  };
  final clock = TestClock(DateTime(2027, 1, 5, 20));

  for (final MapEntry(key: name, value: (size, textScale)) in sizes.entries) {
    group(name, () {
      Future<void> expectPicture(String screen) => expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('pictures/$name/$screen.png'),
      );

      Future<ProviderContainer> open(
        WidgetTester tester, {
        Progress? progress,
        String? path,
        bool isWelcomed = true,
        bool isTestBuild = false,
      }) async {
        final database = memoryDatabase();
        addTearDown(database.close);
        if (progress != null) await _save(database, progress);
        final app = await openApp(
          tester,
          database,
          clock: clock.call,
          size: size,
          textScale: textScale,
          isWelcomed: isWelcomed,
          isTestBuild: isTestBuild,
        );
        if (path != null) {
          app.read(routerProvider).go(path);
          await play(tester, const Duration(milliseconds: 500));
        }
        return app;
      }

      /// Shows one part of a game without playing up to it.
      Future<void> show(
        WidgetTester tester,
        ProviderContainer app,
        Widget screen,
      ) async {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: app,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: Theme.of(tester.element(find.byType(Scaffold))),
              home: screen,
            ),
          ),
        );
        await tester.pump();
      }

      Future<void> openQuestion(
        WidgetTester tester,
        Question question, {
        List<bool>? marks,
      }) async {
        final app = await open(tester);
        await show(
          tester,
          app,
          QuestionView(
            key: UniqueKey(),
            state: GameState(
              stage: GameStage.playing,
              question: question,
              number: 3,
              count: 5,
              marks: marks,
            ),
            onAnswer: (_) {},
            onDone: () {},
            onInterrupted: () {},
            onQuit: () {},
          ),
        );
      }

      testWidgets('home for a new player', (tester) async {
        await open(tester);
        await expectPicture('home_new');
      });

      testWidgets('home after a week', (tester) async {
        await open(tester, progress: _weekOfProgress());
        await expectPicture('home_later');
      });

      testWidgets('brain result', (tester) async {
        await open(
          tester,
          progress: _weekOfProgress(),
          path: '/result/2027-01-05',
        );
        await expectPicture('result');
      });

      testWidgets('settings for test players', (tester) async {
        await open(tester, path: '/settings', isTestBuild: true);
        await play(tester, const Duration(milliseconds: 500));
        await tester.scrollUntilVisible(find.text('Erase my data'), 200);
        await play(tester, const Duration(milliseconds: 500));
        await expectPicture('settings_test_build');
      });

      testWidgets('settings', (tester) async {
        final app = await open(tester, path: '/settings');
        app.read(settingsProvider.notifier).turnReminder(19 * 60);
        await play(tester, const Duration(milliseconds: 500));
        await expectPicture('settings');
        await tester.scrollUntilVisible(find.text('Erase my data'), 200);
        await tester.tap(find.text('Erase my data'));
        await play(tester, const Duration(milliseconds: 500));
        await expectPicture('erase');
      });

      testWidgets('welcome pages', (tester) async {
        final app = await open(tester, isWelcomed: false);
        await expectPicture('welcome_1');
        for (var page = 2; page <= 3; page++) {
          await tester.ensureVisible(find.text('Next'));
          await tester.tap(find.text('Next'));
          await play(tester, const Duration(milliseconds: 300));
          await expectPicture('welcome_$page');
        }
        app.read(routerProvider).go('/welcome/try');
        await play(tester, const Duration(milliseconds: 500));
        await expectPicture('welcome_try');
      });

      for (final (screen, path) in const [
        ('area', '/area/logic'),
        ('area_trial', '/area/calc'),
        ('calendar', '/calendar'),
        ('report', '/calendar/report/2026-12-28'),
        ('medals', '/medals'),
        ('challenge', '/challenge'),
      ]) {
        testWidgets(screen, (tester) async {
          await open(tester, progress: _weekOfProgress(), path: path);
          await expectPicture(screen);
        });
      }

      testWidgets('a code with a mistake', (tester) async {
        await open(tester, path: '/challenge');
        await tester.enterText(find.byType(TextField), 'ABCD-EFGH-JKMN');
        await tester.ensureVisible(find.text('Use this code'));
        await tester.tap(find.text('Use this code'));
        await play(tester, const Duration(milliseconds: 500));
        await expectPicture('challenge_mistake');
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
        await open(tester, progress: _weekOfProgress(), path: '/duel/$code');
        await expectPicture('duel');
      });

      testWidgets('trial question', (tester) async {
        final question = makeQuestion(
          Puzzle.scales,
          Trial.master.step,
          'picture',
        );
        await openQuestion(tester, question, marks: const [true, false]);
        await expectPicture('trial_question');
      });

      testWidgets('level up', (tester) async {
        final app = await open(tester, progress: _weekOfProgress());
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
        await expectPicture('level_up');
      });

      testWidgets('trial not passed', (tester) async {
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
        await expectPicture('trial_failed');
      });

      for (final puzzle in Puzzle.values) {
        testWidgets('${puzzle.key} intro', (tester) async {
          await open(tester, path: practiceRoute(puzzle));
          await play(tester, const Duration(milliseconds: 1500));
          await expectPicture('intro_${puzzle.key}');
        });
      }

      final questions = {
        'logic_order': (Puzzle.scales, 4),
        'logic_weigh': (Puzzle.scales, 7),
        'logic_hard': (Puzzle.scales, 12),
        'calculation': (Puzzle.missing, 12),
        'memory': (Puzzle.shapes, 7),
        'visual': (Puzzle.sky, 7),
        'picture_small': (Puzzle.picture, 2),
        'picture': (Puzzle.picture, 9),
        'path': (Puzzle.path, 3),
        'path_hard': (Puzzle.path, 12),
        'number': (Puzzle.number, 10),
        'spotlight': (Puzzle.spotlight, 3),
        'spotlight_hard': (Puzzle.spotlight, 9),
      };
      for (final MapEntry(key: screen, value: (puzzle, step))
          in questions.entries) {
        testWidgets('$screen question', (tester) async {
          final question = makeQuestion(puzzle, step, 'picture');
          await openQuestion(tester, question);
          await play(
            tester,
            Duration(milliseconds: question.showMs == 0 ? 2000 : 2700),
          );
          await expectPicture(screen);
        });

        testWidgets('$screen after a wrong answer', (tester) async {
          final question = makeQuestion(puzzle, step, 'picture');
          await openQuestion(tester, question);
          await giveAnswer(tester, question, right: false);
          await play(tester, const Duration(milliseconds: 500));
          await expectPicture('${screen}_wrong');
        });
      }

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
            ),
            onPlayAgain: () {},
          ),
        );
        await expectPicture('practice_result');
      });

      testWidgets('coming back to an unfinished test', (tester) async {
        final app = await open(tester);
        final keeper = app.read(progressProvider.notifier);
        var run = TestRun.daily(keeper.today);
        for (var i = 0; i < 7; i++) {
          run = keeper.answerDaily(run, missedOutcome(run.nextQuestion));
        }
        app.read(routerProvider).go('/test');
        await play(tester, const Duration(milliseconds: 500));
        await expectPicture('welcome_back');
        await tester.tap(find.text('Continue'));
        await play(tester, const Duration(milliseconds: 500));
        await tester.tap(find.byTooltip('Stop'));
        await play(tester, const Duration(milliseconds: 500));
        await expectPicture('stop');
      });
    });
  }
}

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<Object?>;
  for (final family in manifest.cast<Map<String, Object?>>()) {
    final loader = FontLoader(family['family']! as String);
    for (final font
        in (family['fonts']! as List).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(font['asset']! as String));
    }
    await loader.load();
  }
}

Progress _weekOfProgress() {
  final today = Day(2027, 1, 5);
  const usedMs = {
    Area.logic: 1,
    Area.calculation: 1,
    Area.memory: 1,
    Area.visual: 1,
  };
  const scores = {
    Area.logic: 92.0,
    Area.calculation: 78.0,
    Area.memory: 64.0,
    Area.visual: 71.0,
  };
  const growth = {
    Area.logic: 58.0,
    Area.calculation: 30.0,
    Area.memory: 21.0,
    Area.visual: 27.0,
  };
  return Progress.fresh().copyWith(
    areas: {
      for (final MapEntry(key: area, value: grown) in growth.entries)
        area: AreaProgress(
          area: area,
          growth: grown,
          step: 6,
          highestStep: 6,
          level: area == Area.logic ? Level.master : Level.junior,
        ),
    },
    bestPractice: const {
      Puzzle.scales: 612,
      Puzzle.picture: 455,
      Puzzle.missing: 288,
    },
    lastPractice: {Area.logic: today},
    results: {
      for (final (back, lower) in const [
        (0, 0),
        (1, 6),
        (2, 3),
        (4, 9),
        (5, 16),
        (6, 20),
        (9, 25),
        (10, 12),
      ])
        today + -back: TestResult(
          scores: {
            for (final MapEntry(key: area, value: score) in scores.entries)
              area: score - lower * (area.index + 1) / 2,
          },
          usedMs: usedMs,
        ),
    },
    badges: {Badge.firstLight: today + -10, Badge.quickThinker: today + -1},
    streak: Streak(current: 6, best: 9, last: today, rest: today + -3),
  );
}

Future<void> _save(AppDatabase database, Progress progress) async {
  for (final MapEntry(key: day, value: result) in progress.results.entries) {
    await database.saveResult(day, result, progress);
  }
}
