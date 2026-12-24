import 'dart:async';

import 'package:brain_crown/data/account/sync_memory.dart';
import 'package:brain_crown/data/database.dart';
import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/data/settings.dart';
import 'package:brain_crown/data/sounds.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The saved game, opened before the first screen shows.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('Set in main'),
);

final savedProgressProvider = Provider<Progress>(
  (ref) => throw UnimplementedError('Set in main'),
);

final savedSettingsProvider = Provider<Settings>(
  (ref) => throw UnimplementedError('Set in main'),
);

/// Null where there is no sound, such as in tests.
final soundPlayerProvider = Provider<SoundPlayer?>((ref) => null);

/// The phone's clock. Tests replace it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final settingsProvider = NotifierProvider<SettingsKeeper, Settings>(
  SettingsKeeper.new,
);

class SettingsKeeper extends Notifier<Settings> {
  @override
  Settings build() {
    final saved = ref.watch(savedSettingsProvider);
    spokenLanguage = saved.language;
    return saved;
  }

  void change(Settings settings) {
    spokenLanguage = settings.language;
    state = settings;
    unawaited(ref.read(databaseProvider).saveSettings(settings));
  }

  /// Reminds the player each day, [minutes] after midnight, or never.
  void turnReminder(int? minutes) =>
      change(state.copyWith(reminder: () => minutes, lastReminder: minutes));
}

final progressProvider = NotifierProvider<ProgressKeeper, Progress>(
  ProgressKeeper.new,
);

/// Changes the player's progress and saves every change at once.
class ProgressKeeper extends Notifier<Progress> {
  @override
  Progress build() => ref.watch(savedProgressProvider);

  AppDatabase get _database => ref.read(databaseProvider);

  Day get today => Day.of(ref.read(clockProvider)());

  /// Notes that the next question of the daily test is on screen.
  TestRun openDailyQuestion(TestRun run) => _setRun(run.opened());

  /// Closes the question on screen without an answer. The first time in a
  /// test it is swapped for a new one, and after that it counts as wrong.
  TestRun closeDailyQuestion(TestRun run) => run.replacedIndex == null
      ? _setRun(run.replaced())
      : answerDaily(run, missedOutcome(run.nextQuestion));

  /// The test in which a question counted as wrong because the app was closed
  /// in the middle of it. The player hears about it when the test goes on.
  TestSeed? _missedIn;

  /// Deals with a test that was cut short when the app was last closed.
  void settleAfterRestart() {
    final run = state.run;
    if (run == null) return;
    if (run.isComplete) {
      finishDaily(run);
    } else if (run.openIndex != null) {
      if (run.replacedIndex != null) _missedIn = run.seed;
      closeDailyQuestion(run);
    }
  }

  /// Whether a restart used up a question of [seed]. Says so only once.
  bool takeMissed(TestSeed seed) {
    if (_missedIn != seed) return false;
    _missedIn = null;
    return true;
  }

  TestRun _setRun(TestRun run) {
    state = state.copyWith(run: () => run);
    unawaited(_database.saveRun(run));
    return run;
  }

  /// Saves an answer of the daily test, and the result with the last one.
  TestRun answerDaily(TestRun run, Outcome outcome) {
    final next = run.answered(outcome);
    _saveAnswer(
      outcome,
      mode: AnswerMode.daily,
      day: run.day,
      progress: state.copyWith(run: () => next),
    );
    if (next.isComplete) finishDaily(next);
    return next;
  }

  void answerPractice(Outcome outcome) => _saveAnswer(
    outcome,
    mode: AnswerMode.practice,
    day: today,
    progress: state,
  );

  /// Saves an answer that changes nothing else, from a trial or a challenge.
  void keepAnswer(Outcome outcome, AnswerMode mode) => unawaited(
    _database.saveAnswer(outcome, mode: mode, day: today, progress: state),
  );

