import 'dart:convert';

const int _mask32 = 0xFFFFFFFF;
const int _two32 = 0x100000000;

/// Low 32 bits of `a * b`, safe on every Dart platform.
int _multiply32(int a, int b) {
  final high = ((a >>> 16) * b) & 0xFFFF;
  final low = (a & 0xFFFF) * b;
  return (high * 0x10000 + low) & _mask32;
}

/// The FNV-1a hash of [text] as an unsigned 32-bit number.
int fnv1a32(String text) {
  var hash = 0x811C9DC5;
  for (final byte in utf8.encode(text)) {
    hash = _multiply32(hash ^ byte, 0x01000193);
  }
  return hash;
}

/// A mulberry32 random number generator.
///
/// The game has its own generator so that a Flutter or Dart update can never
/// change the questions of a given day.
class SeededRandom {
  /// Starts from a 32-bit [seed].
  new(int seed) : _state = seed & _mask32;

  /// Starts from the hash of a question [key].
  factory fromKey(String key) => SeededRandom(fnv1a32(key));

  int _state;

  /// The next raw output, from 0 to 2^32 - 1.
  int nextUint32() {
    _state = (_state + 0x6D2B79F5) & _mask32;
    var t = _state;
    t = _multiply32(t ^ (t >>> 15), t | 1);
    t ^= (t + _multiply32(t ^ (t >>> 7), t | 61)) & _mask32;
    return (t ^ (t >>> 14)) & _mask32;
  }

  /// A whole number from [min] to [max], both included.
  int between(int min, int max) {
    assert(min <= max, 'between($min, $max) has no values');
    return min + nextUint32() * (max - min + 1) ~/ _two32;
  }

  /// True or false with equal chance.
  bool coin() => between(0, 1) == 1;

  /// One item of [items].
  T pick<T>(List<T> items) => items[between(0, items.length - 1)];

  /// A new list with the same [items] in random order.
  List<T> shuffled<T>(Iterable<T> items) {
    final result = [...items];
    for (var i = result.length - 1; i > 0; i--) {
      final j = between(0, i);
      final held = result[i];
      result[i] = result[j];
      result[j] = held;
    }
    return result;
  }
}
