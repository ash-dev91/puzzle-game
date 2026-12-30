import 'dart:convert';

import 'package:brain_crown/app.dart';
import 'package:brain_crown/data/account/accounts.dart';
import 'package:brain_crown/data/account/firebase_accounts.dart';
import 'package:brain_crown/data/account/merge.dart';
import 'package:brain_crown/data/account/progress_text.dart';
import 'package:brain_crown/data/account/sync.dart';
import 'package:brain_crown/data/database.dart';
import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/main.dart';
import 'package:brain_crown/widgets/busy.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart' show BackButton;

import 'support/fake_accounts.dart';
import 'support/game_tester.dart';
import 'support/sample_player.dart';

final _today = Day(2027, 1, 5);

String _text(ProviderContainer phone) =>
    ProgressText.write(phone.read(progressProvider));

/// A daily test with every answer right or wrong.
void _playTest(ProviderContainer phone, Day day, {bool right = true}) {
  final keeper = phone.read(progressProvider.notifier);
  var run = TestRun.daily(day);
  while (!run.isComplete) {
    final question = run.nextQuestion;
    run = keeper.answerDaily(
      run,
      Outcome(
        puzzle: question.puzzle,
        step: question.step,
        right: right,
        usedMs: 5000,
        limitMs: question.limitMs,
      ),
    );
  }
}

