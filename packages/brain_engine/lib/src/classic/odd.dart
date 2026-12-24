import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/task.dart';
import 'package:brain_engine/src/puzzles/tint.dart';
import 'package:brain_engine/src/seeded_random.dart';
import 'package:meta/meta.dart';

/// What the pictures of an odd one out can be.
enum OddForm {
  /// A circle.
  circle,

  /// A triangle.
  triangle(corners: 3),

  /// A square.
  square(corners: 4),

  /// A shape with five corners.
  pentagon(corners: 5),

  /// A shape with six corners.
  hexagon(corners: 6),

  /// A star.
  star,

  /// A heart.
  heart,

  /// A crescent moon.
  moon,

  /// A pole with a flag on one side.
  flag(hasSides: true),

  /// A long bar with a short foot.
  hook(hasSides: true),

  /// Two steps up.
  stairs(hasSides: true),

  /// A boot.
  boot(hasSides: true);

  new({this.corners, this.hasSides = false});

  /// How many corners it has, for the plain shapes with equal corners.
  final int? corners;

  /// Whether it looks different in a mirror, however it is turned.
  final bool hasSides;
}

/// What four of the pictures have in common.
enum OddRule {
  /// The same shape.
  shape,

  /// The same colour.
  colour,

  /// The same picture, which is only turned. The odd one is a mirror picture.
  turned,

  /// Each shape has its own colour.
  pairs,

  /// As many dots as corners.
  dots,

  /// Turned pictures, where one colour is the mirror picture of the other.
  mirrored,
}

/// One picture of an odd one out.
@immutable
class OddPicture {
  /// Creates a picture.
  const new(
    this.form,
    this.tint, {
    this.turn = 0,
    this.isMirrored = false,
    this.dots = 0,
  });

  /// Its shape.
  final OddForm form;

  /// Its colour.
  final Tint tint;

  /// How far it is turned clockwise, in degrees.
  final int turn;

  /// Whether it is a mirror picture.
  final bool isMirrored;

  /// How many dots are on it.
  final int dots;

  @override
  String toString() =>
      '${form.name}/${tint.name}/$turn/${isMirrored ? 'mirror' : 'plain'}/'
      '$dots';
}

