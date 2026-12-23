import 'package:brain_engine/brain_engine.dart';
import 'package:test/test.dart';

final _start = Day(2027, 1, 4);

Streak _play(List<int> days) =>
    days.fold(const Streak(), (streak, day) => streak.afterTest(_start + day));

void main() {
  test('matches the checked examples in the plan', () {
    expect(_play([0, 1, 2, 3]).current, 4);
    expect(_play([0, 1, 3, 4]).current, 4);
    expect(_play([0, 1, 3, 4, 6]).current, 1);
    expect(_play([0, 1, 3, 4, 5, 6, 7, 8, 10]).current, 9);
    expect(_play([0, 1, 4]).current, 1);
    expect(_play([0, 1, 3, 4, 5, 6, 7, 9]).current, 1);
  });

  test('finds the forgiven days of the past', () {
    List<int> rests(List<int> days) => [
      for (final day in Streak.restDays([for (final day in days) _start + day]))
        day - _start,
    ];
    expect(rests([0, 1, 3, 4]), [2]);
    expect(rests([4, 3, 1, 0]), [2]);
    expect(rests([0, 1, 3, 4, 5, 6, 7, 8, 10]), [2, 9]);
    // The second miss in a week breaks the streak, so it isn't a rest day.
    expect(rests([0, 1, 3, 4, 6, 7, 9]), [2, 8]);
    expect(rests([0, 3]), isEmpty);
  });

  test('one date never counts twice and an old date changes nothing', () {
    expect(_play([0, 1, 1, 0, 2]).current, 3);
  });

  test('remembers the best streak', () {
    final streak = _play([0, 1, 2, 3, 9, 10]);
    expect(streak.current, 2);
    expect(streak.best, 4);
  });

  test('crosses a leap day and the end of a year', () {
    var streak = const Streak();
    for (final day in ['2028-02-28', '2028-02-29', '2028-03-01']) {
      streak = streak.afterTest(Day.parse(day));
    }
    expect(streak.current, 3);
    expect(Day.parse('2028-01-01') - Day.parse('2027-12-31'), 1);
  });

  test('the date follows the clock on the phone', () {
    expect('${Day.of(DateTime(2027, 3, 28, 0, 1))}', '2027-03-28');
    expect('${Day.of(DateTime(2027, 3, 28, 23, 59))}', '2027-03-28');
  });

  test('shows zero once a streak can no longer be saved', () {
    final streak = _play([0, 1, 2]);
    expect(streak.shownOn(_start + 2), 3);
    expect(streak.shownOn(_start + 3), 3);
    expect(streak.shownOn(_start + 4), 3);
    expect(streak.shownOn(_start + 5), 0);

    final rested = _play([0, 2]);
    expect(rested.shownOn(_start + 3), 2);
    expect(rested.shownOn(_start + 4), 0);
  });
}
