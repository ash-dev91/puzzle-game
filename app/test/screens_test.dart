@Tags(['screens'])
library;

import 'dart:math';

import 'package:brain_crown/app.dart';
import 'package:brain_crown/data/account/accounts.dart';
import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/share_card.dart';
import 'package:brain_crown/drawing/spotlight_view.dart';
import 'package:brain_crown/flow/classic_game.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/practice_game.dart';
import 'package:brain_crown/flow/round_clock.dart';
import 'package:brain_crown/screens/classic/classic_board.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/screens/dates.dart';
import 'package:brain_crown/screens/practice_screen.dart';
import 'package:brain_crown/screens/puzzle/question_view.dart';
import 'package:brain_crown/screens/trial_screen.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/enough_room.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'support/fake_accounts.dart';
import 'support/game_tester.dart';
import 'support/sample_player.dart';

/// Pictures of every screen, compared after each change.
///
/// After a change on purpose, run `flutter test --update-goldens`, look at the
/// new pictures in test/pictures and commit them.
void main() {
  setUpAll(() async {
    await loadFonts();
    pretendVersion();
  });

  /// Lets every part of a screen arrive.
  Future<void> settle(WidgetTester tester) =>
      play(tester, const Duration(milliseconds: 1800));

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
    final progress = weekOfProgress();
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
    'small_tablet_on_its_side': (Size(960, 600), 1.0),
    'half_screen': (Size(390, 420), 1.0),
  };
  // In these, every page has to fit, and only a few have a picture.
  const windows = {'small_tablet_on_its_side', 'half_screen'};
  const inWindows = {
    'home_later',
    'result',
    'logic_hard',
    'calculation',
    'spotlight_hard',
    'classic_clocks',
    'classic_swap_choice',
  };
  final clock = TestClock(DateTime(2027, 1, 5, 20));

  for (final MapEntry(key: name, value: (size, textScale)) in sizes.entries) {
    group(name, () {
      final isWindow = windows.contains(name);

      Future<void> expectPicture(String screen) async {
        if (isWindow && !inWindows.contains(screen)) return;
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('pictures/$name/$screen.png'),
        );
      }

      Future<ProviderContainer> open(
        WidgetTester tester, {
        Progress? progress,
        String? path,
        bool isWelcomed = true,
        bool isTestBuild = false,
        Random? random,
        Accounts? accounts,
      }) async {
        final database = memoryDatabase();
        addTearDown(database.close);
        if (progress != null) await saveProgress(database, progress);
        if (isWindow) {
          const bars = FakeViewPadding(top: 24, bottom: 48);
          tester.view
            ..viewPadding = bars
            ..padding = bars;
        }
        final app = await openApp(
          tester,
          database,
          clock: clock.call,
          size: size,
          textScale: textScale,
          isWelcomed: isWelcomed,
          isTestBuild: isTestBuild,
          random: random,
          accounts: accounts,
        );
        if (path != null) {
          app.read(routerProvider).go(path);
        }
        await settle(tester);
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
              builder: (context, child) => EnoughRoom(child: child!),
            ),
          ),
        );
        await tester.pump();
        if (screen is! QuestionView) await settle(tester);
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
        await open(tester, progress: weekOfProgress());
        await expectPicture('home_later');
      });

      testWidgets('brain result', (tester) async {
        await open(
          tester,
          progress: weekOfProgress(),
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
        await settle(tester);
        await expectPicture('erase');
      });

      testWidgets('account', (tester) async {
        final accounts = FakeAccounts(FakeCloud());
        final app = await open(tester, path: '/settings', accounts: accounts);
        await expectPicture('settings_account');
        app.read(routerProvider).go('/settings/account');
        await settle(tester);
        await expectPicture('account_signed_out');
        accounts.delay = const Duration(seconds: 1);
        await tester.tap(find.text('Continue with Google'));
        await play(tester, const Duration(milliseconds: 600));
        await expectPicture('account_busy');
        await play(tester, const Duration(seconds: 6));
        accounts.delay = Duration.zero;
        await expectPicture('account_signed_in');
        await tester.ensureVisible(find.text('Delete account'));
        await tester.tap(find.text('Delete account'));
        await settle(tester);
        await expectPicture('account_delete');
        // The last change goes out.
        await play(tester, const Duration(seconds: 6));
      });

      testWidgets('the name of the player', (tester) async {
        final app = await open(
          tester,
          isWelcomed: false,
          path: '/welcome/name',
          accounts: FakeAccounts(FakeCloud()),
          progress: weekOfProgress(),
        );
        await expectPicture('name_ask');
        await tester.enterText(find.byType(TextField), 'Ada');
        await tester.pump();
        await press(tester, 'That’s me');
        await settle(tester);
        await expectPicture('name_home');
        for (final (screen, path) in const [
          ('name_result', '/result/2027-01-05'),
          ('name_classic', '/classic'),
        ]) {
          app.read(routerProvider).go(path);
          await settle(tester);
          await expectPicture(screen);
        }
        app.read(routerProvider).go('/settings');
        await settle(tester);
        await tester.tap(find.text('Your name'));
        await settle(tester);
        await expectPicture('name_change');
      });

      testWidgets('privacy policy', (tester) async {
        await open(tester, path: '/settings/privacy');
        await expectPicture('privacy');
      });

      testWidgets('welcome pages', (tester) async {
        final app = await open(tester, isWelcomed: false);
        await expectPicture('welcome_1');
        for (var page = 2; page <= 3; page++) {
          await tester.ensureVisible(find.text('Next'));
          await tester.tap(find.text('Next'));
          await settle(tester);
          await expectPicture('welcome_$page');
        }
        app.read(routerProvider).go('/welcome/try');
        await settle(tester);
        await expectPicture('welcome_try');
      });

      for (final (screen, path) in const [
        ('practise', '/practise'),
        ('area', '/practise/logic'),
        ('area_trial', '/practise/calc'),
        ('calendar', '/calendar'),
        ('report', '/calendar/report/2026-12-28'),
        ('medals', '/medals'),
        ('challenge', '/challenge'),
      ]) {
        testWidgets(screen, (tester) async {
          await open(tester, progress: weekOfProgress(), path: path);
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
        await open(tester, progress: weekOfProgress(), path: '/duel/$code');
        await expectPicture('duel');
      });

      testWidgets('trial question', (tester) async {
        final question = makeQuestion(
          Puzzle.scales,
          Trial.master.step,
          'picture',
        );
        await openQuestion(tester, question, marks: const [true, false]);
        await settle(tester);
        await expectPicture('trial_question');
      });

      testWidgets('level up', (tester) async {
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
        'flood': (Puzzle.flood, 2),
        'flood_hard': (Puzzle.flood, 12),
        'candy': (Puzzle.candy, 3),
        'candy_hard': (Puzzle.candy, 12),
        'untangle': (Puzzle.untangle, 3),
        'untangle_hard': (Puzzle.untangle, 12),
        'lamps': (Puzzle.lamps, 3),
        'lamps_hard': (Puzzle.lamps, 12),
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
          await play(tester, const Duration(milliseconds: 900));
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
              couldGrow: true,
            ),
            onPlayAgain: () {},
          ),
        );
        await expectPicture('practice_result');
      });

      testWidgets('the start of Classic', (tester) async {
        await open(tester, path: '/classic');
        await expectPicture('classic_start');
      });

      testWidgets('a Classic day under way', (tester) async {
        final app = await open(tester);
        final keeper = app.read(progressProvider.notifier);
        final exercises = app
            .read(progressProvider)
            .classic
            .exercisesOn(keeper.today);
        for (final (exercise, right) in [
          (exercises[0], 14),
          (exercises[1], 6),
        ]) {
          keeper.finishRound(classicRound(exercise, right), day: keeper.today);
        }
        await play(tester, const Duration(milliseconds: 300));
        await tester.ensureVisible(find.text('Go on with Classic'));
        await expectPicture('home_classic');
        await tester.tap(find.text('Go on with Classic'));
        await settle(tester);
        await expectPicture('classic_under_way');
      });

      testWidgets('all Classic exercises', (tester) async {
        final app = await open(tester);
        playSomeClassic(app);
        playClassicDays(app, 6);
        app.read(routerProvider).go('/classic/exercises');
        await settle(tester);
        await expectPicture('classic_exercises');
        await tester.scrollUntilVisible(
          find.text('Falling leaves'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await settle(tester);
        await expectPicture('classic_exercises_locked');
      });

      testWidgets('swapping a Classic exercise', (tester) async {
        final app = await open(tester);
        playClassicDays(app, 9);
        app.read(routerProvider).go('/classic');
        await settle(tester);
        await expectPicture('classic_swap');
        final exercise = app
            .read(progressProvider)
            .classic
            .exercisesOn(app.read(progressProvider.notifier).today)[1];
        final button = find.byTooltip('Swap ${exercise.title}');
        await tester.ensureVisible(button);
        await tester.tap(button);
        await settle(tester);
        await expectPicture('classic_swap_choice');
        await tester.tap(find.text('Shape order'));
        await settle(tester);
        await expectPicture('classic_swapped');
      });

      testWidgets('new Classic exercises', (tester) async {
        final app = await open(tester);
        playClassicDays(app, 4, score: 425);
        final provider = classicGameProvider(null);
        final game = app.listen(provider.notifier, (_, _) {}).read()..start();
        app.read(routerProvider).go('/classic');
        await settle(tester);
        for (final exercise in app.read(provider).exercises) {
          game.finish(classicRound(exercise, 30));
        }
        game.next();
        await play(tester, const Duration(seconds: 8));
        await expectPicture('classic_brain_unlocks');
        await tester.tap(find.text('See what you unlocked'));
        await play(tester, const Duration(milliseconds: 320 + 1000));
        await expectPicture('classic_unlocking');
        await play(tester, const Duration(milliseconds: 380));
        await expectPicture('classic_unlocking_later');
        await play(tester, const Duration(seconds: 3));
        await expectPicture('classic_unlocked');
      });

      for (final exercise in Exercise.values) {
        testWidgets('Classic ${exercise.key}', (tester) async {
          final app = await open(tester, random: Random(12));
          playSomeClassic(app);
          if (exercise.opensAt > 0) openAllExercises(app);
          final provider = classicGameProvider(exercise);
          final game = app.listen(provider.notifier, (_, _) {}).read();
          app.read(routerProvider).go('/classic/exercises/${exercise.key}');
          await settle(tester);
          await play(tester, const Duration(milliseconds: 1500));
          await expectPicture('classic_${exercise.key}_intro');
          game.go();
          await play(tester, const Duration(milliseconds: 900));
          await expectPicture('classic_${exercise.key}');
          await giveClassicAnswer(tester, right: false);
          await play(tester, const Duration(milliseconds: 950));
          await expectPicture('classic_${exercise.key}_wrong');
          game.finish(classicRound(exercise, exercise.fullRound(.junior) ~/ 2));
          await settle(tester);
          await expectPicture('classic_${exercise.key}_score');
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
        await settle(tester);
        game.finish(classicRound(Exercise.stars, 0, .master));
        await settle(tester);
        await expectPicture('classic_level_eases');
        game.next();
        await settle(tester);
        await play(tester, const Duration(milliseconds: 1500));
        await expectPicture('classic_level_eased');
      });

      testWidgets('the score that opens a level', (tester) async {
        final app = await open(tester);
        final provider = classicGameProvider(null);
        final game = app.listen(provider.notifier, (_, _) {}).read()..start();
        app.read(routerProvider).go('/classic');
        await settle(tester);
        for (final exercise in app.read(provider).exercises.take(2)) {
          game.finish(classicRound(exercise, 30));
        }
        await settle(tester);
        await expectPicture('classic_level_opens');
      });

      for (final exercise in [
        for (final exercise in Exercise.values)
          if (exercise != Exercise.balls && exercise != Exercise.sums) exercise,
      ]) {
        testWidgets('the hardest Classic ${exercise.key}', (tester) async {
          final app = await open(tester);
          final task = ClassicTask.generate(exercise, 12, SeededRandom(4));
          final clock = RoundClock(vsync: tester, onNext: () {}, onOver: () {})
            ..open(showMs: task.showMs);
          var isRight = false;
          await show(
            tester,
            app,
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: WallTheme(
                child: Scaffold(
                  body: Ground(
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 170, 16, 16),
                        child: ListenableBuilder(
                          listenable: clock,
                          builder: (context, _) => ClassicBoard(
                            task: task,
                            clock: clock,
                            onAnswer: (right, [_]) {
                              isRight = right;
                              clock.finish(lengthMs: 9000);
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await play(tester, const Duration(milliseconds: 1400));
          await expectPicture('classic_${exercise.key}_hard');
          await play(tester, Duration(milliseconds: task.showMs));
          await answerClassicTask(
            tester,
            task,
            pause: (ms) => play(tester, Duration(milliseconds: ms)),
          );
          expect(isRight, isTrue);
          await play(tester, const Duration(milliseconds: 1300));
          await expectPicture('classic_${exercise.key}_hard_right');
          await tester.pumpWidget(const SizedBox());
          clock.dispose();
        });
      }

      testWidgets('the brain at the end of Classic', (tester) async {
        final app = await open(tester);
        final provider = classicGameProvider(null);
        final game = app.listen(provider.notifier, (_, _) {}).read()..start();
        final exercises = app.read(provider).exercises;
        for (final (place, count) in const [9, 12, 6, 3].indexed) {
          game.finish(classicRound(exercises[place], count));
        }
        game.next();
        app.read(routerProvider).go('/classic');
        await play(tester, const Duration(milliseconds: 2600));
        await expectPicture('classic_brain_fills');
        await play(tester, const Duration(seconds: 5));
        await expectPicture('classic_brain');
      });

      testWidgets('coming back to an unfinished test', (tester) async {
        final app = await open(tester);
        final keeper = app.read(progressProvider.notifier);
        var run = TestRun.daily(keeper.today);
        for (var i = 0; i < 7; i++) {
          run = keeper.answerDaily(run, missedOutcome(run.nextQuestion));
        }
        app.read(routerProvider).go('/test');
        await settle(tester);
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
