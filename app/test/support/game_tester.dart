import 'dart:typed_data';

import 'package:brain_crown/app.dart';
import 'package:brain_crown/data/database.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/data/sharing.dart';
import 'package:brain_crown/flow/daily_game.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/main.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

  /// The challenge code in the last text.
  ChallengeCode get lastCode =>
      ChallengeCode.tryParse(texts.last.split(' ').last)!;

  @override
  Future<void> shareText(String text) async => texts.add(text);

  @override
  Future<void> sharePicture(Uint8List png, {required String text}) async =>
      pictures.add(png);
}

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
  Sharer sharer = const Sharer(),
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
  final container = await openGame(
    database,
    clock: clock,
    extraOverrides: [sharerProvider.overrideWithValue(sharer)],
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

/// Lets [time] pass in small frames, the way a phone does.
Future<void> play(WidgetTester tester, Duration time) async {
  const frame = Duration(milliseconds: 50);
  for (var passed = Duration.zero; passed < time; passed += frame) {
    await tester.pump(frame);
  }
}

/// Scrolls to the button with [words] and taps it.
Future<void> press(WidgetTester tester, String words) async {
  await tester.ensureVisible(find.text(words));
  await tester.tap(find.text(words));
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
}) async {
  await play(
    tester,
    Duration(milliseconds: question.showMs == 0 ? 0 : question.showMs + 100),
  );
  Future<void> tap(String label) async {
    await tester.tap(answerKey(label));
    await tester.pump(const Duration(milliseconds: 16));
  }

  switch (question) {
    case OrderQuestion(:final answer):
      for (final shape in right ? answer : answer.reversed) {
        await tap(shape.name);
      }
    case WeighQuestion(:final answer):
      await tap('${right ? answer : answer % 12 + 1}');
    case CalculationQuestion(:final answer):
      for (final digit in '${right ? answer : answer + 1}'.split('')) {
        await tap(digit);
      }
      await tap('OK');
    case MemoryQuestion(:final answer):
      if (right) {
        for (final shape in answer) {
          await tap(shape.name);
        }
      } else {
        await tap(Shape.values.firstWhere((one) => one != answer.first).name);
      }
    case VisualQuestion(:final answer):
      await tap('${right ? answer : answer % 12 + 1}');
  }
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
      await tester.tap(
        find.text(state().stage == GameStage.intro ? 'Go' : 'Continue'),
      );
      await tester.pump();
    }
    final index = answered();
    await giveAnswer(
      tester,
      state().question,
      right: right?.call(index) ?? true,
    );
    expect(answered(), index + 1);
    await play(tester, const Duration(milliseconds: 1700));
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
