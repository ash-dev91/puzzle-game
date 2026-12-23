// Compares the four areas for real players.
//
// Put the files that test players sent in one folder:
//   dart run tool/compare_players.dart <folder>
import 'dart:io';

import 'package:brain_engine/brain_engine.dart';
import 'package:brain_engine/src/players_report.dart';

void main(List<String> arguments) {
  if (arguments.length != 1) {
    stderr.writeln('Usage: dart run tool/compare_players.dart <folder>');
    exitCode = 64;
    return;
  }
  final logs = <PlayerLog>[];
  for (final file in Directory(arguments.single).listSync().whereType<File>()) {
    try {
      logs.add(PlayerLog.parse(file.readAsStringSync()));
    } on FormatException catch (problem) {
      stderr.writeln('Left out ${file.path}: ${problem.message}');
    }
  }
  stdout.writeln(PlayersReport.of(logs));
}