  void _saveAnswer(
    Outcome outcome, {
    required AnswerMode mode,
    required Day day,
    required Progress progress,
  }) {
    final quickRun = Badge.quickRunAfter(progress.quickRun, outcome);
    state = progress.copyWith(
      quickRun: quickRun,
      badges: _withBadges(progress.badges, {
        if (quickRun >= Badge.quickAnswersNeeded) Badge.quickThinker,
      }, day),
    );
    unawaited(
      _database.saveAnswer(outcome, mode: mode, day: day, progress: state),
    );
  }

  /// Works out everything a finished daily test changes.
  void finishDaily(TestRun run) {
    final day = run.day;
    if (state.results.containsKey(day)) return;
    final result = TestResult.of(run.outcomes);
    final results = {...state.results, day: result};
    final areas = {
      for (final area in state.areas.values)
        area.area: area.afterTest(
          score: result.scores[area.area]!,
          outcomes: run.outcomes.where((one) => one.area == area.area),
        ),
    };
    final steps = {...state.steps};
    for (final puzzle in {for (final one in run.outcomes) one.puzzle}) {
      final before = state.stepOf(puzzle);
      final after = AreaProgress.stepAfterTest(
        before,
        run.outcomes.where((one) => one.puzzle == puzzle),
      );
      if (after != before) steps[puzzle] = after;
    }
    final streak = state.streak.afterTest(day);
    final earned = Badge.afterTest(
      today: result,
      yesterday: results[day + -1],
      streak: streak.current,
      crownsWon: {for (final one in results.values) ?one.crown},
      progress: areas.values,
    );
    state = state.copyWith(
      results: results,
      areas: areas,
      steps: steps,
      streak: streak,
      badges: _withBadges(state.badges, earned, day),
      run: () => null,
    );
    unawaited(_database.saveResult(day, result, state));
  }

  /// Whether a practice in [area] still adds light today. Only the first one
  /// with a right answer does.
  bool growsToday(Area area) => state.lastPractice[area] != today;

  /// Works out everything a finished practice changes.
  void finishPractice(Puzzle puzzle, PracticeRun run) {
    final day = today;
    final area = puzzle.area;
    final best = state.bestPractice[puzzle] ?? 0;
    final grows = growsToday(area);
    final areas = {
      ...state.areas,
      area: state.areas[area]!.afterPractice(run, grows: grows),
    };
    state = state.copyWith(
      areas: areas,
      steps: {...state.steps, puzzle: run.step},
      // Without a right answer nothing grew, so the next one still can.
      lastPractice: {
        ...state.lastPractice,
        if (grows && run.rightCount > 0) area: day,
      },
      bestPractice: {
        ...state.bestPractice,
        puzzle: run.score > best ? run.score : best,
      },
      badges: _withBadges(state.badges, {
        if (Badge.isFullColour(areas.values)) Badge.fullColour,
      }, day),
    );
    unawaited(_database.saveProgress(state));
  }

  /// Saves a finished round of the Classic mode. It is one of the four rounds
  /// of [day], or null when the exercise was played by itself. The last round
  /// of a day counts for the streak, just as a daily test does.
  void finishRound(RoundResult round, {required Day? day}) {
    final classic = state.classic.afterRound(round, day: day);
    var next = state.copyWith(classic: classic);
    if (day != null && classic.isFinished(day)) {
      final streak = state.streak.afterTest(day);
      next = next.copyWith(
        streak: streak,
        badges: _withBadges(state.badges, Badge.forStreak(streak.current), day),
      );
    }
    state = next;
    unawaited(
      _database.saveRound(
        round,
        day: day ?? today,
        ofDay: day != null,
        progress: next,
      ),
    );
  }

  /// Plays [exercise] at [level] from now on.
  void chooseLevel(Exercise exercise, Level level) {
    state = state.copyWith(classic: state.classic.choosing(exercise, level));
    unawaited(_database.saveClassicLevels(state.classic));
  }

