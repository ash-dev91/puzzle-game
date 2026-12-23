import 'package:brain_engine/brain_engine.dart';

/// Works out both sides of a sum with [value] in the gap, using only the text
/// the player sees. Returns null when a division doesn't come out whole.
bool sumHolds(List<String> tokens, int value) {
  final words = [
    for (final token in tokens)
      if (token == CalculationQuestion.unknown) '$value' else token,
  ];
  final equals = words.indexOf('=');
  final left = _Reader(words.sublist(0, equals)).read();
  final right = _Reader(words.sublist(equals + 1)).read();
  return left != null && left == right;
}

class _Reader {
  new(this._words);

  final List<String> _words;
  int _at = 0;

  String? get _next => _at < _words.length ? _words[_at] : null;

  int? read() {
    var total = _product();
    while (_next == '+' || _next == '−') {
      final sign = _words[_at++];
      final other = _product();
      if (total == null || other == null) return null;
      total = sign == '+' ? total + other : total - other;
    }
    return total;
  }

  int? _product() {
    var total = _atom();
    while (_next == '×' || _next == '÷') {
      final sign = _words[_at++];
      final other = _atom();
      if (total == null || other == null) return null;
      if (sign == '×') {
        total *= other;
      } else {
        if (other == 0 || total % other != 0) return null;
        total ~/= other;
      }
    }
    return total;
  }

  int? _atom() {
    if (_next != '(') return int.parse(_words[_at++]);
    _at++;
    final inside = read();
    _at++;
    return inside;
  }
}

/// Every value the asked shape could have if each weight is 1 to 12, found by
/// trying all weights on the scales the player sees.
Set<int> possibleWeights(WeighQuestion question) {
  final shapes = {
    for (final scales in question.scales) ...[
      ...scales.left.shapes,
      ...scales.right.shapes,
    ],
  }.toList();
  final answers = <int>{};
  void tryFrom(int index, Map<Shape, int> weights) {
    if (index == shapes.length) {
      final balanced = question.scales.every(
        (scales) => scales.left.weight(weights) == scales.right.weight(weights),
      );
      if (balanced) answers.add(weights[question.asked]!);
      return;
    }
    for (var weight = 1; weight <= 12; weight++) {
      weights[shapes[index]] = weight;
      tryFrom(index + 1, weights);
    }
  }

  tryFrom(0, {});
  return answers;
}

/// Every order of the shapes that agrees with all the tilted scales, starting
/// with the heaviest.
List<List<Shape>> possibleOrders(OrderQuestion question) {
  final found = <List<Shape>>[];
  void place(List<Shape> placed, List<Shape> left) {
    if (left.isEmpty) {
      final agrees = question.scales.every((scales) {
        final onLeft = placed.indexOf(scales.left.shapes.single);
        final onRight = placed.indexOf(scales.right.shapes.single);
        return scales.tilt == (onLeft < onRight ? Tilt.left : Tilt.right);
      });
      if (agrees) found.add(placed);
      return;
    }
    for (final shape in left) {
      place([...placed, shape], [...left]..remove(shape));
    }
  }

  place([], question.choices);
  return found;
}
