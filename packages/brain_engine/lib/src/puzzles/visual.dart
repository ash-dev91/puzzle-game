import 'dart:math';

import 'package:brain_engine/src/puzzles/puzzle.dart';
import 'package:brain_engine/src/puzzles/question.dart';
import 'package:brain_engine/src/seeded_random.dart';
import 'package:meta/meta.dart';

/// The things that cross the sky.
enum FlyerKind {
  /// A bird.
  bird,

  /// A paper plane.
  plane,

  /// A balloon. It has no front, so it is never asked for by direction.
  balloon,
}

/// The colour of a flyer.
enum FlyerColour {
  /// The usual colours of its kind.
  plain,

  /// Blue.
  blue,

  /// Red.
  red,

  /// Green.
  green,
}

/// One thing crossing the sky.
@immutable
class Flyer {
  /// Creates a flyer.
  const new({
    required this.kind,
    required this.colour,
    required this.goesLeft,
    required this.lane,
    required this.startMs,
  });

  /// What it is.
  final FlyerKind kind;

  /// Its colour.
  final FlyerColour colour;

  /// Whether it crosses from right to left.
  final bool goesLeft;

  /// Its lane, counted from the top. Lanes never overlap.
  final int lane;

  /// When it enters the sky.
  final int startMs;

  /// The flyer as text.
  String describe() =>
      '${kind.name}.${colour.name}.${goesLeft ? 'left' : 'right'}'
      '.$lane.$startMs';
}