  /// Plays [exercise] on [day] in place of the other one of its area.
  void swapIn(Exercise exercise, Day day) {
    state = state.copyWith(classic: state.classic.swapping(exercise, day));
    unawaited(_database.saveSwap(exercise, day));
  }

  /// Marks the open trial of [area] as started. From now on it counts as
  /// failed until it is passed.
  void startTrial(Area area) => _setArea(state.areas[area]!.afterTrialStart());

  void passTrial(Area area, Trial trial) =>
      _setArea(state.areas[area]!.afterTrialPassed(trial));

  void _setArea(AreaProgress area) {
    state = state.copyWith(areas: {...state.areas, area.area: area});
    unawaited(_database.saveProgress(state));
  }

  /// Saves a finished challenge test. It adds no growth and no streak day.
  void finishChallenge(TestRun run) {
    final result = TestResult.of(run.outcomes);
    state = state.copyWith(challenges: {...state.challenges, run.seed: result});
    unawaited(_database.saveChallenge(run.seed, result));
  }

  /// The most letters that a name can have.
  static const int longestName = 20;

  /// Calls the player [name] from now on. An empty name takes it away.
  void rename(String name) {
    final tidy = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    final short = '${tidy.characters.take(longestName)}'.trim();
    state = state.copyWith(name: () => short.isEmpty ? null : short);
    unawaited(_database.saveName(state.name));
  }

  /// Takes over the progress [after] coming together with an account.
  Future<void> takeOver(Progress after, SyncMemory memory) {
    final before = state;
    state = after;
    return _database.saveMerged(before: before, after: after, memory: memory);
  }

  /// Starts as a new player, but keeps the settings.
  Future<void> startAgain() async {
    state = Progress.fresh();
    await _database.eraseProgress();
  }

  /// Erases everything on this phone and starts as a new player.
  Future<void> eraseAll() async {
    await _database.eraseAll();
    state = Progress.fresh();
    final language = ref.read(settingsProvider).language;
    ref.read(settingsProvider.notifier).change(Settings(language: language));
  }

  /// Adds new badges, keeping the day the old ones were won.
  static Map<Badge, Day> _withBadges(
    Map<Badge, Day> won,
    Set<Badge> earned,
    Day day,
  ) => {for (final badge in earned) badge: day, ...won};
}

/// The outcome of a question the player never answered.
Outcome missedOutcome(Question question) => Outcome(
  puzzle: question.puzzle,
  step: question.step,
  right: false,
  usedMs: question.limitMs,
  limitMs: question.limitMs,
);

final feedbackProvider = Provider<Feedback>(Feedback.new);

/// Sound and vibration, each only if the player wants it.
class Feedback {
  new(this._ref);

  final Ref _ref;

  Settings get _settings => _ref.read(settingsProvider);

  void play(Sound sound) {
    if (_settings.sound) _ref.read(soundPlayerProvider)?.play(sound);
  }

  void _vibrate(Future<void> Function() pattern) {
    if (_settings.vibration) unawaited(pattern());
  }

  void tap() {
    play(Sound.tap);
    _vibrate(HapticFeedback.selectionClick);
  }

  /// A tap on a shape, which plays the note of that shape.
  void shapeTap(Shape shape) {
    play(Sound.ofShape(shape));
    _vibrate(HapticFeedback.selectionClick);
  }

  /// Something heavy that lands.
  void thud() {
    play(Sound.thud);
    _vibrate(HapticFeedback.mediumImpact);
  }

  void right() {
    play(Sound.right);
    _vibrate(HapticFeedback.successNotification);
  }

  void wrong() {
    play(Sound.wrong);
    _vibrate(HapticFeedback.errorNotification);
  }

  /// One area of the brain lighting up. [place] counts from 0.
  void lightUp(int place) {
    play(Sound.values[place]);
    _vibrate(HapticFeedback.lightImpact);
  }

  void crown() {
    play(Sound.crown);
    _vibrate(HapticFeedback.heavyImpact);
  }
}
