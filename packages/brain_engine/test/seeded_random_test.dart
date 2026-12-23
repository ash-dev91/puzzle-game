import 'package:brain_engine/brain_engine.dart';
import 'package:test/test.dart';

void main() {
  test('gives the check values from the plan', () {
    const key = 'v1|2027-01-05|logic|3|0';
    expect(fnv1a32(key), 2212499122);
    final random = SeededRandom.fromKey(key);
    expect(
      [random.nextUint32(), random.nextUint32(), random.nextUint32()],
      [1942365922, 678931554, 1014783357],
    );
  });

  test('builds the key in the order the plan gives', () {
    final early = TestSeed.day(Day(2026, 12, 20));
    final later = TestSeed.day(Day(2027, 1, 5));
    expect(DailyTest.key(early, Area.logic, 3), 'v1|2026-12-20|logic|3|0');
    expect(
      DailyTest.key(later, Area.calculation, 1, replacement: 1),
      'v2|2027-01-05|${later.puzzleFor(Area.calculation).key}|1|1',
    );
  });

  test('reaches every number of a range about equally often', () {
    final random = SeededRandom(1);
    final counts = List.filled(6, 0);
    for (var i = 0; i < 60000; i++) {
      counts[random.between(3, 8) - 3]++;
    }
    for (final count in counts) {
      expect(count, closeTo(10000, 400));
    }
  });

  test('shuffles without losing or repeating anything', () {
    final random = SeededRandom(7);
    for (var i = 0; i < 200; i++) {
      expect(random.shuffled([1, 2, 3, 4, 5])..sort(), [1, 2, 3, 4, 5]);
    }
  });
}
