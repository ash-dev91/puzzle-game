import 'dart:async';
import 'dart:ui' as ui;

import 'package:brain_crown/app.dart';
import 'package:brain_crown/data/database.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/data/sounds.dart';
import 'package:brain_crown/drawing/brain_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_fontLicence);
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final sounds = SoundPlayer(SoLoud.instance);
  final game = await openGame(
    AppDatabase(),
    sounds: sounds,
    brainShader: await ui.FragmentProgram.fromAsset(
      'shaders/living_brain.frag',
    ),
  );
  runApp(
    UncontrolledProviderScope(container: game, child: const BrainCrownApp()),
  );
  // Home doesn't wait for sound.
  unawaited(sounds.load());
}

/// Loads the saved game before the first screen shows.
Future<ProviderContainer> openGame(
  AppDatabase database, {
  SoundPlayer? sounds,
  ui.FragmentProgram? brainShader,
  DateTime Function() clock = DateTime.now,
}) async {
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(database),
      savedProgressProvider.overrideWithValue(await database.loadProgress()),
      savedSettingsProvider.overrideWithValue(await database.loadSettings()),
      soundPlayerProvider.overrideWithValue(sounds),
      brainShaderProvider.overrideWithValue(brainShader),
      clockProvider.overrideWithValue(clock),
    ],
  );
  container.read(progressProvider.notifier).settleAfterRestart();
  return container;
}

Stream<LicenseEntry> _fontLicence() async* {
  yield LicenseEntryWithLineBreaks([
    'Lexend',
  ], await rootBundle.loadString('assets/fonts/OFL.txt'));
}
