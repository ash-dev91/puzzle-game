import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/data/reminders.dart';
import 'package:brain_crown/data/settings.dart';
import 'package:brain_crown/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_tester.dart';

class _Phone extends Fake implements Reminders {
  /// Every list of times that the phone was given.
  final List<List<DateTime>> given = [];

  @override
  Future<void> set(List<DateTime> times) async => given.add(times);
}

void main() {
  late TestClock clock;

  Future<ProviderContainer> open({Reminders? reminders, int? time}) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    await database.saveSettings(Settings(reminder: time));
    final app = await openGame(
      database,
      clock: clock.call,
      reminders: reminders,
    );
    // Runs first, so that every save is done before the database closes.
    addTearDown(app.dispose);
    addTearDown(pumpEventQueue);
    return app;
  }

  setUp(() => clock = TestClock(DateTime(2027, 1, 5, 12)));

  test('there are no reminders until the player wants them', () async {
    final app = await open();
    expect(app.read(reminderTimesProvider), isEmpty);
  });

  test('reminds every day at the chosen time', () async {
    final app = await open();
    app.read(settingsProvider.notifier).turnReminder(19 * 60 + 30);
    final times = app.read(reminderTimesProvider);
    expect(times, hasLength(reminderDays));
    expect(times.first, DateTime(2027, 1, 5, 19, 30));
    expect(times.last, DateTime(2027, 1, 18, 19, 30));
  });

  test('sets the phone’s reminders again at every start', () async {
    final phone = _Phone();
    final app = await open(reminders: phone, time: 19 * 60);
    expect(phone.given.single, hasLength(reminderDays));
    app.read(settingsProvider.notifier).turnReminder(null);
    await pumpEventQueue();
    expect(phone.given.last, isEmpty);
  });

  test('leaves the phone alone while reminders are off', () async {
    final phone = _Phone();
    await open(reminders: phone);
    expect(phone.given, isEmpty);
  });

  test('skips today once the time has passed', () async {
    clock.now = DateTime(2027, 1, 5, 20);
    final app = await open();
    app.read(settingsProvider.notifier).turnReminder(19 * 60);
    expect(app.read(reminderTimesProvider).first, DateTime(2027, 1, 6, 19));
  });

  test('skips today once the test is finished', () async {
    final app = await open();
    app.read(settingsProvider.notifier).turnReminder(19 * 60);
    expect(app.read(reminderTimesProvider).first.day, 5);
    final keeper = app.read(progressProvider.notifier);
    var run = TestRun.daily(keeper.today);
    while (!run.isComplete) {
      run = keeper.answerDaily(run, missedOutcome(run.nextQuestion));
    }
    expect(app.read(reminderTimesProvider).first.day, 6);
  });
}
