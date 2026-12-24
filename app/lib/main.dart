import 'dart:async';
import 'dart:ui' as ui;

import 'package:brain_crown/app.dart';
import 'package:brain_crown/data/account/accounts.dart';
import 'package:brain_crown/data/account/firebase_accounts.dart';
import 'package:brain_crown/data/account/sync.dart';
import 'package:brain_crown/data/database.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/data/reminders.dart';
import 'package:brain_crown/data/sounds.dart';
import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/drawing/brain_view.dart';
import 'package:brain_crown/language.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_fontLicence);
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await Blend.load();
  final sounds = SoundPlayer(SoLoud.instance);
  final game = await openGame(
    AppDatabase(),
    sounds: sounds,
    reminders: Reminders(),
    accounts: FirebaseAccounts.open(),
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
  Reminders? reminders,
  Accounts? accounts,
  ui.FragmentProgram? brainShader,
  DateTime Function() clock = DateTime.now,
  List<Override> extraOverrides = const [],
}) async {
  final settings = await database.loadSettings();
  spokenLanguage = settings.language;
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(database),
      savedProgressProvider.overrideWithValue(await database.loadProgress()),
      savedSettingsProvider.overrideWithValue(settings),
      soundPlayerProvider.overrideWithValue(sounds),
      remindersProvider.overrideWithValue(reminders),
      accountsProvider.overrideWithValue(accounts),
      isPlayingProvider.overrideWith(
        (ref) =>
            () => isGame(
              ref.read(routerProvider).routerDelegate.currentConfiguration.uri,
            ),
      ),
      brainShaderProvider.overrideWithValue(brainShader),
      clockProvider.overrideWithValue(clock),
      ...extraOverrides,
    ],
  );
  container.read(progressProvider.notifier).settleAfterRestart();
  if (reminders != null) _keepReminders(container, reminders);
  if (accounts != null) _keepSynced(container);
  return container;
}

/// Meets the account when the game opens, comes back and goes away, and when a
/// game ends. Changes in between go out by themselves.
void _keepSynced(ProviderContainer container) =>
    container.listen(_syncTimesProvider, (_, _) {});

final _syncTimesProvider = Provider<void>((ref) {
  final sync = ref.watch(syncProvider.notifier);
  final lifecycle = AppLifecycleListener(onShow: sync.sync, onHide: sync.sync);
  final pages = ref.watch(routerProvider).routerDelegate
    ..addListener(sync.resume);
  ref
    ..onDispose(lifecycle.dispose)
    ..onDispose(() => pages.removeListener(sync.resume));
});

/// Sets the phone's reminders now and whenever they change. Without this at
/// every start, they would run out for a player who opens the game but
/// doesn't finish the test.
void _keepReminders(ProviderContainer container, Reminders reminders) {
  container
    ..listen(reminderTimesProvider, (before, times) {
      if (before == null && times.isEmpty) return;
      unawaited(reminders.set(times));
    }, fireImmediately: true)
    // The reminders that are already set speak the old language.
    ..listen(settingsProvider.select((one) => one.language), (_, _) {
      unawaited(reminders.set(container.read(reminderTimesProvider)));
    });
}

Stream<LicenseEntry> _fontLicence() async* {
  for (final (font, file) in const [
    ('Lexend', 'OFL.txt'),
    ('Patrick Hand', 'PatrickHand-OFL.txt'),
    ('Playpen Sans Arabic', 'PlaypenSansArabic-OFL.txt'),
    ('Readex Pro', 'ReadexPro-OFL.txt'),
  ]) {
    yield LicenseEntryWithLineBreaks([
      font,
    ], await rootBundle.loadString('assets/fonts/$file'));
  }
}
