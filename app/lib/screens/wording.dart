import 'package:brain_engine/brain_engine.dart';

/// The question in words. [answering] is false while shapes flash or birds
/// fly.
String askFor(Question question, {required bool answering}) =>
    switch (question) {
      OrderQuestion(:final lightestFirst) =>
        lightestFirst ? 'Tap from light to heavy' : 'Tap from heavy to light',
      WeighQuestion(:final asked) =>
        'How many squares balance the ${asked.name}?',
      CalculationQuestion() => 'What number is missing?',
      MemoryQuestion(:final backwards) => switch ((answering, backwards)) {
        (false, false) => 'Watch the shapes',
        (false, true) => 'Watch, then repeat backwards',
        (true, false) => 'Tap them in the same order',
        (true, true) => 'Now tap them backwards',
      },
      VisualQuestion() when answering => 'How many ${countedThings(question)}?',
      VisualQuestion(askedAfter: true) => 'Watch everything that flies past',
      VisualQuestion() => 'Count the ${countedThings(question)}',
      _ => throw ArgumentError.value(question, 'question'),
    };

/// What a Visual question counts, for example `blue birds`.
String countedThings(VisualQuestion question) {
  final kinds = [
    for (final kind in question.kinds)
      switch (kind) {
        FlyerKind.bird => 'birds',
        FlyerKind.plane => 'paper planes',
        FlyerKind.balloon => 'balloons',
      },
  ].join(' and ');
  final colour = question.colour;
  return [
    if (colour != null) colour.name,
    kinds,
    if (question.onlyLeft) 'flying left',
  ].join(' ');
}

/// What the player sees after a wrong answer, or when time ran out.
String correction(Question question) => switch (question) {
  OrderQuestion() => 'This is the right order',
  WeighQuestion(:final answer) => 'The ${question.asked.name} weighs $answer',
  CalculationQuestion(:final answer) => 'The answer is $answer',
  MemoryQuestion() => 'This was the order',
  VisualQuestion(:final answer) => 'There were $answer',
  _ => throw ArgumentError.value(question, 'question'),
};

/// The rule of each puzzle in one sentence.
String ruleOf(Area area) => switch (area) {
  Area.logic => 'Use the scales to work out how heavy each shape is.',
  Area.calculation => 'Type the number that makes the sum right.',
  Area.memory => 'Watch the shapes light up, then tap them in order.',
  Area.visual => 'Count what you are asked for as it flies past.',
};
