@Tags(['film'])
library;

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:brain_crown/app.dart';
import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/picture_pieces.dart';
import 'package:brain_crown/flow/classic_game.dart';
import 'package:brain_crown/flow/daily_game.dart';
import 'package:brain_crown/flow/practice_game.dart';
import 'package:brain_crown/flow/trial_game.dart';
import 'package:brain_crown/screens/classic/round_header.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_tester.dart';
import 'support/sample_player.dart';

/// Films the moving parts of the game, to watch how they move:
///
///     flutter test test/film.dart
///
/// It needs ffmpeg. The films go to `build/film`.
void main() {
  setUpAll(loadFonts);

  void scene(
    String name,
    Future<void> Function(WidgetTester tester, _Camera camera) play, {
    Progress Function()? progress,
    DateTime? time,
    bool isWelcomed = true,
  }) => testWidgets(name, (tester) async {
    final shader = await tester.runAsync(
      () => ui.FragmentProgram.fromAsset('shaders/living_brain.frag'),
    );
    final database = memoryDatabase();
    addTearDown(database.close);
    if (progress != null) await saveProgress(database, progress());
    final app = await openApp(
      tester,
      database,
      clock: () => time ?? DateTime(2027, 1, 6, 9),
      brainShader: shader,
      isWelcomed: isWelcomed,
    );
    final camera = _Camera(tester, app, name);
    await play(tester, camera);
    await camera.finish();
  }, timeout: const Timeout(Duration(minutes: 5)));

  /// Opens the daily test at the first question of [area].
  Future<void> openTestAt(
    WidgetTester tester,
    ProviderContainer app,
    int answered,
  ) async {
    final keeper = app.read(progressProvider.notifier);
    var run = TestRun.daily(keeper.today);
    for (var i = 0; i < answered; i++) {
      final question = run.nextQuestion;
      run = keeper.answerDaily(
        run,
        Outcome(
          puzzle: question.puzzle,
          step: question.step,
          right: i % 5 < 5 - i ~/ 5,
          usedMs: 4000,
          limitMs: question.limitMs,
        ),
      );
    }
    app.read(routerProvider).go('/test');
    await play(tester, const Duration(milliseconds: 900));
  }

  scene('home', progress: weekOfProgress, (tester, camera) async {
    await camera.roll(4000);
    await tester.tap(find.text('Practise'));
    await camera.roll(1000);
  });

  scene('answers', (tester, camera) async {
    await tester.tap(find.text('Start today’s test'));
    await camera.roll(2500);
    await tester.tap(find.text('Go'));
    for (final right in [true, false, true]) {
      await camera.roll(900);
      final question = camera.app.read(dailyGameProvider).question;
      await giveAnswer(tester, question, right: right, wait: camera.roll);
      await camera.roll(right ? 1200 : 1900);
    }
  });

  for (final (name, answered) in const [('memory', 10), ('sky', 15)]) {
    scene(name, (tester, camera) async {
      await openTestAt(tester, camera.app, answered);
      if (find.text('Continue').evaluate().isNotEmpty) {
        await tester.tap(find.text('Continue'));
      } else {
        await tester.tap(find.text('Go'));
      }
      final question = camera.app.read(dailyGameProvider).question;
      await giveAnswer(tester, question, wait: camera.roll);
      await camera.roll(1500);
    }, time: DateTime(2027, 1, name == 'sky' ? 7 : 6, 9));
  }

  for (final puzzle in const [
    Puzzle.picture,
    Puzzle.path,
    Puzzle.number,
    Puzzle.spotlight,
  ]) {
    scene(puzzle.key, (tester, camera) async {
      final route = '/practise/${puzzle.area.key}/practice/${puzzle.key}';
      camera.app.read(routerProvider).go(route);
      await play(tester, const Duration(milliseconds: 900));
      await tester.tap(find.text('Go'));
      await camera.roll(900);
      final question = camera.app.read(practiceGameProvider(puzzle)).question;
      if (question is PictureQuestion) {
        // A finger pulls one piece over another.
        final board = tester.getRect(find.byType(PicturePieces).last);
        final piece = board.width / question.columns;
        final finger = await tester.startGesture(
          board.topLeft + Offset(piece / 2, piece / 2),
        );
        for (var i = 0; i < 12; i++) {
          await finger.moveBy(Offset(piece / 12, 0));
          await camera.roll(34);
        }
        await finger.up();
        await camera.roll(700);
      } else {
        await giveAnswer(tester, question, wait: camera.roll);
        await camera.roll(1300);
      }
    });
  }

  scene('classic_start', (tester, camera) async {
    await tester.tap(find.text('Play Classic'));
    await camera.roll(1500);
    await tester.tap(find.text('Start'));
    await camera.roll(5200);
  });

  for (final exercise in Exercise.values) {
    scene('classic_${exercise.key}', (tester, camera) async {
      if (exercise.opensAt > 0) openAllExercises(camera.app);
      camera.app.read(routerProvider).go('/classic/exercises/${exercise.key}');
      await play(tester, const Duration(milliseconds: 900));
      await camera.roll(700);
      await tester.tap(find.text('Go'));
      await camera.roll(1500);
      for (final right in [true, false, true, true, true]) {
        await giveClassicAnswer(tester, right: right, wait: camera.roll);
        // Until the next question is on its way.
        final task = classicTask(tester);
        while (classicTask(tester) == task) {
          await camera.roll(40);
        }
        await camera.roll(800);
      }
    });
  }

  scene('classic_unlocks', (tester, camera) async {
    playClassicDays(camera.app, 4, score: 425);
    final provider = classicGameProvider(null);
    final game = camera.app.listen(provider.notifier, (_, _) {}).read()
      ..start();
    camera.app.read(routerProvider).go('/classic');
    await play(tester, const Duration(milliseconds: 900));
    for (final exercise in camera.app.read(provider).exercises) {
      game.finish(classicRound(exercise, 30));
    }
    game.next();
    await camera.roll(7500);
    await tester.tap(find.text('See what you unlocked'));
    await camera.roll(5000);
  });

  scene('classic_end', (tester, camera) async {
    final provider = classicGameProvider(null);
    final game = camera.app.listen(provider.notifier, (_, _) {}).read()
      ..start();
    final exercises = camera.app.read(provider).exercises;
    for (final (place, right) in const [17, 14, 8].indexed) {
      game.finish(classicRound(exercises[place], right));
    }
    game
      ..next()
      ..go();
    camera.app.read(routerProvider).go('/classic');
    await play(tester, const Duration(milliseconds: 900));
    while (tester.any(find.byType(RoundHeader)) &&
        tester.widget<RoundHeader>(find.byType(RoundHeader)).leftMs.value >
            6200) {
      await giveClassicAnswer(tester);
      await play(tester, const Duration(milliseconds: 1300));
    }
    await camera.roll(10500);
    await tester.tap(find.text('See your brain'));
    await camera.roll(7500);
  });

  scene('practice', (tester, camera) async {
    camera.app
        .read(routerProvider)
        .go(
          '/practise/${Puzzle.scales.area.key}/practice/${Puzzle.scales.key}',
        );
    await play(tester, const Duration(milliseconds: 900));
    await tapSoon(tester, find.text('Go'));
    for (var i = 0; i < PracticeRun.length; i++) {
      final question = camera.app
          .read(practiceGameProvider(Puzzle.scales))
          .question;
      await giveAnswer(tester, question, right: i != 2);
      if (i < PracticeRun.length - 1) {
        await play(tester, const Duration(milliseconds: 1900));
      }
    }
    await camera.roll(3500);
  });

  scene('levelup', (tester, camera) async {
    camera.app.read(routerProvider).go('/practise/logic/trial');
    await play(tester, const Duration(milliseconds: 900));
    for (var i = 0; i < Trial.length; i++) {
      // Three questions from one puzzle of the area, and two from the other.
      if (i == 0 || i == 3) await press(tester, 'Go');
      final question = camera.app.read(trialGameProvider(Area.logic)).question;
      await giveAnswer(tester, question);
      if (i < Trial.length - 1) {
        await play(tester, const Duration(milliseconds: 1700));
      }
    }
    await camera.roll(5500);
  }, progress: _readyForTrial);

  scene('welcome', isWelcomed: false, (tester, camera) async {
    await camera.roll(1500);
    for (final time in [2000, 1500]) {
      await tester.tap(find.text('Next'));
      await camera.roll(time);
    }
  });

  scene('result', (tester, camera) async {
    await openTestAt(tester, camera.app, DailyTest.length - 1);
    await tester.tap(find.text('Continue'));
    await play(tester, const Duration(milliseconds: 300));
    final question = camera.app.read(dailyGameProvider).question;
    await giveAnswer(tester, question, right: false);
    await play(tester, const Duration(milliseconds: 1400));
    await camera.roll(6500);
    await tester.ensureVisible(find.text('Back to home'));
    await tester.tap(find.text('Back to home'));
    await camera.roll(3000);
  });
}

