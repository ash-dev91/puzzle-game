import 'dart:async';
import 'dart:io';

import 'package:brain_crown/data/database.dart';
import 'package:brain_crown/data/settings.dart';
import 'package:brain_crown/main.dart' as game;
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import '../test/support/sample_player.dart';

/// How much slower than normal the clock runs. An AI tester needs about ten
/// seconds to look at the screen and tap once.
const _slowness = 5.0;

/// Whether the first start finds the save of a player of two weeks, with every
/// Classic exercise open.
const _hasSavedGame = bool.fromEnvironment('SAVED_GAME');

/// How long the game waits between two frames. The testers only look at still
/// pictures, and a virtual phone that draws without a break crashes after some
/// minutes.
const _betweenFrames = Duration(milliseconds: 120);

/// The real game, slow enough for the testers in `testers/personas.json`.
/// Never give this copy to a person.
Future<void> main() async {
  _FewFrames();
  timeDilation = _slowness;
  if (_hasSavedGame) await _saveSampleOnce();
  await game.main();
}

/// Draws a few frames per second instead of 60 or more.
class _FewFrames extends WidgetsFlutterBinding {
  Timer? _next;

  @override
  void scheduleFrame() {
    if (_next != null) return;
    _next = Timer(_betweenFrames, () {
      _next = null;
      super.scheduleFrame();
    });
  }
}

/// Leaves an existing save alone, so that a tester can erase the sample.
Future<void> _saveSampleOnce() async {
  final folder = await getApplicationSupportDirectory();
  final isDone = File('${folder.path}/sample_saved');
  if (isDone.existsSync()) return;
  final database = AppDatabase();
  // Today's test is still open.
  final yesterday = Day.of(DateTime.now()) + -1;
  final rounds = [...classicDays(14, last: yesterday, score: 500)];
  // The streak has to fit the days that the calendar shows.
  var streak = const Streak();
  for (final day in {for (final (day, _) in rounds) day}) {
    streak = streak.afterTest(day);
  }
  final sample = weekOfProgress(lastDay: yesterday).copyWith(streak: streak);
  await saveProgress(database, sample);
  for (final (day, round) in rounds) {
    await database.saveRound(round, day: day, ofDay: true, progress: sample);
  }
  await database.saveSettings(const Settings(isWelcomed: true));
  await database.close();
  isDone.createSync();
}
