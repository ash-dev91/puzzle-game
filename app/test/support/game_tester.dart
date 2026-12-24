import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' show FragmentProgram;

import 'package:brain_crown/app.dart';
import 'package:brain_crown/data/account/accounts.dart';
import 'package:brain_crown/data/database.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/data/sharing.dart';
import 'package:brain_crown/drawing/classic/leaves_view.dart';
import 'package:brain_crown/drawing/number_grid.dart';
import 'package:brain_crown/drawing/picture_pieces.dart';
import 'package:brain_crown/drawing/shapes.dart';
import 'package:brain_crown/drawing/spotlight_view.dart';
import 'package:brain_crown/drawing/untangle_view.dart';
import 'package:brain_crown/flow/classic_game.dart';
import 'package:brain_crown/flow/daily_game.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/random_game.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/main.dart';
import 'package:brain_crown/name.dart';
import 'package:brain_crown/screens/classic/classic_board.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/screens/classic/round_view.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/tap_spot.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// A clock that tests can move.
class TestClock {
  new(this.now);

  DateTime now;

  DateTime call() => now;
}

/// Keeps what the player shares in place of opening the phone's share sheet.
class TestSharer implements Sharer {
  final List<String> texts = [];
  final List<Uint8List> pictures = [];
  final List<PlayerLog> logs = [];

  /// The challenge code in the last text.
  ChallengeCode get lastCode => ChallengeCode.find(texts.last)!;

  @override
  Future<void> shareText(String text) async => texts.add(text);

  @override
  Future<void> sharePicture(Uint8List png, {required String text}) async =>
      pictures.add(png);

  @override
  Future<void> shareAnswers(PlayerLog log) async => logs.add(log);
}

/// Gives the settings a version to show, which only a phone knows.
void pretendVersion() => PackageInfo.setMockInitialValues(
  appName: gameName,
  packageName: '',
  version: '1.2.3',
  buildNumber: '45',
  buildSignature: '',
);

/// A database that lives only as long as the test.
AppDatabase memoryDatabase() => AppDatabase(NativeDatabase.memory());

