import 'dart:math';

import 'package:brain_engine/src/player_log.dart';
import 'package:brain_engine/src/puzzles/area.dart';
import 'package:brain_engine/src/puzzles/puzzle.dart';
import 'package:brain_engine/src/scoring/score.dart';

/// Shows whether the four areas are equally hard for real players.
class PlayersReport {
  /// Puts [logs] together. A player who sent more than one file counts once,
  /// with the longest.
  factory of(Iterable<PlayerLog> logs) {
    final players = <PlayerLog>[];
    for (final log in logs) {
      final known = players.indexWhere(log.isSamePlayerAs);
      if (known < 0) {
        players.add(log);
      } else if (log.answers.length > players[known].answers.length) {
        players[known] = log;
      }
    }
    return PlayersReport._([
      for (final player in players)
        if (player.averages != null) player,
    ]);
  }

  new _(this.players);

  /// The largest gap between two areas that the plan allows.
  static const double allowedGap = 5;

  /// Everyone who finished a daily test.
  final List<PlayerLog> players;

  /// How many daily tests they finished together.
  int get tests =>
      players.fold(0, (sum, player) => sum + player.results.length);

  /// The average of each area. Every player counts the same, however often
  /// they played.
  late final Map<Area, double> averages = {
    for (final area in Area.values)
      area: _average([for (final player in players) player.averages![area]!]),
  };

  /// The gap between the highest and the lowest area.
  double get gap => averages[_highest]! - averages[_lowest]!;

  /// How far [gap] can be off by luck, with 95% certainty. It halves with four
  /// times as many tests.
  double get luck {
    final gaps = [
      for (final player in players)
        for (final result in player.results.values)
          result.scores[_highest]! - result.scores[_lowest]!,
    ];
    if (gaps.length < 2) return 100;
    final middle = _average(gaps);
    final squares = gaps.fold<double>(
      0,
      (sum, one) => sum + pow(one - middle, 2),
    );
    return 2 * sqrt(squares / (gaps.length - 1) / gaps.length);
  }

  late final Area _highest = Area.values.reduce(
    (a, b) => averages[b]! > averages[a]! ? b : a,
  );

  late final Area _lowest = Area.values.reduce(
    (a, b) => averages[b]! < averages[a]! ? b : a,
  );

  /// Every daily answer to each puzzle and step.
  Map<(Puzzle, int), List<Outcome>> get _outcomes {
    final found = <(Puzzle, int), List<Outcome>>{};
    for (final player in players) {
      for (final LoggedAnswer(:mode, :outcome) in player.answers) {
        if (mode != LoggedAnswer.daily) continue;
        found
            .putIfAbsent((outcome.puzzle, outcome.step), () => [])
            .add(outcome);
      }
    }
    return found;
  }

  static double _average(Iterable<num> values) => values.isEmpty
      ? 0
      : values.fold<double>(0, (sum, one) => sum + one) / values.length;

  @override
  String toString() {
    if (players.isEmpty) return 'Nobody has finished a daily test yet.';
    final outcomes = _outcomes;
    return [
      '${players.length} players finished $tests daily tests.',
      '',
      'Average in each area',
      for (final MapEntry(key: area, value: average) in averages.entries)
        '${area.name.padRight(12)}${average.toStringAsFixed(1).padLeft(6)}',
      '',
      _verdict,
      '',
      'Daily questions      answers   right  points    time',
      for (final puzzle in Puzzle.values)
        for (var step = 1; step <= 12; step++)
          if (outcomes[(puzzle, step)] case final answers?)
            _line('${puzzle.name}, step $step', answers),
    ].join('\n');
  }

  String get _verdict {
    final size =
        'The gap is ${gap.toStringAsFixed(1)} points, give or take '
        '${luck.toStringAsFixed(1)}. The plan allows ${allowedGap.round()}.';
    if (gap <= allowedGap) return size;
    return gap - luck > allowedGap
        ? '$size The areas are not equally hard.'
        : '$size This can still be luck, so wait for more tests.';
  }

  static String _line(String name, List<Outcome> answers) {
    String percent(Iterable<num> parts) =>
        '${(_average(parts) * 100).round()}%'.padLeft(8);
    return [
      name.padRight(20),
      '${answers.length}'.padLeft(8),
      percent(answers.map((one) => one.right ? 1 : 0)),
      percent(answers.map((one) => one.score(1))),
      percent(answers.map(_timePart)),
    ].join();
  }

  static double _timePart(Outcome outcome) => outcome.usedMs / outcome.limitMs;
}
