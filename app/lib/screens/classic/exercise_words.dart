import 'package:brain_engine/brain_engine.dart';

/// What each exercise is called and what it asks for.
extension ExerciseWords on Exercise {
  String get title => switch (this) {
    Exercise.balls => 'Highest ball',
    Exercise.stars => 'Star count',
    Exercise.windows => 'Lit windows',
    Exercise.shapes => 'Shape order',
    Exercise.sums => 'Quick sums',
    Exercise.clocks => 'Clock gap',
    Exercise.web => 'Spider web',
    Exercise.slider => 'Picture slider',
  };

  /// The rule in a sentence or two.
  String ruleAt(Level level) => switch (this) {
    Exercise.balls => 'Five balls bounce. Tap the one that goes highest.',
    Exercise.stars when level == Level.genius =>
      'Stars light up for a moment. Tap how many there were. '
          'Planets don’t count.',
    Exercise.stars => 'Stars light up for a moment. Tap how many there were.',
    Exercise.windows =>
      'Windows light up and go dark. Tap the ones that were lit.',
    Exercise.shapes =>
      'Cards turn over one by one. Tap their shapes in the same order.',
    Exercise.sums =>
      'Type the answer to each sum. It counts as soon as it is typed.',
    Exercise.clocks =>
      'Two clocks show two times. Type how many minutes are between them. '
          'It counts as soon as it is typed.',
    Exercise.web =>
      'The spider climbs down and crosses every side thread it meets. '
          'Tap where it comes out.',
    Exercise.slider => 'Slide the tiles until the picture is whole.',
  };

  /// The short request during a round. [answering] is false while there is
  /// something to remember.
  String ask({required bool answering}) => switch (this) {
    Exercise.balls => 'Which ball goes highest?',
    Exercise.stars when answering => 'How many stars were there?',
    Exercise.stars => 'Count the stars',
    Exercise.windows when answering => 'Tap the windows that were lit',
    Exercise.windows => 'Remember the lit windows',
    Exercise.shapes when answering => 'Tap them in the same order',
    Exercise.shapes => 'Remember the order',
    Exercise.sums => 'Type the answer',
    Exercise.clocks => 'How many minutes from left to right?',
    Exercise.web => 'Where does the spider come out?',
    Exercise.slider => 'Slide the tiles into place',
  };
}

/// Such as `12 right, 1 wrong`. A picture can only be skipped.
String roundCount(RoundResult round) => switch (round.exercise) {
  Exercise.slider => '${round.rightCount} solved, ${round.wrongCount} skipped',
  _ => '${round.rightCount} right, ${round.wrongCount} wrong',
};

/// 1234 as `1,234`.
String withComma(int number) => number < 1000
    ? '$number'
    : '${number ~/ 1000},${'${number % 1000}'.padLeft(3, '0')}';
