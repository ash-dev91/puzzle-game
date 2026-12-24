import 'package:brain_engine/src/puzzles/puzzle.dart';
import 'package:brain_engine/src/puzzles/question.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// Things that look a little like each other.
enum ObjectGroup {
  /// Things with wheels or tracks.
  vehicles,

  /// Things outdoors.
  nature,

  /// Things at home.
  home,

  /// Things to work with.
  tools,

  /// Things to eat and drink.
  food,

  /// Things for sound and travel.
  leisure,
}

/// The things that hide in the dark.
enum HiddenObject {
  /// A car.
  car(ObjectGroup.vehicles),

  /// A bus.
  bus(ObjectGroup.vehicles),

  /// A truck.
  truck(ObjectGroup.vehicles),

  /// A train.
  train(ObjectGroup.vehicles),

  /// A motorbike.
  motorbike(ObjectGroup.vehicles),

  /// A tractor.
  tractor(ObjectGroup.vehicles),

  /// A flower.
  flower(ObjectGroup.nature),

  /// A tree.
  tree(ObjectGroup.nature),

  /// A leaf.
  leaf(ObjectGroup.nature),

  /// A cloud.
  cloud(ObjectGroup.nature),

  /// The sun.
  sun(ObjectGroup.nature),

  /// A paw print.
  paw(ObjectGroup.nature),

  /// A chair.
  chair(ObjectGroup.home),

  /// A sofa.
  sofa(ObjectGroup.home),

  /// A bed.
  bed(ObjectGroup.home),

  /// A cup.
  cup(ObjectGroup.home),

  /// A house.
  house(ObjectGroup.home),

  /// A light bulb.
  bulb(ObjectGroup.home),

  /// A key.
  key(ObjectGroup.tools),

  /// A hammer.
  hammer(ObjectGroup.tools),

  /// A spanner.
  spanner(ObjectGroup.tools),

  /// A brush.
  brush(ObjectGroup.tools),

  /// A pencil.
  pencil(ObjectGroup.tools),

  /// Scissors.
  scissors(ObjectGroup.tools),

  /// A cake.
  cake(ObjectGroup.food),

  /// An ice cream.
  iceCream(ObjectGroup.food),

  /// A pizza slice.
  pizza(ObjectGroup.food),

  /// A burger.
  burger(ObjectGroup.food),

  /// An egg.
  egg(ObjectGroup.food),

  /// A wine glass.
  glass(ObjectGroup.food),

  /// A plane.
  plane(ObjectGroup.leisure),

  /// A rocket.
  rocket(ObjectGroup.leisure),

  /// An umbrella.
  umbrella(ObjectGroup.leisure),

  /// An anchor.
  anchor(ObjectGroup.leisure),

  /// Headphones.
  headphones(ObjectGroup.leisure),

  /// A bell.
  bell(ObjectGroup.leisure);

  new(this.group);

  /// What it looks a little like.
  final ObjectGroup group;
}

/// Name a hidden object while a small light moves over it.
///
/// Places are in percent of a square board. The object fills the middle, from
/// 15 to 85.
class SpotlightQuestion extends Question {
  /// Creates a question.
  const new({
    required super.step,
    required super.limitMs,
    required this.object,
    required this.options,
    required this.turn,
    required this.radius,
    required this.stops,
    required this.paceMs,
  });

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final rule = _rules[step - 1];
    final object = random.pick(HiddenObject.values);
    final alike = [
      for (final other in HiddenObject.values)
        if (other != object && other.group == object.group) other,
    ];
    final different = random.shuffled([
      for (final other in HiddenObject.values)
        if (other.group != object.group) other,
    ]);
    final others = [if (rule.alike) ...alike, ...different];
    return SpotlightQuestion(
      step: step,
      limitMs: rule.seconds * 1000,
      object: object,
      options: List.unmodifiable(
        random.shuffled([object, ...others.take(optionCount - 1)]),
      ),
      turn: rule.turned ? random.between(20, 60) * (random.coin() ? 1 : -1) : 0,
      radius: rule.radius,
      stops: List.unmodifiable([
        for (final (x, y) in random.shuffled(_stops))
          (
            x + random.between(-_stray, _stray),
            y + random.between(-_stray, _stray),
          ),
      ]),
      paceMs: rule.paceMs,
    );
  }

  /// The light visits every part of the object once in each round.
  static const List<(int, int)> _stops = [
    (27, 27), (50, 27), (73, 27), //
    (27, 50), (50, 50), (73, 50),
    (27, 73), (50, 73), (73, 73),
  ];

  /// How far the light may miss a stop.
  static const _stray = 6;

  /// How many names there are to choose from. With fewer, guessing would pay
  /// more here than in the other areas.
  static const int optionCount = 9;

  static const List<_SpotlightRule> _rules = [
    _SpotlightRule(24, 800, 12),
    _SpotlightRule(22, 760, 12),
    _SpotlightRule(20, 720, 12),
    _SpotlightRule(19, 700, 12, alike: true),
    _SpotlightRule(17, 660, 13, alike: true),
    _SpotlightRule(16, 640, 13, alike: true),
    _SpotlightRule(15, 620, 14, alike: true, turned: true),
    _SpotlightRule(14, 600, 14, alike: true, turned: true),
    _SpotlightRule(13, 560, 15, alike: true, turned: true),
    _SpotlightRule(12, 520, 15, alike: true, turned: true),
    _SpotlightRule(11, 480, 16, alike: true, turned: true),
    _SpotlightRule(10, 440, 16, alike: true, turned: true),
  ];

  /// What hides in the dark.
  final HiddenObject object;

  /// The names to choose from.
  final List<HiddenObject> options;

  /// How far the object is turned clockwise, in degrees.
  final int turn;

  /// The size of the light.
  final int radius;

  /// Where the light goes, again and again.
  final List<(int, int)> stops;

  /// How long the light takes from one stop to the next.
  final int paceMs;

  @override
  Puzzle get puzzle => Puzzle.spotlight;

  @override
  HiddenObject get subject => object;

  /// The middle of the light at [elapsedMs]. It moves in smooth curves through
  /// the [stops].
  (double, double) lightAt(int elapsedMs) {
    final way = elapsedMs / paceMs;
    final leg = way.floor();
    final t = way - leg;
    double curve(int Function((int, int)) read) {
      double at(int i) => read(stops[(leg + i) % stops.length]).toDouble();
      final (a, b, c, d) = (at(-1), at(0), at(1), at(2));
      // A Catmull-Rom spline.
      return b +
          t / 2 * (c - a + t * (2 * a - 5 * b + 4 * c - d)) +
          t * t * t / 2 * (3 * (b - c) + d - a);
    }

    return (curve((stop) => stop.$1), curve((stop) => stop.$2));
  }

  @override
  String describe() =>
      'spotlight|$step|${object.name}|'
      '${options.map((one) => one.name).join(' ')}|$turn°|$radius|'
      '${stops.map((stop) => '${stop.$1},${stop.$2}').join(' ')}|$paceMs';
}

class _SpotlightRule {
  const new(
    this.radius,
    this.paceMs,
    this.seconds, {
    this.alike = false,
    this.turned = false,
  });

  final int radius;
  final int paceMs;
  final int seconds;

  /// Whether everything that looks like the object is among the options.
  final bool alike;
  final bool turned;
}