/// Four pictures follow a rule, and one does not. Which one?
class OddTask extends ClassicTask {
  /// Creates a question.
  const new({
    required super.step,
    required this.rule,
    required this.pictures,
    required this.answer,
  });

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final rule = switch (step) {
      <= 4 => random.coin() ? OddRule.shape : OddRule.colour,
      <= 8 => OddRule.turned,
      9 => OddRule.pairs,
      10 => OddRule.dots,
      _ => OddRule.mirrored,
    };
    final [odd, ...others] = switch (rule) {
      OddRule.shape => _shape(step, random),
      OddRule.colour => _colour(step, random),
      OddRule.turned => _turned(step, random),
      OddRule.pairs => _pairs(random),
      OddRule.dots => _dots(random),
      OddRule.mirrored => _mirrored(step, random),
    };
    final answer = random.between(0, count - 1);
    return OddTask(
      step: step,
      rule: rule,
      pictures: random.shuffled(others)..insert(answer, odd),
      answer: answer,
    );
  }

  /// How many pictures there are.
  static const int count = 5;

  static const List<OddForm> _plain = [
    OddForm.circle,
    OddForm.triangle,
    OddForm.square,
    OddForm.star,
    OddForm.heart,
    OddForm.moon,
  ];

  /// Colours that everybody can tell apart, also with red and green alike.
  static const List<(Tint, Tint)> _clearPairs = [
    (Tint.blue, Tint.yellow),
    (Tint.blue, Tint.red),
    (Tint.blue, Tint.orange),
    (Tint.purple, Tint.yellow),
    (Tint.purple, Tint.green),
  ];

  static (Tint, Tint) _twoTints(SeededRandom random) {
    final (a, b) = random.pick(_clearPairs);
    return random.coin() ? (a, b) : (b, a);
  }

  /// Something that has nothing to do with the rule, for each of the five
  /// pictures. It is the same for all at first, then different for each, and
  /// then three of one kind and two of another, but never four and one.
  static List<T> _besides<T>(int step, List<T> values, SeededRandom random) {
    final [a, b, ...] = random.shuffled(values);
    return switch (step) {
      1 => List.filled(count, a),
      <= 3 => random.shuffled(values).take(count).toList(),
      _ => random.shuffled([a, a, a, b, b]),
    };
  }

  // Each of these makes the odd picture first, and then the other four.

  static List<OddPicture> _shape(int step, SeededRandom random) {
    final [same, other, ...] = random.shuffled(_plain);
    final tints = _besides(step, Tint.values, random);
    return [
      for (final (place, tint) in tints.indexed)
        OddPicture(place == 0 ? other : same, tint),
    ];
  }

  static List<OddPicture> _colour(int step, SeededRandom random) {
    final (same, other) = _twoTints(random);
    final forms = _besides(step, _plain, random);
    return [
      for (final (place, form) in forms.indexed)
        OddPicture(form, place == 0 ? other : same),
    ];
  }

  /// [count] different turns, all of them a multiple of [unit] degrees apart
  /// from each other as far as there are enough.
  static List<int> _turns(int unit, SeededRandom random) => random
      .shuffled([
        for (var turn = 0; turn < 360; turn += unit) turn,
        // With four quarters one of them comes twice.
        if (360 ~/ unit < count) unit * random.between(0, 360 ~/ unit - 1),
      ])
      .take(count)
      .toList();

  static List<OddPicture> _turned(int step, SeededRandom random) {
    final form = random.pick([
      OddForm.hook,
      OddForm.flag,
      if (step > 5) ...[OddForm.stairs, OddForm.boot],
    ]);
    final turns = _turns(switch (step) {
      <= 6 => 90,
      7 => 45,
      _ => 30,
    }, random);
    final isMirrored = random.coin();
    final tint = random.pick(Tint.values);
    return [
      for (final (place, turn) in turns.indexed)
        OddPicture(
          form,
          tint,
          turn: turn,
          isMirrored: isMirrored != (place == 0),
        ),
    ];
  }

  static List<OddPicture> _pairs(SeededRandom random) {
    final [a, b, ...] = random.shuffled(_plain);
    final (x, y) = _twoTints(random);
    return [
      OddPicture(a, y),
      OddPicture(a, x),
      OddPicture(a, x),
      OddPicture(b, y),
      OddPicture(b, y),
    ];
  }

  static List<OddPicture> _dots(SeededRandom random) {
    const forms = [
      OddForm.triangle,
      OddForm.square,
      OddForm.pentagon,
      OddForm.hexagon,
    ];
    final tints = _besides(4, Tint.values, random);
    final five = random.shuffled([...forms, random.pick(forms)]);
    return [
      for (final (place, form) in five.indexed)
        OddPicture(
          form,
          tints[place],
          dots:
              form.corners! +
              (place > 0
                  ? 0
                  : random.coin()
                  ? 1
                  : -1),
        ),
    ];
  }

  static List<OddPicture> _mirrored(int step, SeededRandom random) {
    final form = random.pick([
      for (final form in OddForm.values)
        if (form.hasSides) form,
    ]);
    final turns = _turns(step == 11 ? 90 : 45, random);
    final (x, y) = _twoTints(random);
    return [
      for (final (place, (tint, isMirrored)) in [
        (x, true),
        (x, false),
        (x, false),
        (y, true),
        (y, true),
      ].indexed)
        OddPicture(form, tint, turn: turns[place], isMirrored: isMirrored),
    ];
  }

  /// What four of the pictures have in common.
  final OddRule rule;

  /// The five pictures.
  final List<OddPicture> pictures;

  /// Which picture is the odd one, counted from 0.
  final int answer;

  @override
  Exercise get exercise => Exercise.odd;

  @override
  String describe() => 'odd|$step|${rule.name}|${pictures.join(' ')}|$answer';
}
