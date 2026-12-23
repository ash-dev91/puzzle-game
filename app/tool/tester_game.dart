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

/// Whether the first start finds the save of a player of ten days.
const _hasSavedGame = bool.fromEnvironment('SAVED_GAME');

/// The real game, slow enough for the testers in `testers/personas.json`.
/// Never give this copy to a person.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  timeDilation = _slowness;
  if (_hasSavedGame) await _saveSampleOnce();
  await game.main();
}

/// Leaves an existing save alone, so that a tester can erase the sample.
Future<void> _saveSampleOnce() async {
  final folder = await getApplicationSupportDirectory();
  final isDone = File('${folder.path}/sample_saved');
  if (isDone.existsSync()) return;
  final database = AppDatabase();
  // Today's test is still open.
  final yesterday = Day.of(DateTime.now()) + -1;
  final sample = weekOfProgress(lastDay: yesterday);
  final streak = sample.streak;
  await saveProgress(
    database,
    // The best streak has to fit the days that the calendar shows.
    sample.copyWith(
      streak: Streak(
        current: streak.current,
        best: streak.current,
        last: streak.last,
        rest: streak.rest,
      ),
    ),
  );
  await database.saveSettings(const Settings(isWelcomed: true));
  await database.close();
  isDone.createSync();
}
