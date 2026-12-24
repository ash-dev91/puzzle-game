import 'package:brain_crown/theme.dart';
import 'package:brain_engine/brain_engine.dart';

/// What each exercise is called and what it asks for.
extension ExerciseWords on Exercise {
  String get title => switch (this) {
    Exercise.balls => 'Highest ball',
    Exercise.stars => 'Star count',
    Exercise.leaves => 'Falling leaves',
    Exercise.spot => 'Spotlight',
    Exercise.windows => 'Lit windows',
    Exercise.shapes => 'Shape order',
    Exercise.phone => 'Phone number',
    Exercise.boxes => 'Box stack',
    Exercise.sums => 'Quick sums',
    Exercise.clocks => 'Clock gap',
    Exercise.aliens => 'Alien landing',
    Exercise.train => 'Running total',
    Exercise.web => 'Spider web',
    Exercise.slider => 'Picture slider',
    Exercise.weights => 'Balance the scales',
    Exercise.odd => 'Odd one out',
  };

  /// When an exercise that is still locked can be played.
  String get opening => 'Opens at brain rating $opensAt';

  /// The level at which it is played next, with the best points there.
  String standingIn(ClassicProgress classic) {
    final level = classic.levelOf(this);
    final best = classic.bestOf(this, level);
    return best == 0 ? level.title : '${level.title}, best $best';
  }

  /// The rule in a sentence or two.
  String ruleAt(Level level) => switch (this) {
    Exercise.balls => 'Five balls bounce. Tap the one that goes highest.',
    Exercise.stars when level == Level.genius =>
      'Stars light up for a moment. Tap how many there were. '
          'Planets don’t count.',
    Exercise.stars => 'Stars light up for a moment. Tap how many there were.',
    Exercise.leaves =>
      'Leaves of different kinds fall. Tap the kind that fell most.',
    Exercise.spot =>
      'A small light moves over a dark picture. Tap what is in it.',
    Exercise.windows =>
      'Windows light up and go dark. Tap the ones that were lit.',
    Exercise.shapes =>
      'Cards turn over one by one. Tap their shapes in the same order.',
    Exercise.phone =>
      'A number shows while the phone rings. Type it once the screen is dark.',
    Exercise.boxes =>
      'A stack of boxes falls down. Build it again, from the bottom up and '
          'from left to right.',
    Exercise.sums =>
      'Type the answer to each sum. It counts as soon as it is typed.',
    Exercise.clocks =>
      'Two clocks show two times. Type how many minutes are between them. '
          'It counts as soon as it is typed.',
    Exercise.aliens =>
      'Aliens bring numbers down. Tap the one with the answer before it lands.',
    Exercise.train when level == Level.junior =>
      'Add up the numbers that pass. Type the total.',
    Exercise.train =>
      'Add up the numbers that pass, and take away those with a minus. '
          'Type the total.',
    Exercise.web =>
      'The spider climbs down and crosses every side thread it meets. '
          'Tap where it comes out.',
    Exercise.slider => 'Slide the tiles until the picture is whole.',
    Exercise.weights =>
      'The scales are level. Tap how many squares the shape below them '
          'weighs.',
    Exercise.odd => switch (level) {
      Level.junior =>
        'Four pictures have the same shape or the same colour. '
            'Tap the one that is different.',
      Level.master =>
        'Four pictures are the same, only turned. '
            'Tap the one that is a mirror picture.',
      Level.genius =>
        'Four pictures follow a rule about two things at once. '
            'Tap the one that breaks it.',
    },
  };

  /// The short request during a round. [answering] is false while there is
  /// something to remember.
  String ask({required bool answering}) => switch (this) {
    Exercise.balls => 'Which ball goes highest?',
    Exercise.stars when answering => 'How many stars were there?',
    Exercise.stars => 'Count the stars',
    Exercise.leaves when answering => 'Which kind fell most?',
    Exercise.leaves => 'Which kind falls most?',
    Exercise.spot => 'What is in the dark?',
    Exercise.windows when answering => 'Tap the windows that were lit',
    Exercise.windows => 'Remember the lit windows',
    Exercise.shapes when answering => 'Tap them in the same order',
    Exercise.shapes => 'Remember the order',
    Exercise.phone when answering => 'Type the number',
    Exercise.phone => 'Remember the number',
    Exercise.boxes when answering => 'Build it again, from the bottom up',
    Exercise.boxes => 'Remember the stack',
    Exercise.sums => 'Type the answer',
    Exercise.clocks => 'How many minutes from left to right?',
    Exercise.aliens => 'Tap the answer before it lands',
    Exercise.train when answering => 'What is the total?',
    Exercise.train => 'Add up the numbers',
    Exercise.web => 'Where does the spider come out?',
    Exercise.slider => 'Slide the tiles into place',
    Exercise.weights => 'How many squares does it weigh?',
    Exercise.odd => 'Which one doesn’t belong?',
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
