import 'dart:math';

import 'package:brain_crown/app.dart';
import 'package:brain_crown/data/database.dart';
import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/classic/medal_view.dart';
import 'package:brain_crown/drawing/classic/phone_view.dart';
import 'package:brain_crown/drawing/classic/slider_view.dart';
import 'package:brain_crown/flow/classic_game.dart';
import 'package:brain_crown/screens/classic/classic_board.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/screens/classic/round_header.dart';
import 'package:brain_crown/screens/classic/round_view.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Icons;

import 'support/game_tester.dart';
import 'support/sample_player.dart';

void main() {
  late TestClock clock;
  final day = Day(2027, 1, 5);

  setUp(() => clock = TestClock(DateTime(2027, 1, 5, 20)));

  AppDatabase newDatabase() {
    final database = memoryDatabase();
    addTearDown(database.close);
    return database;
  }

  Future<ProviderContainer> open(WidgetTester tester, AppDatabase database) =>
      openApp(tester, database, clock: clock.call, random: Random(5));

  Future<ProviderContainer> openClassic(WidgetTester tester) async {
    final app = await open(tester, newDatabase());
    await press(tester, 'Play Classic');
    await press(tester, 'Start');
    return app;
  }

  double leftMs(WidgetTester tester) =>
      tester.widget<RoundHeader>(find.byType(RoundHeader)).leftMs.value;

  RoundResult result(
    Exercise exercise, {
    int score = 300,
    Level level = Level.junior,
  }) => RoundResult(
    exercise: exercise,
    level: level,
    score: score,
    rightCount: 9,
    wrongCount: 2,
  );

  testWidgets('a day has four rounds, ends with the brain and is saved', (
    tester,
  ) async {
    final database = newDatabase();
    final app = await open(tester, database);
    await playClassicDay(tester, app);

    final progress = app.read(progressProvider);
    final rounds = progress.classic.roundsOn(day);
    expect(progress.classic.isFinished(day), isTrue);
    expect(progress.streak.current, 1);
    expect(find.text('1-day streak'), findsOneWidget);
    // It doesn't touch the brain of the daily test.
    expect(progress.growth, 0);
    expect(progress.results, isEmpty);

    final again = await open(tester, database);
    final loaded = again.read(progressProvider);
    expect(
      [for (final round in loaded.classic.roundsOn(day)) round.score],
      [for (final round in rounds) round.score],
    );
    expect(loaded.classic.best, progress.classic.best);
    expect(loaded.streak.current, 1);
    // The brain of today can be seen again, and tomorrow has new rounds.
    await press(tester, 'Classic brain');
    await play(tester, const Duration(seconds: 6));
    final total = ClassicBrain(rounds).total;
    expect(find.text('${withComma(total)} of 4,000 points'), findsOneWidget);
    await press(tester, 'Back to home');
    clock.now = clock.now.add(const Duration(days: 1));
    await leaveAndReturn(tester);
    await play(tester, const Duration(milliseconds: 100));
    expect(find.text('Play Classic'), findsOneWidget);
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('a day goes on where the player stopped', (tester) async {
    final database = newDatabase();
    final first = await open(tester, database);
    final exercises = first.read(progressProvider).classic.exercisesOn(day);
    first
        .read(progressProvider.notifier)
        .finishRound(result(exercises.first), day: day);

    final app = await open(tester, database);
    expect(find.text('1 of 4 rounds done'), findsOneWidget);
    expect(app.read(progressProvider).streak.current, 0);
    await press(tester, 'Go on with Classic');
    expect(find.text('300'), findsOneWidget);
    await press(tester, 'Go on');
    expect(find.text(exercises[1].title), findsOneWidget);
    // Nothing is lost before the clock runs, so nobody asks.
    await tapSoon(tester, find.byTooltip('Back'));
    expect(find.text('Go on with Classic'), findsOneWidget);
  });

  testWidgets('either game keeps the streak, and both count once', (
    tester,
  ) async {
    final app = await open(tester, newDatabase());
    final keeper = app.read(progressProvider.notifier);
    void playClassic(Day day) {
      for (final exercise
          in app.read(progressProvider).classic.exercisesOn(day)) {
        keeper.finishRound(result(exercise), day: day);
      }
    }

    void playTest(Day day) {
      var run = TestRun.daily(day);
      while (!run.isComplete) {
        run = keeper.answerDaily(run, missedOutcome(run.nextQuestion));
      }
    }

    playClassic(day);
    playTest(day);
    expect(app.read(progressProvider).streak.current, 1);
    playTest(day + 1);
    playClassic(day + 2);
    final progress = app.read(progressProvider);
    expect(progress.streak.current, 3);
    expect(progress.playedDays, {day, day + 1, day + 2});
    for (var i = 3; i < 7; i++) {
      playClassic(day + i);
    }
    expect(app.read(progressProvider).badges.keys, contains(Badge.fullWeek));
  });

  testWidgets('the calendar shows both results of a day', (tester) async {
    final app = await open(tester, newDatabase());
    final keeper = app.read(progressProvider.notifier);
    for (final day in [day, day + -1]) {
      for (final exercise
          in app.read(progressProvider).classic.exercisesOn(day)) {
        keeper.finishRound(result(exercise), day: day);
      }
    }
    var run = TestRun.daily(day);
    while (!run.isComplete) {
      run = keeper.answerDaily(run, missedOutcome(run.nextQuestion));
    }
    app.read(routerProvider).go('/calendar');
    await play(tester, const Duration(milliseconds: 600));
    await press(tester, '4');
    await play(tester, const Duration(seconds: 6));
    expect(find.text('1,200 of 4,000 points'), findsOneWidget);
    await press(tester, 'Back to the calendar');
    await press(tester, '5');
    expect(find.text('0% overall'), findsOneWidget);
    await press(tester, 'Classic');
    await play(tester, const Duration(seconds: 6));
    expect(find.text('1,200 of 4,000 points'), findsOneWidget);
  });

  testWidgets('gold opens the next level of an exercise', (tester) async {
    final database = newDatabase();
    final app = await open(tester, database);
    app.read(routerProvider).go('/classic/exercises');
    await play(tester, const Duration(milliseconds: 600));
    await press(tester, 'Star count');
    await press(tester, 'Master');
    expect(
      find.textContaining('Win gold in Junior to open Master'),
      findsOneWidget,
    );
    final game = app.read(classicGameProvider(Exercise.stars).notifier)
      ..finish(result(Exercise.stars, score: 540));
    await play(tester, const Duration(seconds: 3));
    expect(find.text('Superb!'), findsOneWidget);
    expect(find.text('Master is open'), findsOneWidget);
    expect(find.byType(MedalView), findsOneWidget);
    // One exercise by itself is not a day.
    expect(app.read(progressProvider).classic.days, isEmpty);

    await press(tester, 'Play again');
    await press(tester, 'Go');
    expect(classicTask(tester).step, 5);
    game.finish(result(Exercise.stars, score: 400, level: Level.master));
    await play(tester, const Duration(seconds: 3));
    expect(find.text('Star count, Master'), findsOneWidget);
    expect(find.textContaining('160 more points for silver'), findsOneWidget);
    // A worse round doesn't talk about medals that the player has.
    await press(tester, 'Play again');
    await press(tester, 'Go');
    game.finish(result(Exercise.stars, score: 120, level: Level.master));
    await play(tester, const Duration(seconds: 3));
    expect(find.textContaining('Your best is 400'), findsOneWidget);
    expect(find.textContaining('Silver takes 560 points'), findsOneWidget);
    await press(tester, 'All exercises');
    expect(find.text('Master, best 400'), findsOneWidget);
    await press(tester, 'Star count');
    await press(tester, 'Junior');
    expect(find.text('Your best is 540. You have gold here'), findsOneWidget);

    // The chosen level is kept.
    final again = await open(tester, database);
    final classic = again.read(progressProvider).classic;
    expect(classic.levelOf(Exercise.stars), Level.junior);
    expect(classic.isOpen(Exercise.stars, Level.master), isTrue);
  });

  testWidgets('a level that is too hard gives way to an easier one', (
    tester,
  ) async {
    final database = newDatabase();
    final app = await open(tester, database);
    app.read(progressProvider.notifier)
      ..finishRound(result(Exercise.stars, score: 510), day: null)
      ..finishRound(
        result(Exercise.stars, score: 200, level: Level.master),
        day: null,
      );
    app.read(routerProvider).go('/classic/exercises/stars');
    await play(tester, const Duration(milliseconds: 600));
    await press(tester, 'Go');
    app
        .read(classicGameProvider(Exercise.stars).notifier)
        .finish(result(Exercise.stars, score: 0, level: Level.master));
    await play(tester, const Duration(seconds: 3));
    expect(
      find.textContaining('Next time starts easier, in Junior.'),
      findsOneWidget,
    );
    await press(tester, 'Play again');
    expect(
      find.text(
        'Junior fits your last rounds best. You can still choose Master.',
      ),
      findsOneWidget,
    );
    await press(tester, 'Go');
    expect(classicTask(tester).step, greaterThan(1));
    expect(classicTask(tester).step, lessThan(5));

    final again = await open(tester, database);
    expect(
      again.read(progressProvider).classic.levelOf(Exercise.stars),
      Level.junior,
    );
  });

  for (final exercise in [
    Exercise.stars,
    Exercise.shapes,
    Exercise.clocks,
    Exercise.slider,
    Exercise.leaves,
    Exercise.boxes,
    Exercise.train,
    Exercise.odd,
  ]) {
    testWidgets('a round of ${exercise.title}', (tester) async {
      final app = await open(tester, newDatabase());
      if (exercise.opensAt > 0) openAllExercises(app);
      app.read(routerProvider).go('/classic/exercises/${exercise.key}');
      await play(tester, const Duration(milliseconds: 600));
      await press(tester, 'Go');
      await playClassicRound(tester, right: (index) => index != 1);
      final round = app.read(classicGameProvider(exercise)).finished.single;
      expect(round.wrongCount, 1);
      expect(round.rightCount, greaterThan(3));
      await play(tester, const Duration(milliseconds: 1900));
      expect(find.text(roundCount(round)), findsOneWidget);
    }, timeout: const Timeout(Duration(minutes: 3)));
  }

  testWidgets('exercises open when the brain rating reaches them', (
    tester,
  ) async {
    final app = await open(tester, newDatabase());
    ClassicProgress classic() => app.read(progressProvider).classic;
    app.read(routerProvider).go('/classic/exercises');
    await play(tester, const Duration(milliseconds: 600));
    expect(find.text('Opens at brain rating 200'), findsNWidgets(4));
    expect(find.text('Opens at brain rating 400'), findsNWidgets(4));
    // A locked one doesn't open, not even through its address.
    await press(tester, 'Falling leaves');
    expect(find.text('All exercises'), findsOneWidget);
    app.read(routerProvider).go('/classic/exercises/leaves');
    await play(tester, const Duration(milliseconds: 600));
    expect(find.text('All exercises'), findsOneWidget);

    playClassicDays(app, 3, score: 480);
    expect(classic().nextUnlock, 200);
    app.read(routerProvider).go('/classic');
    await play(tester, const Duration(milliseconds: 600));
    await press(tester, 'Start');
    final game = app.read(classicGameProvider(null).notifier);
    for (final exercise in app.read(classicGameProvider(null)).exercises) {
      game.finish(result(exercise, score: 530));
    }
    game.next();
    await play(tester, const Duration(seconds: 8));
    expect(classic().rating, greaterThan(200));
    await press(tester, 'See what you unlocked');
    await play(tester, const Duration(seconds: 4));
    for (final name in [
      'Falling leaves',
      'Phone number',
      'Alien landing',
      'Balance the scales',
    ]) {
      expect(find.text(name).hitTestable(), findsOneWidget);
    }
    await press(tester, 'Try them now');
    expect(find.text('Opens at brain rating 200'), findsNothing);
    expect(find.text('Opens at brain rating 400'), findsNWidgets(4));
    await press(tester, 'Falling leaves');
    expect(find.text('Go'), findsOneWidget);
    // The next day has all the new ones.
    expect([
      for (final exercise in classic().exercisesOn(day + 1)) exercise.opensAt,
    ], everyElement(200));
  });

  testWidgets('one exercise a day can be swapped', (tester) async {
    final database = newDatabase();
    final app = await open(tester, database);
    List<Exercise> exercises(ProviderContainer app) =>
        app.read(progressProvider).classic.exercisesOn(day);
    final before = exercises(app);
    final other = Exercise.of(before[2].area)
        .firstWhere((one) => one.opensAt == 0 && one != before[2]);
    await press(tester, 'Play Classic');
    expect(find.byIcon(Icons.swap_horiz_rounded), findsNWidgets(4));
    final button = find.byTooltip('Swap ${before[2].title}');
    // The player may change their mind.
    await tester.ensureVisible(button);
    await tester.tap(button);
    await play(tester, const Duration(milliseconds: 600));
    await press(tester, 'Keep ${before[2].title}');
    expect(exercises(app), before);

    await tester.tap(button);
    await play(tester, const Duration(milliseconds: 600));
    await press(tester, other.title);
    await play(tester, const Duration(milliseconds: 600));
    final after = [before[0], before[1], other, before[3]];
    expect(exercises(app), after);
    expect(app.read(classicGameProvider(null)).exercises, after);
    expect(find.text(before[2].title), findsNothing);
    expect(find.text(other.title), findsOneWidget);
    // That was the swap of the day, also after a restart.
    expect(find.byIcon(Icons.swap_horiz_rounded), findsNothing);
    final again = await open(tester, database);
    expect(exercises(again), after);
    await press(tester, 'Play Classic');
    expect(find.byIcon(Icons.swap_horiz_rounded), findsNothing);
  });

  testWidgets('tiles follow the finger', (tester) async {
    final app = await open(tester, newDatabase());
    app.read(routerProvider).go('/classic/exercises/slider');
    await play(tester, const Duration(milliseconds: 600));
    await press(tester, 'Go');
    final task = classicTask(tester) as SliderTask;
    List<int> tiles() =>
        tester.widget<SliderView>(find.byType(SliderView)).tiles;
    final place = SliderTask.solve(task.tiles).first;
    final hole = task.tiles.indexOf(SliderTask.hole);
    final board = tester.getRect(find.byType(SliderView));
    Offset middleOf(int place) => Offset(
      board.left + (place % 3 + 0.5) * board.width / 3,
      board.top + (place ~/ 3 + 0.5) * board.height / 3,
    );
    final way = middleOf(hole) - middleOf(place);

    // A short pull slides back.
    await tester.dragFrom(middleOf(place), way * 0.25);
    await play(tester, const Duration(milliseconds: 300));
    expect(tiles(), task.tiles);
    // A long one goes all the way.
    await tester.dragFrom(middleOf(place), way * 0.6);
    await play(tester, const Duration(milliseconds: 300));
    expect(tiles(), SliderTask.after(task.tiles, place));
  });

  testWidgets('a tap skips the show at the end', (tester) async {
    final app = await openClassic(tester);
    final game = app.read(classicGameProvider(null).notifier);
    for (final exercise in app.read(classicGameProvider(null)).exercises) {
      game.finish(ClassicRound.start(exercise).after(right: true).result);
    }
    game.next();
    await play(tester, const Duration(milliseconds: 900));
    expect(find.text('Play more').hitTestable(), findsNothing);
    await tester.tapAt(const Offset(200, 300));
    await play(tester, const Duration(milliseconds: 1100));
    expect(find.text('Play more').hitTestable(), findsOneWidget);
  });

  testWidgets('the time stands still while the player is asked to stop', (
    tester,
  ) async {
    await openClassic(tester);
    await press(tester, 'Go');
    await play(tester, const Duration(seconds: 2));
    final task = classicTask(tester);
    await tapSoon(tester, find.byTooltip('Stop'));
    final left = leftMs(tester);
    await play(tester, const Duration(seconds: 5));
    expect(leftMs(tester), closeTo(left, 60));
    await press(tester, 'Keep playing');
    expect(leftMs(tester), closeTo(left, 1200));
    expect(classicTask(tester), task);

    await tapSoon(tester, find.byTooltip('Stop'));
    await press(tester, 'Stop');
    expect(find.text('Play Classic'), findsOneWidget);
  });

  for (final (exercise, keeps) in [
    (Exercise.slider, true),
    (Exercise.clocks, true),
    (Exercise.shapes, false),
  ]) {
    final what = keeps ? 'goes on after' : 'asks something new after';
    testWidgets('${exercise.title} $what a break', (tester) async {
      final app = await open(tester, newDatabase());
      app.read(routerProvider).go('/classic/exercises/${exercise.key}');
      await play(tester, const Duration(milliseconds: 600));
      await press(tester, 'Go');
      final task = classicTask(tester);
      List<int> tiles() =>
          tester.widget<SliderView>(find.byType(SliderView)).tiles;
      if (task case SliderTask(tiles: final start)) {
        final place = SliderTask.solve(start).first;
        await tester.tapAt(
          tester.getRect(find.byType(SliderView)).topLeft +
              Offset(place % 3 + 0.5, place ~/ 3 + 0.5) *
                  (tester.getSize(find.byType(SliderView)).width / 3),
        );
        await play(tester, const Duration(milliseconds: 300));
        expect(tiles(), isNot(start));
      }
      final before = task is SliderTask ? tiles() : null;
      await tapSoon(tester, find.byTooltip('Stop'));
      await play(tester, const Duration(milliseconds: 400));
      // Nobody can think on behind the sheet.
      expect(find.byType(ClassicBoard).hitTestable(), findsNothing);
      await press(tester, 'Keep playing');
      expect(classicTask(tester) == task, keeps);
      if (before != null) expect(tiles(), before);
    });
  }

  testWidgets('a phone number may be typed with zeros first', (tester) async {
    final app = await open(tester, newDatabase());
    openAllExercises(app);
    app.read(routerProvider).go('/classic/exercises/phone');
    await play(tester, const Duration(milliseconds: 600));
    await press(tester, 'Go');
    await play(
      tester,
      Duration(milliseconds: classicTask(tester).showMs + 900),
    );
    for (final digit in ['0', '0', '5']) {
      await tapSoon(tester, find.bySemanticsLabel(digit));
    }
    expect(tester.widget<PhoneView>(find.byType(PhoneView)).typed, '005');
  });

  testWidgets('two fast digits both count', (tester) async {
    final app = await open(tester, newDatabase());
    app.read(routerProvider).go('/classic/exercises/clocks');
    await play(tester, const Duration(milliseconds: 600));
    await press(tester, 'Go');
    // Before the next frame.
    for (final digit in '${(classicTask(tester) as ClocksTask).answer}'.split(
      '',
    )) {
      await tester.tap(answerKey(digit));
    }
    await play(tester, const Duration(milliseconds: 300));
    expect(
      tester.widget<RoundHeader>(find.byType(RoundHeader)).round.rightCount,
      1,
    );
  });

  testWidgets('leaving the app stops the time', (tester) async {
    await openClassic(tester);
    await press(tester, 'Go');
    await play(tester, const Duration(seconds: 2));
    final left = leftMs(tester);
    await leaveAndReturn(tester);
    await play(tester, const Duration(seconds: 4));
    expect(leftMs(tester), closeTo(left, 60));
    expect(find.text('Stop for now?'), findsOneWidget);
    await press(tester, 'Keep playing');
    await giveClassicAnswer(tester);
    await play(tester, const Duration(milliseconds: 300));
    expect(
      tester.widget<RoundHeader>(find.byType(RoundHeader)).round.rightCount,
      1,
    );
  });

  testWidgets('a tap after an answer brings the next question sooner', (
    tester,
  ) async {
    await openClassic(tester);
    await press(tester, 'Go');
    final task = classicTask(tester);
    await giveClassicAnswer(tester, right: false);
    await play(tester, const Duration(milliseconds: 450));
    expect(classicTask(tester), task);
    await tester.tapAt(const Offset(200, 500));
    await play(tester, const Duration(milliseconds: 250));
    expect(classicTask(tester), isNot(task));
    expect(find.byType(RoundView), findsOneWidget);
  });

  testWidgets('a round of only wrong answers still ends', (tester) async {
    final app = await openClassic(tester);
    await press(tester, 'Go');
    while (isClassicOpen(tester)) {
      final task = classicTask(tester);
      await giveClassicAnswer(tester, right: false);
      await playUntil(
        tester,
        () => !isClassicOpen(tester) || classicTask(tester) != task,
      );
    }
    await play(tester, const Duration(seconds: 3));
    expect(app.read(classicGameProvider(null)).finished.single.score, 0);
    expect(find.text('It gets easier with practice'), findsOneWidget);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
