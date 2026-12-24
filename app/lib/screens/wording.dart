import 'package:brain_crown/drawing/spotlight_view.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_engine/brain_engine.dart';

/// The question in words. [answering] is false while shapes flash or birds
/// fly.
String askFor(
  Question question, {
  required bool answering,
}) => switch (question) {
  OrderQuestion(:final lightestFirst) =>
    lightestFirst ? 'Tap from light to heavy' : 'Tap from heavy to light',
  WeighQuestion(:final asked) => 'How many squares balance the ${asked.name}?',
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
  PictureQuestion(neighboursOnly: true) => 'Swap neighbours to fix the picture',
  PictureQuestion() => 'Swap pieces to fix the picture',
  PathQuestion(:final target) => 'Find a path that adds up to $target',
  NumberQuestion(:final backwards) => switch ((answering, backwards)) {
    (false, false) => 'Remember this number',
    (false, true) => 'Remember it, then type it backwards',
    (true, false) => 'Type the number',
    (true, true) => 'Now type it backwards',
  },
  SpotlightQuestion() => 'What is hiding in the dark?',
  FloodQuestion() => 'Fill the board with one colour',
  CandyQuestion() => 'Sort the candies by colour',
  UntangleQuestion() => 'Drag stars to untangle the lines',
  LampsQuestion() => 'Turn pieces to light every lamp',
  _ => throw ArgumentError.value(question, 'question'),
};

/// Puts the [name] of the player into [words], such as `Well done, Ada!`.
String calling(String? name, String words) {
  if (name == null) return words;
  // Names in other scripts must not move the marks around them.
  final apart = '\u2068$name\u2069';
  final mark = RegExp(r'[!?.]$').stringMatch(words) ?? '';
  return '${words.substring(0, words.length - mark.length)}, $apart$mark';
}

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
/// [pathTotal] is what a wrong path adds up to.
String correction(Question question, {int? pathTotal}) => switch (question) {
  OrderQuestion() => 'This is the right order',
  WeighQuestion(:final answer) => 'The ${question.asked.name} weighs $answer',
  CalculationQuestion(:final answer) => 'The answer is $answer',
  MemoryQuestion() => 'This was the order',
  VisualQuestion(:final answer) => 'There were $answer',
  PictureQuestion() => 'This is the picture',
  PathQuestion(:final target) when pathTotal != null =>
    'Yours made $pathTotal, this makes $target',
  PathQuestion(:final target) => 'This path adds up to $target',
  NumberQuestion(backwards: true) => 'This was it, backwards',
  NumberQuestion() => 'This was the number',
  SpotlightQuestion(:final object) =>
    'It was the ${object.title.toLowerCase()}',
  FloodQuestion(:final answer) => 'It takes ${answer.length} moves',
  CandyQuestion() => 'This is how they belong',
  UntangleQuestion() => 'Like this, no lines cross',
  LampsQuestion() => 'This lights every lamp',
  _ => throw ArgumentError.value(question, 'question'),
};

/// The rule of each puzzle in one sentence.
String ruleOf(Puzzle puzzle) => switch (puzzle) {
  Puzzle.scales => 'Use the scales to work out how heavy each shape is.',
  Puzzle.picture => 'Swap pieces until the picture is whole again.',
  Puzzle.missing => 'Type the number that makes the sum right.',
  Puzzle.path =>
    'Go from corner to corner, so that the numbers add up to the target.',
  Puzzle.shapes => 'Watch the shapes light up, then tap them in order.',
  Puzzle.number => 'Read the number, then type it from memory.',
  Puzzle.sky => 'Count what you are asked for as it flies past.',
  Puzzle.spotlight => 'Name what is hiding while a small light moves over it.',
  Puzzle.flood =>
    'Pick colours to grow the patch in the corner until it fills the board.',
  Puzzle.candy =>
    'Move the top candies onto the same colour, or into an empty jar.',
  Puzzle.untangle => 'Drag the stars until none of their lines cross.',
  Puzzle.lamps => 'Tap a piece to turn it. Join every lamp to the battery.',
};

extension PuzzleName on Puzzle {
  String get title => switch (this) {
    Puzzle.scales => 'Balance the scales',
    Puzzle.picture => 'Scrambled picture',
    Puzzle.missing => 'Missing number',
    Puzzle.path => 'Number path',
    Puzzle.shapes => 'Repeat the shapes',
    Puzzle.number => 'Phone number',
    Puzzle.sky => 'Count what flies past',
    Puzzle.spotlight => 'Spotlight',
    Puzzle.flood => 'Colour flood',
    Puzzle.candy => 'Candy jars',
    Puzzle.untangle => 'Untangle the stars',
    Puzzle.lamps => 'Light the lamps',
  };
}

/// Where a puzzle is practised.
String practiceRoute(Puzzle puzzle) =>
    '/practise/${puzzle.area.key}/practice/${puzzle.key}';

/// The best points in a puzzle, and the medal they win.
String bestPractice(double? points) => switch (points) {
  null => 'Not practised yet',
  final points => [
    'Best ${points.floor()} points',
    ?Medal.of(points)?.name,
  ].join(', '),
};

/// What a trial takes, such as `5 questions at step 6, 4 must be right`.
String trialRule(Trial trial) =>
    '${Trial.length} questions at step ${trial.step}, '
    '${Trial.rightNeeded} must be right';

/// What an area still needs before its next trial opens.
String trialHint(AreaProgress own) {
  final trial = Trial.from(own.level);
  if (trial == null) return 'You hold the highest level here.';
  final name = 'The ${trial.target.title} trial';
  final isFull = own.growth >= own.level.ceiling;
  final hasStep = own.highestStep >= trial.stepNeeded;
  final growth = '${own.level.ceiling.round()}% lit';
  final step = 'reach step ${trial.stepNeeded}';
  return switch ((isFull, hasStep)) {
    (true, true) => '$name opens again after one more practice or daily test.',
    (true, false) => '$name opens when you $step in practice.',
    (false, true) => '$name opens at $growth.',
    (false, false) => '$name opens at $growth, once you $step.',
  };
}

extension BadgeInWords on Badge {
  String get title => switch (this) {
    Badge.firstLight => 'First light',
    Badge.fullWeek => 'Full week',
    Badge.fullMonth => 'Full month',
    Badge.quickThinker => 'Quick thinker',
    Badge.allRounder => 'All-rounder',
    Badge.comeback => 'Comeback',
    Badge.fourCrowns => 'Four crowns',
    Badge.fullColour => 'Full colour',
  };

  String get howToWin => switch (this) {
    Badge.firstLight => 'Finish your first daily test',
    Badge.fullWeek => 'Reach a 7-day streak',
    Badge.fullMonth => 'Reach a 30-day streak',
    Badge.quickThinker =>
      'Give ${Badge.quickAnswersNeeded} right answers in a row with the full '
          'speed bonus',
    Badge.allRounder =>
      'Score 60% or more in all four areas, within 5 points of each other',
    Badge.comeback => 'Beat yesterday’s weakest area by 20 points',
    Badge.fourCrowns => 'Win the crown at least once in every area',
    Badge.fullColour => 'Fill the whole brain to 100%',
  };
}
