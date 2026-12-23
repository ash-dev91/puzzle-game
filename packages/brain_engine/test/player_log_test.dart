import 'package:brain_engine/brain_engine.dart';
import 'package:brain_engine/src/players_report.dart';
import 'package:test/test.dart';

/// A player who finishes [days] daily tests and gets the first [rights]
/// questions of each area right.
PlayerLog _player({
  required int usedMs,
  required int days,
  Map<Area, int> rights = const {},
}) => PlayerLog([
  for (var day = 0; day < days; day++)
    for (var index = 0; index < DailyTest.length; index++)
      LoggedAnswer(
        day: Day(2027, 1, 1) + day,
        mode: LoggedAnswer.daily,
        outcome: Outcome(
          puzzle: TestSeed.day(Day(2027, 1, 1) + day)
              .puzzleFor(DailyTest.areaAt(index)),
          step: DailyTest.steps[DailyTest.placeInArea(index)],
          right:
              DailyTest.placeInArea(index) <
              (rights[DailyTest.areaAt(index)] ?? 3),
          usedMs: usedMs,
          limitMs: 20000,
        ),
      ),
]);

void main() {
  test('a log reads back the same', () {
    final log = _player(usedMs: 1234, days: 2);
    final again = PlayerLog.parse(log.toString().replaceAll('\n', '\r\n'));
    expect('$again', '$log');
    expect(
      '$log'.split('\n')[1],
      '2027-01-01 daily ${log.answers.first.outcome.puzzle.key} 1 right '
      '1234 20000',
    );
  });

  test('anything else is refused', () {
    final [title, first, ...] = '${_player(usedMs: 5, days: 1)}'.split('\n');
    for (final text in [
      '',
      'hello',
      first,
      '$title\n$first extra',
      '$title\n${first.replaceFirst('right', 'maybe')}',
      '$title\n${first.replaceFirst('20000', 'many')}',
      '$title\n${first.replaceFirst('2027-01-01', 'today')}',
      '$title\n2027-01-01 daily chess 1 right 5 20000',
    ]) {
      expect(() => PlayerLog.parse(text), throwsFormatException, reason: text);
    }
  });

  test('only finished daily tests count', () {
    final full = _player(usedMs: 1000, days: 2);
    final log = PlayerLog([
      ...full.answers.take(DailyTest.length + 19),
      for (final answer in full.answers)
        LoggedAnswer(
          day: answer.day,
          mode: 'practice',
          outcome: answer.outcome,
        ),
    ]);
    expect(log.results.keys, [Day(2027, 1, 1)]);
    // Steps 1, 3 and 5 are worth 10, 15 and 20 points.
    expect(log.averages, {for (final area in Area.values) area: 45.0});
    expect(const PlayerLog([]).averages, isNull);
  });

  test('every player counts the same, and only once', () {
    final early = _player(usedMs: 1000, days: 1, rights: {Area.logic: 5});
    final report = PlayersReport.of([
      early,
      _player(usedMs: 1000, days: 6, rights: {Area.logic: 5}),
      early,
      _player(usedMs: 2000, days: 1, rights: {Area.logic: 1}),
      const PlayerLog([]),
    ]);
    expect(report.players, hasLength(2));
    expect(report.tests, 7);
    expect(report.averages[Area.logic], 55);
    expect(report.averages[Area.visual], 45);
    expect(report.gap, 10);
    expect('$report', contains('The gap is 10.0 points, give or take'));
    expect('$report', contains(RegExp(r'scales, step 1 +\d+ +100% +100%')));
  });

  test('a gap is only sure after enough tests', () {
    PlayersReport play(int players) => PlayersReport.of([
      for (var player = 0; player < players; player++)
        _player(
          usedMs: 1000 + player,
          days: 1,
          rights: {Area.logic: player.isEven ? 5 : 3},
        ),
    ]);
    expect(play(4).gap, closeTo(27.5, 0.1));
    expect('${play(4)}', contains('This can still be luck'));
    expect(play(40).luck, lessThan(play(4).luck / 3));
    expect('${play(40)}', contains('The areas are not equally hard'));
  });

  test('a report without players says so', () {
    expect('${PlayersReport.of([])}', 'Nobody has finished a daily test yet.');
  });
}
