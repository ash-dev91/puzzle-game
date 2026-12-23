@Tags(['screens'])
library;

import 'dart:convert';

import 'package:brain_crown/app.dart';
import 'package:brain_crown/data/database.dart';
import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/practice_game.dart';
import 'package:brain_crown/screens/practice_screen.dart';
import 'package:brain_crown/screens/puzzle/question_view.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/game_tester.dart';

/// Pictures of every screen, compared after each change.
///
/// After a change on purpose, run `flutter test --update-goldens`, look at the
/// new pictures in test/pictures and commit them.
void main() {
  setUpAll(_loadFonts);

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
        );
        if (path != null) {
          app.read(routerProvider).go(path);
          await play(tester, const Duration(milliseconds: 500));
        }
        return app;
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

      testWidgets('settings', (tester) async {
        await open(tester, path: '/settings');
        await expectPicture('settings');
      });

      for (final area in Area.values) {
        testWidgets('${area.key} intro', (tester) async {
          await open(tester, path: '/practice/${area.key}');
          await play(tester, const Duration(milliseconds: 1500));
          await expectPicture('intro_${area.key}');
        });
      }

      Future<void> openQuestion(WidgetTester tester, Question question) async {
        final app = await open(tester);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: app,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: Theme.of(tester.element(find.byType(Scaffold))),
              home: QuestionView(
                key: UniqueKey(),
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
        await tester.pump();
      }

      final questions = {
        'logic_order': (Area.logic, 4),
        'logic_weigh': (Area.logic, 7),
        'logic_hard': (Area.logic, 12),
        'calculation': (Area.calculation, 12),
        'memory': (Area.memory, 7),
        'visual': (Area.visual, 7),
      };
      for (final MapEntry(key: screen, value: (area, step))
          in questions.entries) {
        testWidgets('$screen question', (tester) async {
          final question = makeQuestion(area, step, 'picture');
          await openQuestion(tester, question);
          await play(
            tester,
            Duration(milliseconds: question.showMs == 0 ? 2000 : 2700),
          );
          await expectPicture(screen);
        });

        testWidgets('$screen after a wrong answer', (tester) async {
          final question = makeQuestion(area, step, 'picture');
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
              area: Area.visual,
              step: run.step,
              right: i != 2,
              usedMs: 3000,
              limitMs: 6000,
            ),
          );
        }
        const before = AreaProgress(area: Area.visual, growth: 8.6, step: 4);
        final app = await open(tester);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: app,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: Theme.of(tester.element(find.byType(Scaffold))),
              home: PracticeResult(
                area: Area.visual,
                summary: PracticeSummary(
                  run: run,
                  before: before,
                  after: before.afterPractice(run, grows: true),
                  bestBefore: 212,
                ),
                onPlayAgain: () {},
              ),
            ),
          ),
        );
        await tester.pump();
        await expectPicture('practice_result');
      });

      testWidgets('coming back to an unfinished test', (tester) async {
        final app = await open(tester);
        final keeper = app.read(progressProvider.notifier);
        var run = DailyRun(day: keeper.today);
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
          level: area == Area.logic ? Level.master : Level.junior,
        ),
    },
    results: {
      for (final back in const [0, 1, 2, 4, 5, 6])
        today + -back: const TestResult(scores: scores, usedMs: usedMs),
    },
    streak: Streak(current: 6, best: 9, last: today, rest: today + -3),
  );
}

Future<void> _save(AppDatabase database, Progress progress) async {
  for (final MapEntry(key: day, value: result) in progress.results.entries) {
    await database.saveResult(day, result, progress);
  }
}
