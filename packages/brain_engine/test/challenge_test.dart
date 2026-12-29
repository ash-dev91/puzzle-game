import 'dart:math';

import 'package:brain_engine/brain_engine.dart';
import 'package:test/test.dart';

const _letters = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

Map<Area, int> _scores(List<int> scores) =>
    Map.fromIterables(Area.values, scores);

String _bare(ChallengeCode code) => '$code'.replaceAll('-', '');

void main() {
  final example = ChallengeCode(
    seed: TestSeed.day(Day(2027, 1, 5)),
    scores: _scores([92, 78, 64, 71]),
  );

  test('a code comes back with the same questions and scores', () {
    final random = Random(1);
    for (var i = 0; i < 20000; i++) {
      final code = ChallengeCode(
        seed: random.nextBool()
            ? TestSeed.day(Day(2026, 12, 1) + random.nextInt(20000))
            : TestSeed.random(random.nextInt(TestSeed.numberCount)),
        scores: _scores([for (var j = 0; j < 4; j++) random.nextInt(101)]),
      );
      final read = ChallengeCode.tryParse('$code')!;
      expect(read.seed, code.seed);
      expect('${read.seed}', '${code.seed}');
      expect(TestSeed.parse('${read.seed}'), code.seed);
      expect(read.scores, code.scores);
      expect(read.version, code.seed.rules.version);
      expect(read.isPlayable, isTrue);
    }
  });

  test('reads only days and tests that exist', () {
    for (final good in ['2027-01-05', '2028-02-29', 'challenge-0']) {
      expect('${TestSeed.tryParse(good)}', good);
    }
    for (final bad in [
      '',
      '2027-1-5',
      '2027-02-29',
      '2027-13-01',
      '99999999999-01-01',
      'challenge-',
      'challenge-x',
      'challenge--1',
      'challenge-${TestSeed.numberCount}',
    ]) {
      expect(TestSeed.tryParse(bad), isNull, reason: bad);
    }
  });

  test('a code is short, and stays the same in every version', () {
    expect('$example', hasLength(14));
    expect('$example', matches(RegExp(r'^\w{4}-\w{4}-\w{4}$')));
    expect('$example', '400M-0DS7-827Z');
  });

  test('reads what players really type', () {
    final typed = '$example'.toLowerCase();
    expect(ChallengeCode.tryParse(' $typed\n'), isNotNull);
    expect(
      ChallengeCode.find('I scored 55%. Can you beat me? My code: $typed. Ha!'),
      isNotNull,
    );
    expect(ChallengeCode.find('I scored 55%. Can you beat me?'), isNull);
    expect(ChallengeCode.tryParse(typed.replaceAll('-', ' ')), isNotNull);
    expect(ChallengeCode.tryParse(_bare(example)), isNotNull);
    final misread = typed.replaceAll('0', 'o').replaceAll('1', 'l');
    expect(ChallengeCode.tryParse(misread)!.scores, example.scores);
  });

  test('notices every single wrong letter and every swap of two', () {
    final code = _bare(example);
    for (var i = 0; i < code.length; i++) {
      for (final letter in _letters.split('')) {
        if (letter == code[i]) continue;
        final typed = code.replaceRange(i, i + 1, letter);
        expect(ChallengeCode.tryParse(typed), isNull, reason: typed);
      }
      for (var j = i + 1; j < code.length; j++) {
        if (code[i] == code[j]) continue;
        final typed = code
            .replaceRange(i, i + 1, code[j])
            .replaceRange(j, j + 1, code[i]);
        expect(ChallengeCode.tryParse(typed), isNull, reason: typed);
      }
    }
  });

  test('turns away anything that is not a code', () {
    for (final typed in ['', 'hello', '1234', '$example 1', 'ÄÖÜ!-????-0000']) {
      expect(ChallengeCode.tryParse(typed), isNull, reason: typed);
    }
  });

  test('knows a code from a later version of the rules', () {
    final later = ChallengeCode(
      version: 3,
      seed: example.seed,
      scores: example.scores,
    );
    expect(ChallengeCode.tryParse('$later')!.isPlayable, isFalse);
  });

  test('a challenge has the same questions for both friends', () {
    const seed = TestSeed.random(12345);
    final questions = [
      for (var i = 0; i < DailyTest.length; i++)
        DailyTest.questionFor(seed, i).describe(),
    ];
    final friend = ChallengeCode.tryParse(
      '${ChallengeCode(seed: seed, scores: example.scores)}',
    )!.seed;
    for (var i = 0; i < DailyTest.length; i++) {
      expect(DailyTest.questionFor(friend, i).describe(), questions[i]);
      expect(DailyTest.questionFor(friend, i).step, DailyTest.steps[i % 5]);
    }
  });

  test('the higher overall score wins, and equal rounded scores draw', () {
    final mine = _scores([80, 70, 60, 50]);
    expect(Duel.overall(mine), 65);
    expect(Duel.between(mine, _scores([80, 70, 60, 40])), Duel.won);
    expect(Duel.between(mine, _scores([90, 70, 60, 50])), Duel.lost);
    // 65.25 also shows as 65.
    expect(Duel.between(mine, _scores([81, 70, 60, 50])), Duel.draw);
  });
}
