import 'package:brain_engine/brain_engine.dart';
import 'package:test/test.dart';

final _monday = Day(2027, 1, 11);

TestResult _result(
  double logic,
  double calculation,
  double memory,
  double visual,
) => TestResult(
  scores: {
    Area.logic: logic,
    Area.calculation: calculation,
    Area.memory: memory,
    Area.visual: visual,
  },
  usedMs: {for (final area in Area.values) area: 1000},
);

void main() {
  final results = {
    _monday + -3: _result(50, 50, 50, 50),
    _monday + -1: _result(70, 50, 50, 50),
    _monday: _result(80, 60, 40, 70),
    _monday + 2: _result(90, 70, 50, 30),
    _monday + 6: _result(100, 50, 60, 50),
    _monday + 7: _result(0, 0, 0, 0),
  };

  test('covers Monday to Sunday, with gaps for missed days', () {
    final report = WeeklyReport.of(results, _monday)!;
    expect(report.scores[Area.logic], [80, null, 90, null, null, null, 100]);
    expect(report.averages[Area.logic], 90);
    expect(report.averages[Area.memory], 50);
  });

  test('shows the change since the week before', () {
    final report = WeeklyReport.of(results, _monday)!;
    expect(report.changes![Area.logic], 30);
    expect(report.changes![Area.calculation], 10);
    expect(WeeklyReport.of(results, _monday + -7)!.changes, isNull);
  });

  test('the tip is about the lowest average', () {
    final tied = WeeklyReport.of(results, _monday)!;
    expect(tied.averages[Area.visual], tied.averages[Area.memory]);
    expect(tied.weakest, Area.memory);
  });

  test('needs two tests in the week', () {
    expect(WeeklyReport.of(results, _monday + 7), isNull);
    expect(WeeklyReport.of(results, _monday + 14), isNull);
  });

  test('last week is the one that ended on Sunday', () {
    expect(WeeklyReport.lastWeek(_monday + 6), _monday + -7);
    expect(WeeklyReport.lastWeek(_monday + 7), _monday);
    expect(WeeklyReport.lastWeek(_monday + 13), _monday);
  });
}