void _playRounds(ProviderContainer phone, int count, {required int right}) {
  final keeper = phone.read(progressProvider.notifier);
  for (var i = 0; i < count; i++) {
    final classic = phone.read(progressProvider).classic;
    final exercise = classic.exercisesOn(_today)[i];
    keeper.finishRound(classicRound(exercise, right), day: _today);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Each phone has its own.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<ProviderContainer> openPhone(
    FakeAccounts accounts, [
    AppDatabase? saved,
  ]) async {
    final database = saved ?? memoryDatabase();
    if (saved == null) addTearDown(database.close);
    await database.saveSettings(
      (await database.loadSettings()).copyWith(isWelcomed: true),
    );
    final phone = await openGame(
      database,
      accounts: accounts,
      clock: TestClock(DateTime(2027, 1, 5, 20)).call,
    );
    addTearDown(() async {
      // Lets the last changes reach the save file.
      await pumpEventQueue();
      phone.dispose();
      await pumpEventQueue();
    });
    await pumpEventQueue();
    return phone;
  }

  Future<ProviderContainer> signedIn(FakeAccounts accounts) async {
    final phone = await openPhone(accounts);
    expect(await phone.read(syncProvider.notifier).signIn(), isTrue);
    await pumpEventQueue();
    return phone;
  }

  Future<void> sync(ProviderContainer phone) =>
      phone.read(syncProvider.notifier).sync();

  /// Opens the save file again, as after a restart.
  Future<Progress> reload(ProviderContainer phone) =>
      phone.read(databaseProvider).loadProgress();

  Progress rich() {
    var classic = const ClassicProgress();
    for (final (day, round) in classicDays(3, last: _today, score: 500)) {
      classic = classic.afterRound(round, day: day);
    }
    return weekOfProgress().copyWith(
      steps: {Puzzle.scales: 7, Puzzle.sky: 1},
      classic: classic
          .afterRound(classicRound(Exercise.balls, 30))
          .choosing(Exercise.balls, Level.junior)
          .swapping(Exercise.stars, _today),
      challenges: {
        const TestSeed.random(77): weekOfProgress().results[_today]!,
      },
    );
  }

  group('the text of a save', () {
    test('keeps everything', () {
      final text = ProgressText.write(rich());
      expect(ProgressText.write(ProgressText.read(text)), text);
      expect(
        ProgressText.write(ProgressText.read(ProgressText.write(.fresh()))),
        ProgressText.write(.fresh()),
      );
    });

    test('of version 1 has no steps or skills, and still opens', () {
      final text = ProgressText.write(rich());
      final all = jsonDecode(text) as Map<String, dynamic>..remove('steps');
      (all['classic'] as Map<String, dynamic>).remove('skills');
      final old = ProgressText.read(jsonEncode(all));
      expect(old.steps, isEmpty);
      expect(old.classic.skills, isEmpty);
      expect(old.classic.days.keys, rich().classic.days.keys);
      // The phone's own ones stay when it meets such a save.
      for (final base in [null, old]) {
        final merged = mergeProgress(base: base, local: rich(), online: old);
        expect(ProgressText.write(merged), text);
      }
    });

    test('needs a new version when the game gets new names', () {
      // If this fails, raise ProgressText.version, keep reading the older
      // text, and only then change this list.
      expect(ProgressText.version, 2);
      expect(
        [
          ...Area.values.map((one) => one.key),
          ...Level.values.map((one) => one.name),
          ...Badge.values.map((one) => one.key),
          ...Exercise.values.map((one) => one.key),
          ...Puzzle.values.map((one) => one.key),
        ].join(' '),
        _namesOfVersion2,
      );
    });

    test('eight years fit into the space that the rules allow', () {
      final result = TestResult(
        scores: {for (final area in Area.values) area: 100 / 3},
        usedMs: {for (final area in Area.values) area: 45678},
      );
      final rounds = [
        for (final area in Exercise.areasInOrder)
          classicRound(Exercise.of(area).first, 9),
      ];
      final progress = Progress.fresh().copyWith(
        results: {for (var i = 0; i < 8 * 365; i++) _today + i: result},
        classic: ClassicProgress(
          days: {for (var i = 0; i < 8 * 365; i++) _today + i: rounds},
        ),
      );
      expect(ProgressText.write(progress).length, lessThan(900000));
    });
  });

  group('merging', () {
    test('the same progress changes nothing', () {
      final one = rich();
      for (final base in [null, one, Progress.fresh()]) {
        final merged = mergeProgress(base: base, local: one, online: one);
        final growths = merged.areas.values.map((area) => area.growth);
        if (base?.results.isEmpty ?? false) {
          // Both sides grew on their own since the start.
          expect(growths, everyElement(greaterThan(0)));
        } else {
          expect(ProgressText.write(merged), ProgressText.write(one));
        }
      }
    });

    test('growth of both phones adds up, up to the end of the level', () {
      Progress grown(double growth, [Level level = Level.junior]) =>
          Progress.fresh().copyWith(
            areas: {
              for (final area in Area.values)
                area: AreaProgress(area: area, growth: growth, level: level),
            },
          );
      double merge(Progress? base, Progress local, Progress online) =>
          mergeProgress(base: base, local: local, online: online).growth;
      expect(merge(grown(10), grown(14), grown(13)), 17);
      expect(merge(grown(28), grown(30), grown(30)), 30);
      expect(merge(grown(28), grown(30), grown(35, Level.master)), 37);
      expect(merge(null, grown(14), grown(13)), 14);
    });

    test('a day played on two phones closes the gap in a streak', () {
      Progress played(List<int> back) {
        final all = weekOfProgress().results;
        var streak = const Streak();
        for (final one in back) {
          streak = streak.afterTest(_today + -one);
        }
        return Progress.fresh().copyWith(
          results: {for (final one in back) _today + -one: all[_today]!},
          streak: streak,
        );
      }

      final merged = mergeProgress(
        base: null,
        local: played([6, 5, 1, 0]),
        online: played([4, 3, 2]),
      );
      expect(merged.streak.current, 7);
      expect(merged.streak.best, 7);
    });

    test('the difficulty follows the phone that was played on', () {
      Map<Puzzle, int> merge(int? base, int? local, int? online) {
        Progress at(int? step) =>
            Progress.fresh().copyWith(steps: {Puzzle.candy: ?step});
        return mergeProgress(
          base: at(base),
          local: at(local),
          online: at(online),
        ).steps;
      }

      expect(merge(5, 5, 3), {Puzzle.candy: 3});
      expect(merge(5, 4, 5), {Puzzle.candy: 4});
      expect(merge(5, 4, 7), {Puzzle.candy: 7});
      expect(merge(null, null, 6), {Puzzle.candy: 6});
      expect(merge(null, 6, null), {Puzzle.candy: 6});
      expect(merge(null, null, null), isEmpty);
      const web = Exercise.web;
      Progress skilled(double skill) => Progress.fresh().copyWith(
        classic: ClassicProgress(skills: {web: skill}),
      );
      expect(
        mergeProgress(
          base: skilled(5),
          local: skilled(5),
          online: skilled(3.5),
        ).classic.skills,
        {web: 3.5},
      );
    });

    test('a level that was chosen on one phone reaches the other', () {
      Progress chosen(Map<Exercise, Level> levels) =>
          Progress.fresh().copyWith(classic: ClassicProgress(chosen: levels));
      Map<Exercise, Level> merge(
        Map<Exercise, Level> base,
        Map<Exercise, Level> local,
        Map<Exercise, Level> online,
      ) => mergeProgress(
        base: chosen(base),
        local: chosen(local),
        online: chosen(online),
      ).classic.chosen;
      const junior = {Exercise.web: Level.junior};
      const master = {Exercise.web: Level.master};
      expect(merge(junior, junior, master), master);
      expect(merge(junior, master, junior), master);
      // Gold frees the choice again.
      expect(merge(junior, const {}, junior), isEmpty);
    });
  });

  group('two phones', () {
    test('progress moves into a new account and on to another phone', () async {
      final cloud = FakeCloud();
      final old = await openPhone(FakeAccounts(cloud));
      _playTest(old, _today + -1);
      _playTest(old, _today);
      _playRounds(old, 4, right: 12);
      old.read(progressProvider.notifier).chooseLevel(Exercise.web, .junior);
      final before = _text(old);
      await old.read(syncProvider.notifier).signIn();
      expect(_text(old), before);

      final fresh = await signedIn(FakeAccounts(cloud));
      expect(_text(fresh), before);
      expect(ProgressText.write(await reload(fresh)), before);
    });

    test('both play on without internet and lose nothing', () async {
      final cloud = FakeCloud();
      final (one, two) = (FakeAccounts(cloud), FakeAccounts(cloud));
      final a = await signedIn(one);
      final b = await signedIn(two);
      one.isOffline = two.isOffline = true;
      _playTest(a, _today + -1);
      _playRounds(a, 1, right: 12);
      _playTest(b, _today);
      _playRounds(b, 2, right: 7);
      await sync(a);
      expect(a.read(syncProvider).problem, AccountProblem.offline);

      one.isOffline = two.isOffline = false;
      await sync(a);
      await sync(b);
      await sync(a);
      expect(a.read(syncProvider).problem, isNull);
      expect(_text(a), _text(b));
      expect(ProgressText.write(await reload(a)), _text(a));
      expect(ProgressText.write(await reload(b)), _text(b));
      final progress = a.read(progressProvider);
      expect(progress.results.keys, {_today, _today + -1});
      expect(progress.streak.current, 2);
      expect(progress.classic.roundsOn(_today), hasLength(2));
      // Two perfect tests in the same level.
      final alone = await openPhone(FakeAccounts(FakeCloud()));
      _playTest(alone, _today + -1);
      _playTest(alone, _today);
      expect(
        progress.growth,
        closeTo(alone.read(progressProvider).growth, 0.001),
      );
    });

    test('nothing is written when nothing changed', () async {
      final cloud = FakeCloud();
      final phone = await signedIn(FakeAccounts(cloud));
      await sync(phone);
      await sync(phone);
      expect(cloud.writes, 1);
    });

    test('a lost answer doesn’t count growth twice', () async {
      final accounts = FakeAccounts(FakeCloud());
      final phone = await signedIn(accounts);
      _playTest(phone, _today + -1);
      accounts.losesAnswer = true;
      await sync(phone);
      expect(phone.read(syncProvider).problem, AccountProblem.offline);
      _playTest(phone, _today);
      final before = _text(phone);
      await sync(phone);
      expect(_text(phone), before);
      expect(accounts.cloud.saves.values.single.progress, before);
    });

    test('what is played while a save is on its way stays', () async {
      final cloud = FakeCloud();
      final accounts = FakeAccounts(cloud);
      final phone = await signedIn(accounts);
      _playTest(phone, _today + -1);
      accounts.meanwhile = () => _playTest(phone, _today);
      await sync(phone);
      final after = _text(phone);
      expect(phone.read(progressProvider).results, hasLength(2));
      await sync(phone);
      expect(_text(phone), after);
      expect(cloud.saves.values.single.progress, after);
    });
  });

  group('an account', () {
    test('signing out keeps the save and clears the phone', () async {
      final cloud = FakeCloud();
      final accounts = FakeAccounts(cloud);
      final phone = await signedIn(accounts);
      _playTest(phone, _today);
      final before = _text(phone);
      accounts.isOffline = true;
      await expectLater(
        phone.read(syncProvider.notifier).signOut(),
        throwsA(AccountProblem.offline),
      );
      expect(_text(phone), before);

      accounts.isOffline = false;
      await phone.read(syncProvider.notifier).signOut();
      expect(_text(phone), ProgressText.write(.fresh()));
      expect(phone.read(settingsProvider).isWelcomed, isTrue);
      expect(cloud.saves.values.single.progress, before);

      // Somebody else can use the phone now.
      accounts.pick = 'bob@example.com';
      await phone.read(syncProvider.notifier).signIn();
      expect(phone.read(progressProvider).results, isEmpty);
      expect(cloud.saves, hasLength(2));
    });

    test('never mixes the progress of two players', () async {
      final cloud = FakeCloud();
      final accounts = FakeAccounts(cloud);
      final phone = await signedIn(accounts);
      _playTest(phone, _today);
      // Google ended the session.
      await accounts.signOut();
      await pumpEventQueue();
      expect(phone.read(syncProvider).account, isNull);
      accounts.pick = 'bob@example.com';
      await expectLater(
        phone.read(syncProvider.notifier).signIn(),
        throwsA(AccountProblem.otherAccount),
      );
      expect(phone.read(syncProvider).account, isNull);
      expect(phone.read(progressProvider).results, hasLength(1));
      accounts.pick = 'ada@example.com';
      expect(await phone.read(syncProvider.notifier).signIn(), isTrue);
    });

    test('erasing reaches the account and the other phone', () async {
      final cloud = FakeCloud();
      final a = await signedIn(FakeAccounts(cloud));
      final b = await signedIn(FakeAccounts(cloud));
      _playTest(a, _today);
      await sync(a);
      await sync(b);
      expect(b.read(progressProvider).results, hasLength(1));
      await a.read(syncProvider.notifier).eraseAll();
      await sync(b);
      expect(_text(b), ProgressText.write(.fresh()));
      expect(ProgressText.write(await reload(b)), ProgressText.write(.fresh()));
      await sync(a);
      expect(_text(a), ProgressText.write(.fresh()));
    });

    test('deleting removes the save and leaves the phone alone', () async {
      final cloud = FakeCloud();
      final a = await signedIn(FakeAccounts(cloud));
      final b = await signedIn(FakeAccounts(cloud));
      _playTest(a, _today);
      await sync(a);
      final before = _text(a);
      expect(await a.read(syncProvider.notifier).deleteAccount(), isTrue);
      expect(cloud.saves, isEmpty);
      expect(cloud.ids, isEmpty);
      expect(_text(a), before);
      expect(a.read(syncProvider).account, isNull);

      // The other phone doesn't bring the save back.
      await sync(b);
      await pumpEventQueue();
      expect(cloud.saves, isEmpty);
      expect(b.read(syncProvider).account, isNull);

      // Both can start a new account with the same address.
      expect(await a.read(syncProvider.notifier).signIn(), isTrue);
      expect(await b.read(syncProvider.notifier).signIn(), isTrue);
      expect(cloud.saves, hasLength(1));
      expect(_text(b), before);
    });

    test('an older game leaves the save of a newer one alone', () async {
      final cloud = FakeCloud();
      final phone = await signedIn(FakeAccounts(cloud));
      final id = cloud.saves.keys.single;
      const newer = OnlineSave(id: 'x', version: 99, progress: 'new');
      cloud.saves[id] = newer;
      _playTest(phone, _today);
      await sync(phone);
      expect(phone.read(syncProvider).problem, AccountProblem.oldGame);
      expect(cloud.saves[id], same(newer));
    });

    test('closing Google’s page changes nothing', () async {
      final phone = await openPhone(FakeAccounts(FakeCloud(), pick: null));
      expect(await phone.read(syncProvider.notifier).signIn(), isFalse);
      expect(phone.read(syncProvider).account, isNull);
    });
  });

  group('the name', () {
    String? nameOf(ProviderContainer phone) =>
        phone.read(progressProvider).name;

    test('is tidy and stays in the save file', () async {
      final phone = await openPhone(FakeAccounts(FakeCloud()));
      final keeper = phone.read(progressProvider.notifier)
        ..rename('  Ada \n King ');
      expect(nameOf(phone), 'Ada King');
      expect((await reload(phone)).name, 'Ada King');
      keeper.rename('a' * 50);
      expect(nameOf(phone), hasLength(20));
      keeper.rename(' ');
      expect(nameOf(phone), isNull);
      expect((await reload(phone)).name, isNull);
    });

    test('comes from Google, unless the player typed one', () async {
      final cloud = FakeCloud();
      final a = await signedIn(FakeAccounts(cloud, name: 'Ada'));
      expect(nameOf(a), 'Ada');
      final typed = await openPhone(FakeAccounts(FakeCloud(), name: 'Ada'));
      typed.read(progressProvider.notifier).rename('Countess');
      await typed.read(syncProvider.notifier).signIn();
      expect(nameOf(typed), 'Countess');
    });

    test('that was changed follows the player to other phones', () async {
      final cloud = FakeCloud();
      final a = await signedIn(FakeAccounts(cloud, name: 'Ada'));
      final b = await signedIn(FakeAccounts(cloud, name: 'Ada'));
      a.read(progressProvider.notifier).rename('Countess');
      await sync(a);
      await sync(b);
      expect(nameOf(b), 'Countess');
      final c = await signedIn(FakeAccounts(cloud, name: 'Ada'));
      expect(nameOf(c), 'Countess');
    });

    test('leaves the phone when the player signs out', () async {
      final phone = await signedIn(FakeAccounts(FakeCloud(), name: 'Ada'));
      await phone.read(syncProvider.notifier).signOut();
      expect(nameOf(phone), isNull);
      expect((await reload(phone)).name, isNull);
    });
  });

  test('the database gets only the fields that its rules allow', () async {
    final store = FakeFirebaseFirestore();
    final saves = FirestoreSaves(store);
    const save = OnlineSave(id: 'a', version: 1, progress: '{}');
    await saves.change('ada', (before) async {
      expect(before, isNull);
      return save;
    });
    await saves.change('ada', (before) async {
      expect(before!.id, 'a');
      expect(before.version, 1);
      expect(before.progress, '{}');
      return null;
    });
    final document = store.collection('saves').doc('ada');
    final data = (await document.get()).data()!;
    expect(
      data.keys,
      unorderedEquals(['id', 'version', 'progress', 'savedAt']),
    );
    await saves.delete('ada');
    expect((await document.get()).exists, isFalse);
  });

  group('the account page', () {
    Future<(ProviderContainer, FakeAccounts)> open(WidgetTester tester) async {
      final database = memoryDatabase();
      addTearDown(database.close);
      final accounts = FakeAccounts(FakeCloud());
      final app = await openApp(
        tester,
        database,
        clock: TestClock(DateTime(2027, 1, 5, 20)).call,
        accounts: accounts,
      );
      app.read(routerProvider).go('/settings');
      await play(tester, const Duration(milliseconds: 600));
      return (app, accounts);
    }

    testWidgets('signs in, out and deletes', (tester) async {
      final (app, accounts) = await open(tester);
      await press(tester, 'Account');
      await press(tester, 'Continue with Google');
      expect(find.text('ada@example.com'), findsOneWidget);
      expect(find.text('Your progress is saved.'), findsOneWidget);
      await play(tester, const Duration(seconds: 5));

      accounts.isOffline = true;
      await press(tester, 'Save now');
      expect(find.textContaining('You are offline'), findsOneWidget);
      await press(tester, 'Sign out');
      await press(tester, 'Sign out');
      expect(find.textContaining('This needs the internet'), findsOneWidget);
      expect(find.text('ada@example.com'), findsOneWidget);
      accounts.isOffline = false;
      await play(tester, const Duration(seconds: 5));

      await press(tester, 'Delete account');
      await press(tester, 'Keep my account');
      expect(accounts.cloud.saves, hasLength(1));
      await press(tester, 'Delete account');
      await press(tester, 'Delete');
      expect(accounts.cloud.saves, isEmpty);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(app.read(syncProvider).account, isNull);
      await play(tester, const Duration(seconds: 6));
    });

    testWidgets('says that it is busy until it is done', (tester) async {
      final (app, accounts) = await open(tester);
      await press(tester, 'Account');
      accounts.delay = const Duration(seconds: 2);
      await press(tester, 'Continue with Google');
      expect(find.text('Signing in…'), findsOneWidget);
      // Nothing below can be tapped.
      await tester.tap(find.byType(BackButton), warnIfMissed: false);
      await play(tester, const Duration(seconds: 2));
      expect(find.text('Account'), findsOneWidget);
      await play(tester, const Duration(seconds: 3));
      expect(find.text('Signing in…'), findsNothing);
      expect(find.textContaining('You are signed in.'), findsOneWidget);
      await play(tester, const Duration(seconds: 6));

      // It also ends when something goes wrong.
      accounts.isOffline = true;
      await press(tester, 'Save now');
      expect(find.text('Saving…'), findsWidgets);
      await play(tester, const Duration(seconds: 2));
      expect(find.text('Saving…'), findsNothing);
      expect(find.byType(Spinner), findsNothing);
      expect(app.read(busyProvider), isNull);
      expect(find.textContaining('You are offline'), findsOneWidget);
      await play(tester, const Duration(seconds: 6));
    });

    testWidgets('says why nobody is signed in', (tester) async {
      const code =
          'C2:42:0C:59:9B:99:42:44:F5:D2:C0:44:D9:76:17:89:A3:B9:DC:51';
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('brain_crown/copy'),
        (call) async => code,
      );
      final (_, accounts) = await open(tester);
      await press(tester, 'Account');
      accounts.pick = null;
      await press(tester, 'Continue with Google');
      expect(find.textContaining('You are not signed in.'), findsOneWidget);
      await play(tester, const Duration(seconds: 6));

      accounts.isStrange = true;
      await press(tester, 'Continue with Google');
      expect(find.textContaining('this copy of the game'), findsOneWidget);
      expect(find.text(code), findsOneWidget);
      await play(tester, const Duration(seconds: 22));
    });

    test('Google’s words tell a refused copy from a closed page', () {
      bool isStrange(String words) => isStrangeCopy(
        GoogleSignInException(
          code: GoogleSignInExceptionCode.canceled,
          description: words,
        ),
      );
      expect(isStrange('[16] Account reauth failed.'), isTrue);
      expect(
        isStrange('[28444] Developer console is not set up correctly.'),
        isTrue,
      );
      expect(isStrange('activity is cancelled by the user.'), isFalse);
      expect(isStrange('[16] Cancelled by user.'), isFalse);
    });

    testWidgets('a new player sees that the sign-in worked', (tester) async {
      final database = memoryDatabase();
      addTearDown(database.close);
      final accounts = FakeAccounts(FakeCloud(), name: 'Ada')
        ..delay = const Duration(seconds: 1);
      final app = await openApp(
        tester,
        database,
        clock: TestClock(DateTime(2027, 1, 5, 20)).call,
        accounts: accounts,
        isWelcomed: false,
      );
      app.read(routerProvider).go('/welcome/name');
      await play(tester, const Duration(milliseconds: 600));
      await press(tester, 'Continue with Google');
      expect(find.text('Signing in…'), findsOneWidget);
      await play(tester, const Duration(seconds: 3));
      expect(find.textContaining('You are signed in.'), findsOneWidget);
      expect(find.textContaining('Ada'), findsOneWidget);
      await play(tester, const Duration(seconds: 6));
    });

    testWidgets('changes go out by themselves, but not during a game', (
      tester,
    ) async {
      final (app, accounts) = await open(tester);
      await app.read(syncProvider.notifier).signIn();
      final cloud = accounts.cloud;
      _playTest(app, _today + -1);
      await play(tester, const Duration(seconds: 6));
      expect(cloud.saves.values.single.progress, _text(app));

      app.read(routerProvider).go('/classic');
      await play(tester, const Duration(milliseconds: 600));
      _playTest(app, _today);
      await play(tester, const Duration(seconds: 6));
      expect(cloud.saves.values.single.progress, isNot(_text(app)));
      app.read(routerProvider).go('/');
      await play(tester, const Duration(milliseconds: 600));
      expect(cloud.saves.values.single.progress, _text(app));
      await play(tester, const Duration(seconds: 6));
    });

    testWidgets('news waits until a game is over', (tester) async {
      final (app, accounts) = await open(tester);
      await app.read(syncProvider.notifier).signIn();
      final cloud = accounts.cloud;
      final MapEntry(key: id, value: save) = cloud.saves.entries.single;
      app.read(routerProvider).go('/classic');
      await play(tester, const Duration(milliseconds: 600));
      cloud.saves[id] = OnlineSave(
        id: save.id,
        version: 1,
        progress: ProgressText.write(weekOfProgress()),
      );
      await app.read(syncProvider.notifier).sync();
      expect(app.read(progressProvider).results, isEmpty);
      app.read(routerProvider).go('/');
      await play(tester, const Duration(milliseconds: 600));
      expect(app.read(progressProvider).results, hasLength(8));
      await play(tester, const Duration(seconds: 6));
    });

    testWidgets('has large buttons and room for large text', (tester) async {
      final spoken = tester.ensureSemantics();
      final (app, _) = await open(tester);
      app.read(routerProvider).go('/settings/account');
      await play(tester, const Duration(milliseconds: 600));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await app.read(syncProvider.notifier).signIn();
      await play(tester, const Duration(milliseconds: 600));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      tester.view.physicalSize = const Size(320, 560);
      await play(tester, const Duration(seconds: 6));
      expect(tester.takeException(), isNull);
      spoken.dispose();
    });

    testWidgets('does not exist in a game without accounts', (tester) async {
      final database = memoryDatabase();
      addTearDown(database.close);
      final app = await openApp(
        tester,
        database,
        clock: TestClock(DateTime(2027, 1, 5, 20)).call,
      );
      app.read(routerProvider).go('/settings/account');
      await play(tester, const Duration(milliseconds: 600));
      expect(find.text('Account'), findsNothing);
      expect(find.text('Erase my data', skipOffstage: false), findsOneWidget);
    });
  });
}

const _namesOfVersion2 =
    'logic calc memory visual junior master genius first_light full_week '
    'full_month quick_thinker all_rounder comeback four_crowns full_colour '
    'balls stars leaves spot windows shapes phone boxes sums clocks aliens '
    'train web slider weights odd logic picture calc path memory number visual '
    'spotlight flood candy untangle lamps';
