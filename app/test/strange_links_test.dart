import 'package:brain_crown/app.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_tester.dart';
import 'support/sample_player.dart';

// Another app on the phone can open the game at any address.
void main() {
  for (final (address, page) in [
    ('/nowhere', '/'),
    ('/practise/nothing', '/practise'),
    ('/practise/nothing/trial', '/practise'),
    ('/practise/nothing/practice/scales', '/practise'),
    ('/practise/memory/practice/nothing', '/practise/memory'),
    (
      '/practise/memory/practice/${Puzzle.of(Area.logic).first.key}',
      '/practise/memory',
    ),
    ('/result/nothing', '/'),
    ('/result/2027-1', '/'),
    ('/result/99999999999999999999-01-01', '/'),
    ('/result/2027-13-01', '/'),
    ('/calendar/report/nothing', '/calendar'),
    ('/calendar/classic/nothing', '/calendar'),
    ('/challenge/play/nothing', '/challenge'),
    ('/challenge/play/challenge-x', '/challenge'),
    ('/challenge/play/challenge--5', '/challenge'),
    ('/challenge/play/challenge-${TestSeed.numberCount}', '/challenge'),
    ('/duel/nothing', '/challenge'),
    ('/classic/exercises/nothing', '/classic/exercises'),
  ]) {
    testWidgets('$address leads to $page', (tester) async {
      final database = memoryDatabase();
      addTearDown(database.close);
      await saveProgress(database, weekOfProgress());
      final app = await openApp(
        tester,
        database,
        clock: () => DateTime(2027, 1, 14, 20),
      );
      app.read(routerProvider).go(address);
      await play(tester, const Duration(milliseconds: 900));
      expect(tester.takeException(), isNull);
      expect(app.read(routerProvider).state.uri.path, page);
    });
  }

  testWidgets('a good address still opens its page', (tester) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final progress = weekOfProgress();
    await saveProgress(database, progress);
    final app = await openApp(
      tester,
      database,
      clock: () => DateTime(2027, 1, 14, 20),
    );
    final played = progress.results.keys.last;
    for (final address in [
      '/result/$played',
      '/challenge/play/${const TestSeed.random(5)}',
      for (final puzzle in Puzzle.values)
        '/practise/${puzzle.area.key}/practice/${puzzle.key}',
    ]) {
      app.read(routerProvider).go(address);
      await play(tester, const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull);
      expect(app.read(routerProvider).state.uri.path, address);
    }
  });
}