/// Count what flies past.
class VisualQuestion extends Question {
  /// Creates a question from ready-made parts.
  const new({
    required super.step,
    required this.kinds,
    required this.colour,
    required this.onlyLeft,
    required this.askedAfter,
    required this.crossMs,
    required this.flyers,
  }) : super(limitMs: 6000);

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final rule = _rules[step - 1];
    final cast = _cast(rule, random);
    final flyers = _placeInLanes(cast.flyers, rule, random);
    return VisualQuestion(
      step: step,
      kinds: List.unmodifiable(cast.kinds),
      colour: cast.colour,
      onlyLeft: rule.what == _Count.onlyLeft,
      askedAfter: rule.what == _Count.askedAfter,
      crossMs: rule.crossMs,
      flyers: List.unmodifiable(flyers),
    );
  }

  /// How many lanes the sky has.
  static const int lanes = 7;

  /// All flyers enter the sky within this time.
  static const int launchWindowMs = 3200;

  /// Flyers in one lane start at least this far apart, as a part of the time
  /// they take to cross. A flyer is at most 15% as wide as its path.
  static int gapMs(int crossMs) => crossMs ~/ 5;

  static const List<_VisualRule> _rules = [
    _VisualRule(_Count.oneKind, 3, 4, 1, 4000),
    _VisualRule(_Count.oneKind, 4, 6, 2, 3800),
    _VisualRule(_Count.oneKind, 4, 7, 4, 3600),
    _VisualRule(_Count.oneKind, 5, 8, 5, 3400),
    _VisualRule(_Count.oneColour, 4, 7, 6, 3400),
    _VisualRule(_Count.oneColour, 5, 8, 8, 3200),
    _VisualRule(_Count.oneColour, 5, 9, 9, 3000),
    _VisualRule(_Count.oneColour, 6, 10, 10, 2800),
    _VisualRule(_Count.twoKinds, 6, 10, 8, 3000),
    _VisualRule(_Count.twoKinds, 7, 11, 10, 2800, bothWays: true),
    _VisualRule(_Count.onlyLeft, 5, 9, 12, 2800, bothWays: true),
    _VisualRule(_Count.askedAfter, 2, 6, 0, 3000),
  ];

  /// The kinds to count.
  final List<FlyerKind> kinds;

  /// The colour to count, or null when colour doesn't matter.
  final FlyerColour? colour;

  /// Whether only flyers going left count.
  final bool onlyLeft;

  /// Whether the player learns what to count only after they have gone.
  final bool askedAfter;

  /// How long one flyer takes to cross the sky.
  final int crossMs;

  /// Everything that crosses the sky.
  final List<Flyer> flyers;

  /// Whether [flyer] is one of those asked for.
  bool counts(Flyer flyer) =>
      kinds.contains(flyer.kind) &&
      (colour == null || flyer.colour == colour) &&
      (!onlyLeft || flyer.goesLeft);

  /// How many flyers should be counted.
  int get answer => flyers.where(counts).length;

  @override
  Puzzle get puzzle => Puzzle.sky;

  @override
  int get showMs =>
      crossMs + flyers.fold(0, (last, flyer) => max(last, flyer.startMs));

  @override
  String describe() =>
      'visual|$step|${kinds.map((kind) => kind.name).join('+')}|'
      '${colour?.name ?? 'any'}|${onlyLeft ? 'left' : 'both'}|'
      '${askedAfter ? 'after' : 'before'}|$crossMs|'
      '${flyers.map((flyer) => flyer.describe()).join(' ')}|$answer';

  static ({List<FlyerKind> kinds, FlyerColour? colour, List<_Draft> flyers})
  _cast(_VisualRule rule, SeededRandom random) {
    final shuffled = random.shuffled(FlyerKind.values);
    final wanted = random.between(rule.fewest, rule.most);
    switch (rule.what) {
      case _Count.oneKind:
        final [kind, ...otherKinds] = shuffled;
        final goesLeft = random.coin();
        return (
          kinds: [kind],
          colour: null,
          flyers: [
            for (var i = 0; i < wanted; i++) _Draft(kind, goesLeft: goesLeft),
            for (var i = 0; i < rule.others; i++)
              _Draft(random.pick(otherKinds), goesLeft: goesLeft),
          ],
        );
      case _Count.oneColour:
        final [kind, ...otherKinds] = shuffled;
        final colours = random.shuffled(const [
          FlyerColour.blue,
          FlyerColour.red,
          FlyerColour.green,
        ]);
        final [colour, ...otherColours] = colours;
        final goesLeft = random.coin();
        final sameKind = (rule.others * 2 / 3).ceil();
        return (
          kinds: [kind],
          colour: colour,
          flyers: [
            for (var i = 0; i < wanted; i++)
              _Draft(kind, colour: colour, goesLeft: goesLeft),
            for (var i = 0; i < sameKind; i++)
              _Draft(
                kind,
                colour: random.pick(otherColours),
                goesLeft: goesLeft,
              ),
            for (var i = sameKind; i < rule.others; i++)
              _Draft(
                random.pick(otherKinds),
                colour: random.pick(colours),
                goesLeft: goesLeft,
              ),
          ],
        );
      case _Count.twoKinds:
        final [first, second, other] = shuffled;
        final ofFirst = random.between(2, wanted - 2);
        final oneWay = random.coin();
        bool direction() => rule.bothWays ? random.coin() : oneWay;
        return (
          kinds: [first, second],
          colour: null,
          flyers: [
            for (var i = 0; i < wanted; i++)
              _Draft(i < ofFirst ? first : second, goesLeft: direction()),
            for (var i = 0; i < rule.others; i++)
              _Draft(other, goesLeft: direction()),
          ],
        );
      case _Count.onlyLeft:
        final kind = random.pick(const [FlyerKind.bird, FlyerKind.plane]);
        final otherKinds = [...shuffled]..remove(kind);
        final sameKind = rule.others ~/ 2;
        return (
          kinds: [kind],
          colour: null,
          flyers: [
            for (var i = 0; i < wanted; i++) _Draft(kind, goesLeft: true),
            for (var i = 0; i < sameKind; i++) _Draft(kind, goesLeft: false),
            for (var i = sameKind; i < rule.others; i++)
              _Draft(random.pick(otherKinds), goesLeft: random.coin()),
          ],
        );
      case _Count.askedAfter:
        final goesLeft = random.coin();
        return (
          kinds: [shuffled.first],
          colour: null,
          flyers: [
            for (final (i, kind) in shuffled.indexed)
              for (
                var n = i == 0
                    ? wanted
                    : random.between(rule.fewest, rule.most);
                n > 0;
                n--
              )
                _Draft(kind, goesLeft: goesLeft),
          ],
        );
    }
  }

  /// Gives every flyer a lane and a start time. A lane has one direction and
  /// one speed, so flyers in it can never catch or cover each other.
  static List<Flyer> _placeInLanes(
    List<_Draft> drafts,
    _VisualRule rule,
    SeededRandom random,
  ) {
    final leftward = drafts.where((draft) => draft.goesLeft).length;
    final leftLanes = switch (leftward) {
      0 => 0,
      _ when leftward == drafts.length => lanes,
      _ => (lanes * leftward / drafts.length).round().clamp(1, lanes - 1),
    };
    final mixedLanes = random.shuffled(List.generate(lanes, (lane) => lane));
    final flyers = <Flyer>[
      ..._fill(
        random.shuffled(drafts.where((draft) => draft.goesLeft)),
        mixedLanes.sublist(0, leftLanes),
        rule,
        random,
      ),
      ..._fill(
        random.shuffled(drafts.where((draft) => !draft.goesLeft)),
        mixedLanes.sublist(leftLanes),
        rule,
        random,
      ),
    ];
    return flyers..sort((a, b) {
      final byTime = a.startMs.compareTo(b.startMs);
      return byTime != 0 ? byTime : a.lane.compareTo(b.lane);
    });
  }

  static Iterable<Flyer> _fill(
    List<_Draft> drafts,
    List<int> openLanes,
    _VisualRule rule,
    SeededRandom random,
  ) sync* {
    final gap = gapMs(rule.crossMs);
    for (final (i, lane) in openLanes.indexed) {
      final inLane = [
        for (var d = i; d < drafts.length; d += openLanes.length) drafts[d],
      ];
      if (inLane.isEmpty) continue;
      final slack = launchWindowMs - gap * (inLane.length - 1);
      final starts = [for (final _ in inLane) random.between(0, slack)]..sort();
      for (final (n, draft) in inLane.indexed) {
        yield Flyer(
          kind: draft.kind,
          colour: draft.colour,
          goesLeft: draft.goesLeft,
          lane: lane,
          startMs: starts[n] + gap * n,
        );
      }
    }
  }
}

enum _Count { oneKind, oneColour, twoKinds, onlyLeft, askedAfter }

class _VisualRule {
  const new(
    this.what,
    this.fewest,
    this.most,
    this.others,
    this.crossMs, {
    this.bothWays = false,
  });

  final _Count what;
  final int fewest;
  final int most;
  final int others;
  final int crossMs;
  final bool bothWays;
}

class _Draft {
  const new(
    this.kind, {
    required this.goesLeft,
    this.colour = FlyerColour.plain,
  });

  final FlyerKind kind;
  final FlyerColour colour;
  final bool goesLeft;
}