/// A player whose Logic is ready for the Master trial.
Progress _readyForTrial() {
  final progress = weekOfProgress();
  return progress.copyWith(
    areas: {
      ...progress.areas,
      Area.logic: const AreaProgress(
        area: Area.logic,
        growth: 30,
        step: 5,
        highestStep: 5,
      ),
    },
  );
}

/// Films the screen at 30 pictures a second, while the game runs at 60.
class _Camera {
  new(this.tester, this.app, this.name) {
    folder.createSync(recursive: true);
    _film = File('${folder.path}/$name.rgba').openSync(mode: FileMode.write);
  }

  static final folder = Directory('build/film');
  static const _frame = Duration(microseconds: 16667);

  final WidgetTester tester;
  final ProviderContainer app;
  final String name;
  late final RandomAccessFile _film;

  /// Lets [ms] pass while the camera runs.
  Future<void> roll(int ms) async {
    for (var i = 0; i < ms * 60 ~/ 1000; i++) {
      await tester.pump(_frame);
      if (i.isEven) await _shoot();
    }
  }

  Future<void> _shoot() async {
    final view = tester.binding.renderViews.first;
    final layer = view.debugLayer! as OffsetLayer;
    await tester.runAsync(() async {
      final picture = await layer.toImage(Offset.zero & view.size);
      final pixels = await picture.toByteData();
      _film.writeFromSync(Uint8List.sublistView(pixels!));
      picture.dispose();
    });
  }

  Future<void> finish() async {
    _film.closeSync();
    final size = tester.binding.renderViews.first.size;
    final raw = '${folder.path}/$name.rgba';
    await tester.runAsync(() async {
      final input = [
        ...['-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgba'],
        ...['-s', '${size.width.round()}x${size.height.round()}'],
        ...['-r', '30', '-i', raw],
      ];
      for (final output in [
        ['-pix_fmt', 'yuv420p', '-crf', '18', '${folder.path}/$name.mp4'],
      ]) {
        final result = await Process.run('ffmpeg', [...input, ...output]);
        if (result.exitCode != 0) fail('${result.stderr}');
      }
    });
    File(raw).deleteSync();
  }
}
