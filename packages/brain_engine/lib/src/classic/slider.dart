import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/task.dart';
import 'package:brain_engine/src/puzzles/picture.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// Eight tiles and a hole. Slide them until they make a picture.
class SliderTask extends ClassicTask {
  /// Creates a question. [tiles] holds the tile at each place, row by row.
  /// Tile 0 belongs at place 0, and so on, and the last one is the [hole].
  const new({required super.step, required this.scene, required this.tiles});

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final moves = _moves[step - 1];
    while (true) {
      var tiles = solved;
      int? before;
      for (var i = 0; i < moves; i++) {
        final from = tiles.indexOf(hole);
        final next = random.pick([
          for (final place in _nextTo(from))
            if (place != before) place,
        ]);
        tiles = after(tiles, next);
        before = from;
      }
      // Some walks go round in a circle.
      if (solve(tiles).length < moves) continue;
      return SliderTask(
        step: step,
        scene: random.pick(Scene.values),
        tiles: tiles,
      );
    }
  }

  /// The fewest moves that finish the picture.
  static const List<int> _moves = [3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14];

  /// How many tiles are next to each other and above each other.
  static const int side = 3;

  /// The tile that is left out.
  static const int hole = side * side - 1;

  /// The finished picture.
  static const List<int> solved = [0, 1, 2, 3, 4, 5, 6, 7, hole];

  /// What the picture shows.
  final Scene scene;

  /// The tile at each place in the beginning.
  final List<int> tiles;

  /// Whether the tile at [place] can slide: it is in line with the hole.
  static bool canSlide(List<int> tiles, int place) {
    final to = tiles.indexOf(hole);
    return place != to &&
        (place % side == to % side || place ~/ side == to ~/ side);
  }

  /// The tiles after the one at [place] slid towards the hole, together with
  /// those in between.
  static List<int> after(List<int> tiles, int place) {
    assert(canSlide(tiles, place), 'Place $place is not in line with the hole');
    final result = [...tiles];
    var to = tiles.indexOf(hole);
    final way = place ~/ side == to ~/ side ? 1 : side;
    final step = place < to ? -way : way;
    while (to != place) {
      result[to] = result[to + step];
      to += step;
    }
    result[place] = hole;
    return result;
  }

  /// Whether [tiles] make the picture.
  static bool isSolved(List<int> tiles) =>
      [for (final (place, tile) in tiles.indexed) place == tile]
          .every((isRight) => isRight);

  static Iterable<int> _nextTo(int place) => [
    if (place >= side) place - side,
    if (place < side * (side - 1)) place + side,
    if (place % side > 0) place - 1,
    if (place % side < side - 1) place + 1,
  ];

  /// The places to tap that finish the picture in the fewest single moves.
  static List<int> solve(List<int> tiles) {
    for (var most = _apart(tiles); ; most += 2) {
      final taps = <int>[];
      if (_search(tiles, most, taps)) return taps;
    }
  }

  /// Looks for a way that takes at most [left] more moves.
  static bool _search(List<int> tiles, int left, List<int> taps) {
    if (isSolved(tiles)) return true;
    if (_apart(tiles) > left) return false;
    final from = tiles.indexOf(hole);
    for (final place in _nextTo(from)) {
      // The hole never goes straight back.
      if (taps.length > 1 && taps[taps.length - 2] == place) continue;
      taps.add(place);
      if (_search(after(tiles, place), left - 1, taps)) return true;
      taps.removeLast();
    }
    return false;
  }

  /// How far all tiles together are from their places. It never takes fewer
  /// moves than that, and always an even number more.
  static int _apart(List<int> tiles) {
    var sum = 0;
    for (final (place, tile) in tiles.indexed) {
      if (tile == hole) continue;
      sum += (place % side - tile % side).abs();
      sum += (place ~/ side - tile ~/ side).abs();
    }
    return sum;
  }

  @override
  Exercise get exercise => Exercise.slider;

  @override
  String describe() => 'slider|$step|${scene.name}|${tiles.join(' ')}';
}
