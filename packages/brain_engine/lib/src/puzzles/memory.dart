import 'package:brain_engine/src/puzzles/puzzle.dart';
import 'package:brain_engine/src/puzzles/question.dart';
import 'package:brain_engine/src/puzzles/shape.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// Repeat the shapes in order.
class MemoryQuestion extends Question {
  /// Creates a question that flashes [sequence].
  const new({
    required super.step,
    required super.limitMs,
    required this.sequence,
    required this.backwards,
    required this.flashMs,
  });

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final rule = _rules[step - 1];
    return MemoryQuestion(
      step: step,
      limitMs: 3000 + 1200 * rule.length,
      sequence: List.unmodifiable(
        rule.triple
            ? _sequenceWithTriple(rule.length, random)
            : _sequence(rule.length, random),
      ),
      backwards: rule.backwards,
      flashMs: rule.flashMs,
    );
  }

  /// The pause before the first flash.
  static const int leadInMs = 600;

  /// The dark gap after each flash.
  static const int gapMs = 150;

  static const List<_MemoryRule> _rules = [
    _MemoryRule(3, 700),
    _MemoryRule(4, 700),
    _MemoryRule(4, 600),
    _MemoryRule(5, 600),
    _MemoryRule(5, 500),
    _MemoryRule(6, 500),
    _MemoryRule(7, 420),
    _MemoryRule(7, 420, triple: true),
    _MemoryRule(5, 500, backwards: true),
    _MemoryRule(8, 380),
    _MemoryRule(6, 500, backwards: true),
    _MemoryRule(7, 500, backwards: true),
  ];

  /// The shapes in the order they flash.
  final List<Shape> sequence;

  /// Whether the player repeats them from last to first.
  final bool backwards;

  /// How long each shape stays lit.
  final int flashMs;

  /// The taps that answer the question.
  List<Shape> get answer => backwards ? [...sequence.reversed] : sequence;

  @override
  Puzzle get puzzle => Puzzle.shapes;

  @override
  int get showMs => leadInMs + sequence.length * (flashMs + gapMs);

  /// The position in [sequence] that is lit at [elapsedMs], or null between
  /// flashes.
  int? litAt(int elapsedMs) {
    final time = elapsedMs - leadInMs;
    if (time < 0) return null;
    final index = time ~/ (flashMs + gapMs);
    final lit = time % (flashMs + gapMs) < flashMs;
    return lit && index < sequence.length ? index : null;
  }

  @override
  String describe() =>
      'memory|$step|${sequence.map((shape) => shape.name).join(' ')}|'
      '${backwards ? 'backwards' : 'forwards'}|$flashMs';

  /// No shape twice in a row, and none more than twice in all.
  static List<Shape> _sequence(int length, SeededRandom random) {
    while (true) {
      final result = <Shape>[];
      while (result.length < length) {
        final options = [
          for (final shape in Shape.values)
            if ((result.isEmpty || result.last != shape) &&
                result.where((used) => used == shape).length < 2)
              shape,
        ];
        if (options.isEmpty) break;
        result.add(random.pick(options));
      }
      if (result.length == length) return result;
    }
  }

  /// One shape exactly three times, the others once, never twice in a row.
  static List<Shape> _sequenceWithTriple(int length, SeededRandom random) {
    final shapes = random.shuffled(Shape.values);
    final repeated = shapes.first;
    final pool = [repeated, repeated, ...shapes.take(length - 2)];
    while (true) {
      final result = random.shuffled(pool);
      final touching = [
        for (var i = 1; i < length; i++) result[i] == result[i - 1],
      ].contains(true);
      if (!touching) return result;
    }
  }
}

class _MemoryRule {
  const new(
    this.length,
    this.flashMs, {
    this.backwards = false,
    this.triple = false,
  });

  final int length;
  final int flashMs;
  final bool backwards;
  final bool triple;
}
