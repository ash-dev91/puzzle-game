import 'package:brain_engine/brain_engine.dart';

/// What each exercise is called and what it asks for.
extension ExerciseWords on Exercise {
  String get title => switch (this) {
    Exercise.balls => 'Highest ball',
    Exercise.windows => 'Lit windows',
    Exercise.sums => 'Quick sums',
    Exercise.web => 'Spider web',
  };

  /// The rule in one sentence.
  String get rule => switch (this) {
    Exercise.balls => 'Five balls bounce. Tap the one that goes highest.',
    Exercise.windows =>
      'Windows light up and go dark. Tap the ones that were lit.',
    Exercise.sums => 'Type the answer to each sum.',
    Exercise.web =>
      'The spider climbs down and crosses every side thread it meets. '
          'Tap where it comes out.',
  };

  /// The short request during a round. [answering] is false while there is
  /// something to remember.
  String ask({required bool answering}) => switch (this) {
    Exercise.balls => 'Which ball goes highest?',
    Exercise.windows when answering => 'Tap the windows that were lit',
    Exercise.windows => 'Remember the lit windows',
    Exercise.sums => 'Type the answer',
    Exercise.web => 'Where does the spider come out?',
  };
}

/// Such as `12 right, 1 wrong`.
String roundCount(ClassicRound round) =>
    '${round.rightCount} right, ${round.wrongCount} wrong';

/// 1234 as `1,234`.
String withComma(int number) => number < 1000
    ? '$number'
    : '${number ~/ 1000},${'${number % 1000}'.padLeft(3, '0')}';
