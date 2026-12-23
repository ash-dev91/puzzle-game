import 'dart:math';

import 'package:brain_engine/src/day.dart';
import 'package:meta/meta.dart';

/// Days in a row with a finished daily test or Classic day. One missed day in
/// any seven is a rest day: it keeps the streak but adds nothing.
@immutable
class Streak {
  /// Creates a streak from saved numbers.
  const new({this.current = 0, this.best = 0, this.last, this.rest});

  /// The streak on the last day played.
  final int current;

  /// The longest streak ever.
  final int best;

  /// The last day that counted.
  final Day? last;

  /// The last missed day that was forgiven.
  final Day? rest;

  /// The missed days that were forgiven for a player who played on [played].
  static Set<Day> restDays(Iterable<Day> played) {
    var streak = const Streak();
    final rests = <Day>{};
    for (final day in [...played]..sort()) {
      streak = streak.afterTest(day);
      if (streak.rest case final rest?) rests.add(rest);
    }
    return rests;
  }

  /// The streak after finishing the daily test or the Classic day of [day].
  Streak afterTest(Day day) {
    final last = this.last;
    if (last == null) return _next(1, day);
    final gap = day - last;
    if (gap <= 0) return this;
    if (gap == 1) return _next(current + 1, day, rest: rest);
    final missed = last + 1;
    if (gap == 2 && _canRestOn(missed)) {
      return _next(current + 1, day, rest: missed);
    }
    return _next(1, day);
  }

  /// The streak to show on [today]: zero once it can no longer be saved.
  int shownOn(Day today) {
    final last = this.last;
    if (last == null) return 0;
    final gap = today - last;
    final alive = gap <= 1 || (gap == 2 && _canRestOn(last + 1));
    return alive ? current : 0;
  }

  bool _canRestOn(Day missed) => rest == null || missed - rest! >= 7;

  Streak _next(int current, Day last, {Day? rest}) => Streak(
    current: current,
    best: max(best, current),
    last: last,
    rest: rest,
  );
}
