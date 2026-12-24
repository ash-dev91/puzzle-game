import 'dart:math';

import 'package:brain_crown/data/progress.dart';
import 'package:brain_engine/brain_engine.dart';

/// Puts the progress of this phone and of the account together, so that
/// nothing that was won on either of them is lost.
///
/// The [base] is what both had after they last met, or null when they never
/// did. It tells growth that is new from growth that both already have.
///
/// The test that is being played stays the one of [local].
Progress mergeProgress({
  required Progress? base,
  required Progress local,
  required Progress online,
}) {
  final results = {...local.results, ...online.results};
  final classic = _mergeClassic(base?.classic, local.classic, online.classic);
  final merged = Progress(
    // A name that was chosen for the account wins over a new phone's.
    name: _changed(
      base?.name,
      local.name,
      online.name,
      (local, online) => online ?? local,
    ),
    areas: {
      for (final area in Area.values)
        area: _mergeArea(
          base?.areas[area],
          local.areas[area]!,
          online.areas[area]!,
        ),
    },
    bestPractice: _union(local.bestPractice, online.bestPractice, max),
    lastPractice: _union(local.lastPractice, online.lastPractice, _later),
    steps: _mergeSkills(base?.steps, local.steps, online.steps),
    results: results,
    challenges: {...local.challenges, ...online.challenges},
    badges: _union(
      local.badges,
      online.badges,
      (one, other) => one < other ? one : other,
    ),
    quickRun: local.quickRun,
    run: results.containsKey(local.run?.day) ? null : local.run,
    classic: classic,
  );
  return merged.copyWith(
    streak: _mergeStreak(local.streak, online.streak, merged.playedDays),
  );
}

AreaProgress _mergeArea(
  AreaProgress? base,
  AreaProgress local,
  AreaProgress online,
) {
  final level = Level.values[max(local.level.index, online.level.index)];
  final grown = base == null ? 0.0 : local.growth - base.growth;
  return AreaProgress(
    area: local.area,
    growth: min(
      level.ceiling,
      max(local.growth, online.growth + max(0.0, grown)),
    ),
    step: _changed(base?.step, local.step, online.step, max),
    highestStep: max(local.highestStep, online.highestStep),
    level: level,
    // A trial belongs to the level that it leads out of.
    trialResting: local.level == online.level
        ? _changed(
            base?.trialResting,
            local.trialResting,
            online.trialResting,
            (one, other) => one || other,
          )
        : (local.level == level ? local : online).trialResting,
  );
}

ClassicProgress _mergeClassic(
  ClassicProgress? base,
  ClassicProgress local,
  ClassicProgress online,
) => ClassicProgress(
  days: _union(local.days, online.days, _mergeRounds),
  best: _union(local.best, online.best, max),
  chosen: {
    for (final exercise in {...local.chosen.keys, ...online.chosen.keys})
      exercise: ?_changed(
        base?.chosen[exercise],
        local.chosen[exercise],
        online.chosen[exercise],
        (local, online) => local ?? online,
      ),
  },
  swaps: {...local.swaps, ...online.swaps},
  skills: _mergeSkills(base?.skills, local.skills, online.skills),
);

/// How hard each puzzle or exercise is played. It can go down as well as up,
/// so the side that played counts, and the better one if both did.
Map<K, V> _mergeSkills<K, V extends num>(
  Map<K, V>? base,
  Map<K, V> local,
  Map<K, V> online,
) => {
  for (final key in {...local.keys, ...online.keys})
    key: ?_changed(
      base?[key],
      local[key],
      online[key],
      (local, online) => local == null || online == null
          ? local ?? online
          : max(local, online),
    ),
};

/// One round for each area. They are played in a fixed order, so a day that
/// goes on after this has no gaps.
List<RoundResult> _mergeRounds(
  List<RoundResult> local,
  List<RoundResult> online,
) {
  final rounds = {
    for (final round in [...local, ...online]) round.exercise.area: round,
  };
  return [for (final area in Exercise.areasInOrder) ?rounds[area]];
}

/// The streak over all [played] days, which can close a gap that each side had
/// by itself. No side ever loses days.
Streak _mergeStreak(Streak local, Streak online, Set<Day> played) {
  var counted = const Streak();
  for (final day in [...played]..sort()) {
    counted = counted.afterTest(day);
  }
  final all = [counted, local, online];
  final newest = all.reduce((one, other) {
    final (last, otherLast) = (one.last?.number ?? 0, other.last?.number ?? 0);
    if (last != otherLast) return last > otherLast ? one : other;
    return one.current >= other.current ? one : other;
  });
  return Streak(
    current: newest.current,
    best: all.map((one) => one.best).reduce(max),
    last: newest.last,
    rest: newest.rest,
  );
}

Day _later(Day one, Day other) => one > other ? one : other;

/// The value of the side that changed it. If both did, [both] decides.
T _changed<T>(T? base, T local, T online, T Function(T local, T online) both) {
  if (local == online || local == base) return online;
  return online == base ? local : both(local, online);
}

Map<K, V> _union<K, V>(
  Map<K, V> local,
  Map<K, V> online,
  V Function(V local, V online) both,
) => {
  ...local,
  for (final MapEntry(:key, :value) in online.entries)
    key: switch (local[key]) {
      null => value,
      final own => both(own, value),
    },
};
