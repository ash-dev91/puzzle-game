import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    hide Day;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:timezone/timezone.dart';

/// How many days ahead reminders are set. They stop for a player who stays
/// away that long, and start again when the game is opened.
const int reminderDays = 14;

/// The times to remind the player, in the phone's time zone. A day that counts
/// for the streak already gets none.
///
/// The app sets the reminders again whenever this list changes. Refresh it
/// when the app comes back, because the days have moved on.
final reminderTimesProvider = Provider<List<DateTime>>((ref) {
  final minutes = ref.watch(settingsProvider.select((one) => one.reminder));
  if (minutes == null) return const [];
  final now = ref.watch(clockProvider)();
  final today = Day.of(now);
  final isPlayed = ref.watch(
    progressProvider.select((one) => one.isPlayedOn(today)),
  );
  return [
    for (var i = isPlayed ? 1 : 0; i < reminderDays; i++)
      // DateTime moves the hour itself when summer time starts or ends.
      if (DateTime(now.year, now.month, now.day + i, 0, minutes) case final time
          when time.isAfter(now))
        time,
  ];
});

/// Null where there are no notifications, such as in tests.
final remindersProvider = Provider<Reminders?>((ref) => null);

/// The phone's own notifications.
class Reminders {
  final _plugin = FlutterLocalNotificationsPlugin();
  late final Future<bool> _isReady = _start();
  Future<void> _lastChange = Future.value();
  static final _log = Logger('Reminders');

  static NotificationDetails get _details => NotificationDetails(
    android: AndroidNotificationDetails(
      'daily_reminder',
      say('Daily reminder', 'التذكير اليومي'),
      channelDescription: say(
        'Tells you when today’s test is waiting',
        'يخبرك عندما يكون اختبار اليوم بانتظارك',
      ),
    ),
    iOS: const DarwinNotificationDetails(),
  );

  Future<bool> _start() async {
    try {
      final started = await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_reminder'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
          linux: LinuxInitializationSettings(defaultActionName: 'Open'),
        ),
      );
      return started ?? false;
    } on Object catch (error, stack) {
      _log.warning('No reminders on this device', error, stack);
      return false;
    }
  }

  /// Asks the player for permission, and says whether they gave it.
  Future<bool> askPermission() async {
    if (!await _isReady) return false;
    final allowed = switch (defaultTargetPlatform) {
      TargetPlatform.android =>
        await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission(),
      TargetPlatform.iOS =>
        await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true),
      _ => false,
    };
    return allowed ?? false;
  }

  /// Replaces every reminder with one at each of [times].
  ///
  /// Two quick changes run one after the other, so that the last one wins.
  Future<void> set(List<DateTime> times) =>
      _lastChange = _lastChange.then((_) => _replace(times));

  Future<void> _replace(List<DateTime> times) async {
    if (!await _isReady) return;
    try {
      await _plugin.cancelAll();
      for (final (id, time) in times.indexed) {
        await _plugin.zonedSchedule(
          id: id,
          title: say('Today’s brain test is ready', 'اختبار عقلك اليوم جاهز'),
          body: say('4 puzzles, about 3 minutes.', '4 ألغاز، نحو 3 دقائق.'),
          scheduledDate: TZDateTime.from(time, UTC),
          notificationDetails: _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } on Object catch (error, stack) {
      _log.warning('Could not set the reminders', error, stack);
    }
  }
}