/// Opens the whole app on a phone-sized screen.
Future<ProviderContainer> openApp(
  WidgetTester tester,
  AppDatabase database, {
  required DateTime Function() clock,
  Size size = const Size(390, 844),
  double textScale = 1,
  bool isWelcomed = true,
  Language? language,
  Sharer sharer = const Sharer(),
  bool isTestBuild = false,
  FragmentProgram? brainShader,
  Random? random,
  Accounts? accounts,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  if (isWelcomed) {
    final settings = await database.loadSettings();
    await database.saveSettings(settings.copyWith(isWelcomed: true));
  }
  if (language != null) {
    final settings = await database.loadSettings();
    await database.saveSettings(settings.copyWith(language: language));
  }
  final container = await openGame(
    database,
    clock: clock,
    brainShader: brainShader,
    accounts: accounts,
    extraOverrides: [
      sharerProvider.overrideWithValue(sharer),
      testBuildProvider.overrideWithValue(isTestBuild),
      if (random != null) randomProvider.overrideWithValue(random),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const BrainCrownApp(),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
  return container;
}

/// Closes the app, as when the phone removes it from memory.
Future<void> closeApp(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox());

const _frame = Duration(milliseconds: 50);

/// Lets [time] pass in small frames, the way a phone does.
Future<void> play(WidgetTester tester, Duration time) async {
  // On a real phone a frame can take longer than asked, so counting frames
  // would wait too long.
  final clock = tester.binding.clock;
  final end = clock.now().add(time);
  while (clock.now().isBefore(end)) {
    await tester.pump(_frame);
  }
}

/// Plays on until [isTrue]. A slow phone can need more time than the game
/// says, because a late frame only counts for a part of its time.
Future<void> playUntil(WidgetTester tester, bool Function() isTrue) async {
  final clock = tester.binding.clock;
  final end = clock.now().add(const Duration(seconds: 30));
  while (!isTrue()) {
    if (clock.now().isAfter(end)) fail('The game stands still');
    await tester.pump(_frame);
  }
}

/// Waits until the feedback on [question] is over.
Future<void> seeFeedback(
  WidgetTester tester,
  Question question,
  GameState Function() state,
) async {
  await play(tester, const Duration(milliseconds: 1700));
  await playUntil(
    tester,
    () => state().stage == GameStage.finished || state().question != question,
  );
}

/// Taps [target] as soon as it is there and nothing covers it.
Future<void> tapSoon(WidgetTester tester, Finder target) async {
  final ready = target.hitTestable();
  await playUntil(tester, () => tester.any(ready));
  await tester.tap(ready);
  await tester.pump();
}

/// Scrolls to the button with [words] and taps it.
Future<void> press(WidgetTester tester, String words) async {
  final button = find.text(words);
  await playUntil(tester, () => tester.any(button));
  await tester.ensureVisible(button.last);
  await tapSoon(tester, button);
  await play(tester, const Duration(milliseconds: 600));
}

Finder answerKey(String label) => find.byWidgetPredicate(
  (widget) => widget is AnswerKey && widget.label == label,
);

/// Waits for the show to end, then answers [question].
Future<void> giveAnswer(
  WidgetTester tester,
  Question question, {
  bool right = true,
  Future<void> Function(int ms)? wait,
}) async {
  final pause = wait ?? (int ms) => play(tester, Duration(milliseconds: ms));
  await pause(question.showMs == 0 ? 0 : question.showMs + 100);
  final request = find.text(askFor(question, answering: true));
  await playUntil(tester, () => tester.any(request));
  Future<void> tap(String label) async {
    await tester.tap(answerKey(label));
    await tester.pump(const Duration(milliseconds: 16));
  }

  switch (question) {
    case OrderQuestion(:final answer):
      for (final shape in right ? answer : answer.reversed) {
        await tap(shape.title);
      }
    case WeighQuestion(:final answer):
      await tap('${right ? answer : answer % 12 + 1}');
    case CalculationQuestion(:final answer):
      for (final digit in '${right ? answer : answer + 1}'.split('')) {
        await tap(digit);
      }
      await tap(say('OK', 'تم'));
    case MemoryQuestion(:final answer):
      if (right) {
        for (final shape in answer) {
          await tap(shape.title);
        }
      } else {
        await tap(Shape.values.firstWhere((one) => one != answer.first).title);
      }
    case VisualQuestion(:final answer):
      await tap('${right ? answer : answer % 12 + 1}');
    case PictureQuestion():
      final swaps = right
          ? swapsFor(question)
          : List.filled(question.swaps, (0, 1));
      for (final (a, b) in swaps) {
        for (final place in [a, b]) {
          await tapPlace(tester, find.byType(PicturePieces).last, place, (
            question.columns,
            question.rows,
          ));
        }
        await play(tester, const Duration(milliseconds: 200));
      }
    case PathQuestion():
      for (final place in (right ? question.answer : wrongPath(question)).skip(
        1,
      )) {
        await tapPlace(tester, find.byType(NumberGrid).last, place, (
          question.columns,
          question.rows,
        ));
      }
    case NumberQuestion(:final answer):
      for (final digit in (right ? answer : '1').split('')) {
        await tap(digit);
      }
      await tap(say('OK', 'تم'));
    case SpotlightQuestion(:final object, :final options):
      final other = options.firstWhere((one) => one != object);
      await tap((right ? object : other).title);
    case FloodQuestion():
      // Two colours in turn never fill a board of three or more.
      final [one, other, ...] = question.tints
          .where((tint) => tint != question.start.first)
          .toList();
      final picks = right
          ? question.answer
          : List.generate(question.moves, (i) => i.isEven ? one : other);
      for (final tint in picks) {
        await tapSpot(tester, tint.title);
      }
    // These three can only be right, or run out of time.
    case CandyQuestion() || UntangleQuestion() || LampsQuestion() when !right:
      await pause(question.limitMs);
    case CandyQuestion(:final answer):
      for (final (from, to) in answer) {
        for (final jar in [from, to]) {
          await tapSpot(tester, 'Jar ${jar + 1},');
        }
      }
    case UntangleQuestion():
      await untangle(tester, question);
    case LampsQuestion(:final start, :final answer, :final columns):
      for (var place = 0; place < start.length; place++) {
        var piece = start[place];
        while (piece != answer[place]) {
          final (row, column) = (place ~/ columns + 1, place % columns + 1);
          await tapSpot(tester, 'Row $row, column $column,');
          piece = LampsQuestion.turned(piece, 1);
        }
      }
  }
}

/// Taps the spot whose label starts with [label].
Future<void> tapSpot(WidgetTester tester, String label) async {
  final spot = find.byWidgetPredicate(
    (widget) => widget is TapSpot && widget.label.startsWith(label),
  );
  await tester.tap(spot.last);
  await tester.pump(const Duration(milliseconds: 16));
}

/// Drags the stars to the answer one by one, until no lines cross.
Future<void> untangle(WidgetTester tester, UntangleQuestion question) async {
  final spots = [...question.start];
  final box = tester.getRect(find.byType(UntangleView).last);
  Offset at(Spot spot) =>
      box.topLeft +
      UntangleView.toScreen(
        Offset(spot.$1.toDouble(), spot.$2.toDouble()),
        box.width,
      );
  // A star that still has to move can be in the way of a finger that takes
  // another one, so each goes to its place at once.
  for (var star = 0; star < spots.length; star++) {
    if (question.isSolved(spots)) return;
    await tester.dragFrom(
      at(spots[star]),
      at(question.answer[star]) - at(spots[star]),
    );
    await tester.pump(const Duration(milliseconds: 16));
    spots[star] = question.answer[star];
  }
}

/// The question of the Classic round on screen.
ClassicTask classicTask(WidgetTester tester) =>
    tester.widget<ClassicBoard>(find.byType(ClassicBoard).last).task;

String get _timeUp => say('Time’s up!', 'انتهى الوقت!');

/// Whether a Classic round is on screen and still has time.
bool isClassicOpen(WidgetTester tester) =>
    tester.any(find.byType(RoundView)) && !tester.any(find.text(_timeUp));

/// Answers the Classic question on screen as soon as it is open. The time may
/// run out before that.
Future<void> giveClassicAnswer(
  WidgetTester tester, {
  bool right = true,
  Future<void> Function(int ms)? wait,
}) async {
  final pause = wait ?? (int ms) => play(tester, Duration(milliseconds: ms));
  final task = classicTask(tester);
  final request = find.text(task.exercise.ask(answering: true));
  for (var i = 0; i < 100 && !tester.any(request); i++) {
    if (!isClassicOpen(tester)) return;
    await pause(50);
  }
  // Nobody answers before the question has landed.
  await pause(250);
  await answerClassicTask(tester, task, right: right, pause: pause);
}

/// Taps the answer to [task], as far as the time allows.
Future<void> answerClassicTask(
  WidgetTester tester,
  ClassicTask task, {
  required Future<void> Function(int ms) pause,
  bool right = true,
}) async {
  Future<void> tap(String label, {required int thenWait}) async {
    if (tester.any(find.text(_timeUp))) return;
    final spot = find.byWidgetPredicate(
      (widget) =>
          (widget is TapSpot && widget.label == label) ||
          (widget is AnswerKey && widget.label == label) ||
          (widget is Semantics && widget.properties.label == label),
    );
    if (!tester.any(spot)) return;
    await tester.tap(spot.last, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 16));
    await pause(thenWait);
  }

  Future<void> type(Object answer) async {
    final typed = right
        ? '$answer'
        : '$answer'.split('').map((one) => one == '1' ? '2' : '1').join();
    for (final digit in typed.split('')) {
      await tap(digit, thenWait: 150);
    }
  }

  switch (task) {
    case BallsTask(:final balls, :final answer):
      final place = right ? answer : (answer + 1) % balls.length;
      await tap('${say('Ball', 'الكرة')} ${place + 1}', thenWait: 0);
    case WindowsTask(:final side, :final lit):
      final dark = List.generate(
        side * side,
        (place) => place,
      ).firstWhere((place) => !lit.contains(place));
      for (final place in right ? lit : [lit.first, dark]) {
        final (window, floor) = (place % side + 1, side - place ~/ side);
        await tap(
          say(
            'Window $window on floor $floor',
            'النافذة $window في الطابق $floor',
          ),
          thenWait: 200,
        );
      }
    case SumTask(:final answer):
      await type(answer);
    case WebTask(:final threads, :final answer):
      final thread = right ? answer : (answer + 1) % threads;
      await tap('${thread + 1}', thenWait: 0);
    case StarsTask(:final answer, :final choices):
      final other = choices.firstWhere((one) => one != answer);
      await tap('${right ? answer : other}', thenWait: 0);
    case ShapesTask(:final sequence):
      final other = Shape.values.firstWhere((one) => one != sequence.first);
      for (final shape in right ? sequence : [other]) {
        await tap(shape.title, thenWait: 180);
      }
    case ClocksTask(:final answer):
      await type(answer);
    case SliderTask(:final tiles):
      if (!right) {
        await tap(say('Skip', 'تخطٍّ'), thenWait: 0);
        return;
      }
      var now = tiles;
      for (final place in SliderTask.solve(tiles)) {
        await tap(
          'Place ${place + 1} has tile ${now[place] + 1}',
          thenWait: 200,
        );
        now = SliderTask.after(now, place);
      }
    case LeavesTask(:final kinds, :final answer):
      final kind = right ? answer : kinds.firstWhere((one) => one != answer);
      await tap(kind.title, thenWait: 0);
    case SpotTask(:final question):
      final object = right
          ? question.object
          : question.options.firstWhere((one) => one != question.object);
      await tap(object.title, thenWait: 0);
    case PhoneTask(:final digits):
      await type(digits);
    case BoxesTask(:final boxes, :final colours):
      final wrong = [boxes.first, colours.firstWhere((one) => one != boxes[1])];
      for (final tint in right ? boxes : wrong) {
        await tap(tint.title, thenWait: 180);
      }
    case AliensTask(:final numbers, :final place):
      final alien = right ? place : (place + 1) % numbers.length;
      await tap(
        say('Alien with ${numbers[alien]}', 'الفضائي صاحب ${numbers[alien]}'),
        thenWait: 0,
      );
    case TrainTask(:final answer):
      await type(answer);
    case WeightsTask(:final answer):
      await tap('${right ? answer : answer % 12 + 1}', thenWait: 0);
    case OddTask(:final pictures, :final answer):
      final place = right ? answer : (answer + 1) % pictures.length;
      final spots = find.byWidgetPredicate(
        (widget) => widget is TapSpot && widget.child != null,
      );
      if (!tester.any(spots)) return;
      await tester.tap(spots.at(place), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 16));
    default:
      throw ArgumentError.value(task, 'task');
  }
}

/// Plays a Classic round until its time is up.
Future<void> playClassicRound(
  WidgetTester tester, {
  bool Function(int index)? right,
}) async {
  for (var i = 0; isClassicOpen(tester); i++) {
    final task = classicTask(tester);
    // About as fast as a good player.
    await play(tester, const Duration(milliseconds: 1500));
    await giveClassicAnswer(tester, right: right?.call(i) ?? true);
    await playUntil(
      tester,
      () => !isClassicOpen(tester) || classicTask(tester) != task,
    );
  }
  await playUntil(tester, () => !tester.any(find.byType(RoundView)));
}

/// Plays the four Classic rounds from the home page and back to it. Every
/// round goes a little worse than the one before.
Future<void> playClassicDay(WidgetTester tester, ProviderContainer app) async {
  await press(tester, 'Play Classic');
  await press(tester, 'Start');
  final exercises = app.read(classicGameProvider(null)).exercises;
  for (final (place, exercise) in exercises.indexed) {
    await press(tester, 'Go');
    await playClassicRound(tester, right: (index) => index % (6 - place) > 0);
    final round = app.read(classicGameProvider(null)).finished.last;
    expect(round.exercise, exercise);
    // A picture takes far longer than a sum.
    expect(round.rightCount, greaterThan(exercise == Exercise.slider ? 1 : 3));
    await play(tester, const Duration(milliseconds: 1900));
    expect(find.text(roundCount(round)), findsOneWidget);
    if (place < exercises.length - 1) {
      await press(tester, 'Next: ${exercises[place + 1].title}');
    }
  }
  await press(tester, 'See your brain');
  await play(tester, const Duration(seconds: 7));
  expect(find.textContaining('of 4,000 points'), findsOneWidget);
  await press(tester, 'Back to home');
  expect(find.text('Classic brain'), findsOneWidget);
}

/// Taps the middle of a [place] in a grid of [size], in columns and rows.
Future<void> tapPlace(
  WidgetTester tester,
  Finder grid,
  int place,
  (int, int) size,
) async {
  final (columns, rows) = size;
  final box = tester.getRect(grid);
  await tester.tapAt(
    box.topLeft +
        Offset(
          (place % columns + 0.5) * box.width / columns,
          (place ~/ columns + 0.5) * box.height / rows,
        ),
  );
  await tester.pump(const Duration(milliseconds: 16));
}

/// The fewest swaps that rebuild the picture.
List<(int, int)> swapsFor(PictureQuestion question) {
  if (!question.neighboursOnly) {
    var pieces = question.start;
    final swaps = <(int, int)>[];
    for (var place = 0; place < pieces.length; place++) {
      final from = pieces.indexOf(place);
      if (from == place) continue;
      swaps.add((place, from));
      pieces = PictureQuestion.swapped(pieces, place, from);
    }
    return swaps;
  }
  final seen = {question.start.join()};
  var edge = [(question.start, <(int, int)>[])];
  while (true) {
    final next = <(List<int>, List<(int, int)>)>[];
    for (final (pieces, swaps) in edge) {
      if (PictureQuestion.isSolved(pieces)) return swaps;
      for (var a = 0; a < pieces.length; a++) {
        for (final b in [a + 1, a + question.columns]) {
          if (b >= pieces.length || !question.canSwap(a, b)) continue;
          final moved = PictureQuestion.swapped(pieces, a, b);
          if (seen.add(moved.join())) next.add((moved, [...swaps, (a, b)]));
        }
      }
    }
    edge = next;
  }
}

/// A path to the last corner that doesn't add up.
List<int> wrongPath(PathQuestion question) {
  final PathQuestion(:columns, :rows) = question;
  final paths = [
    [
      for (var column = 0; column < columns; column++) column,
      for (var row = 1; row < rows; row++) row * columns + columns - 1,
    ],
    [
      for (var row = 0; row < rows; row++) row * columns,
      for (var column = 1; column < columns; column++)
        (rows - 1) * columns + column,
    ],
  ];
  return paths.firstWhere((one) => question.totalOf(one) != question.target);
}

/// Plays today's test from the screen that is open, until [until] questions
/// are answered.
Future<void> answerDaily(
  WidgetTester tester,
  ProviderContainer app, {
  required int until,
  bool Function(int index)? right,
}) async {
  GameState state() => app.read(dailyGameProvider);
  int answered() {
    final progress = app.read(progressProvider);
    return progress.run?.outcomes.length ??
        (progress.results.isEmpty ? 0 : DailyTest.length);
  }

  while (answered() < until) {
    if (state().stage != GameStage.playing) {
      await tapSoon(
        tester,
        find.text(state().stage == GameStage.intro ? 'Go' : 'Continue'),
      );
    }
    final index = answered();
    final question = state().question;
    await giveAnswer(tester, question, right: right?.call(index) ?? true);
    expect(answered(), index + 1);
    await seeFeedback(tester, question, state);
  }
}

/// Hides and shows the app, like a phone call or the home button.
Future<void> leaveAndReturn(WidgetTester tester) async {
  void send(AppLifecycleState state) =>
      tester.binding.handleAppLifecycleStateChanged(state);
  send(AppLifecycleState.inactive);
  send(AppLifecycleState.hidden);
  send(AppLifecycleState.paused);
  await tester.pump();
  send(AppLifecycleState.hidden);
  send(AppLifecycleState.inactive);
  send(AppLifecycleState.resumed);
  await tester.pump();
}
