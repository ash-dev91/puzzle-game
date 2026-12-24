import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_engine/brain_engine.dart';

/// What each exercise is called and what it asks for.
extension ExerciseWords on Exercise {
  String get title => switch (this) {
    Exercise.balls => say('Highest ball', 'الكرة الأعلى'),
    Exercise.stars => say('Star count', 'عدّ النجوم'),
    Exercise.leaves => say('Falling leaves', 'الأوراق المتساقطة'),
    Exercise.spot => say('Spotlight', 'بقعة الضوء'),
    Exercise.windows => say('Lit windows', 'النوافذ المضاءة'),
    Exercise.shapes => say('Shape order', 'ترتيب الأشكال'),
    Exercise.phone => say('Phone number', 'رقم الهاتف'),
    Exercise.boxes => say('Box stack', 'كومة الصناديق'),
    Exercise.sums => say('Quick sums', 'حساب سريع'),
    Exercise.clocks => say('Clock gap', 'فرق الساعات'),
    Exercise.aliens => say('Alien landing', 'هبوط الفضائيين'),
    Exercise.train => say('Running total', 'المجموع المتحرك'),
    Exercise.web => say('Spider web', 'شبكة العنكبوت'),
    Exercise.slider => say('Picture slider', 'الصورة المنزلقة'),
    Exercise.weights => say('Balance the scales', 'وازن الميزان'),
    Exercise.odd => say('Odd one out', 'الشكل المختلف'),
  };

  /// When an exercise that is still locked can be played.
  String get opening =>
      say('Opens at brain rating $opensAt', 'يُفتح عند تقييم عقل $opensAt');

  /// The level at which it is played next, with the best points there.
  String standingIn(ClassicProgress classic) {
    final level = classic.levelOf(this);
    final best = classic.bestOf(this, level);
    return best == 0
        ? level.title
        : say('${level.title}, best $best', '${level.title}، الأفضل $best');
  }

  /// The rule in a sentence or two.
  String ruleAt(Level level) => switch (this) {
    Exercise.balls => say(
      'Five balls bounce. Tap the one that goes highest.',
      'خمس كرات تقفز. اضغط على التي ترتفع أعلى من غيرها.',
    ),
    Exercise.stars when level == Level.genius => say(
      'Stars light up for a moment. Tap how many there were. '
          'Planets don’t count.',
      'تضيء النجوم للحظة. اضغط على عددها. الكواكب لا تُحسب.',
    ),
    Exercise.stars => say(
      'Stars light up for a moment. Tap how many there were.',
      'تضيء النجوم للحظة. اضغط على عددها.',
    ),
    Exercise.leaves => say(
      'Leaves of different kinds fall. Tap the kind that fell most.',
      'تتساقط أوراق من أنواع مختلفة. اضغط على النوع الأكثر سقوطًا.',
    ),
    Exercise.spot => say(
      'A small light moves over a dark picture. Tap what is in it.',
      'يتحرك ضوء صغير فوق صورة مظلمة. اضغط على ما فيها.',
    ),
    Exercise.windows => say(
      'Windows light up and go dark. Tap the ones that were lit.',
      'تضيء نوافذ ثم تنطفئ. اضغط على التي كانت مضاءة.',
    ),
    Exercise.shapes => say(
      'Cards turn over one by one. Tap their shapes in the same order.',
      'تنقلب البطاقات واحدة تلو الأخرى. اضغط على أشكالها بالترتيب نفسه.',
    ),
    Exercise.phone => say(
      'A number shows while the phone rings. Type it once the screen is dark.',
      'يظهر رقم بينما يرن الهاتف. اكتبه عندما تُظلم الشاشة.',
    ),
    Exercise.boxes => say(
      'A stack of boxes falls down. Build it again, from the bottom up and '
          'from left to right.',
      'تنهار كومة من الصناديق. ابنها من جديد، من الأسفل إلى الأعلى '
          'ومن اليسار إلى اليمين.',
    ),
    Exercise.sums => say(
      'Type the answer to each sum. It counts as soon as it is typed.',
      'اكتب ناتج كل عملية. تُحسب الإجابة فور كتابتها.',
    ),
    Exercise.clocks => say(
      'Two clocks show two times. Type how many minutes are between them. '
          'It counts as soon as it is typed.',
      'ساعتان تعرضان وقتين. اكتب عدد الدقائق بينهما. '
          'تُحسب الإجابة فور كتابتها.',
    ),
    Exercise.aliens => say(
      'Aliens bring numbers down. Tap the one with the answer before it lands.',
      'يهبط الفضائيون ومعهم أعداد. اضغط على صاحب الإجابة قبل أن يهبط.',
    ),
    Exercise.train when level == Level.junior => say(
      'Add up the numbers that pass. Type the total.',
      'اجمع الأعداد التي تمر. اكتب المجموع.',
    ),
    Exercise.train => say(
      'Add up the numbers that pass, and take away those with a minus. '
          'Type the total.',
      'اجمع الأعداد التي تمر، واطرح ما يحمل إشارة ناقص. اكتب المجموع.',
    ),
    Exercise.web => say(
      'The spider climbs down and crosses every side thread it meets. '
          'Tap where it comes out.',
      'ينزل العنكبوت ويعبر كل خيط جانبي يصادفه. اضغط على مكان خروجه.',
    ),
    Exercise.slider => say(
      'Slide the tiles until the picture is whole.',
      'حرّك القطع حتى تكتمل الصورة.',
    ),
    Exercise.weights => say(
      'The scales are level. Tap how many squares the shape below them '
          'weighs.',
      'الميزان متوازن. اضغط على عدد المربعات التي يزنها الشكل الذي تحته.',
    ),
    Exercise.odd => switch (level) {
      Level.junior => say(
        'Four pictures have the same shape or the same colour. '
            'Tap the one that is different.',
        'أربع صور لها الشكل نفسه أو اللون نفسه. اضغط على المختلفة.',
      ),
      Level.master => say(
        'Four pictures are the same, only turned. '
            'Tap the one that is a mirror picture.',
        'أربع صور متطابقة لكنها مدارة. اضغط على الصورة المعكوسة.',
      ),
      Level.genius => say(
        'Four pictures follow a rule about two things at once. '
            'Tap the one that breaks it.',
        'أربع صور تتبع قاعدة تجمع بين أمرين. اضغط على التي تخالفها.',
      ),
    },
  };

  /// The short request during a round. [answering] is false while there is
  /// something to remember.
  String ask({required bool answering}) => switch (this) {
    Exercise.balls => say('Which ball goes highest?', 'أي كرة ترتفع أعلى؟'),
    Exercise.stars when answering => say(
      'How many stars were there?',
      'كم نجمة ظهرت؟',
    ),
    Exercise.stars => say('Count the stars', 'عُدّ النجوم'),
    Exercise.leaves when answering => say(
      'Which kind fell most?',
      'أي نوع سقط أكثر؟',
    ),
    Exercise.leaves => say('Which kind falls most?', 'أي نوع يسقط أكثر؟'),
    Exercise.spot => say('What is in the dark?', 'ما الذي في الظلام؟'),
    Exercise.windows when answering => say(
      'Tap the windows that were lit',
      'اضغط على النوافذ التي كانت مضاءة',
    ),
    Exercise.windows => say(
      'Remember the lit windows',
      'تذكّر النوافذ المضاءة',
    ),
    Exercise.shapes when answering => say(
      'Tap them in the same order',
      'اضغط عليها بالترتيب نفسه',
    ),
    Exercise.shapes => say('Remember the order', 'تذكّر الترتيب'),
    Exercise.phone when answering => say('Type the number', 'اكتب الرقم'),
    Exercise.phone => say('Remember the number', 'تذكّر الرقم'),
    Exercise.boxes when answering => say(
      'Build it again, from the bottom up',
      'ابنها من جديد، من الأسفل إلى الأعلى',
    ),
    Exercise.boxes => say('Remember the stack', 'تذكّر الكومة'),
    Exercise.sums => say('Type the answer', 'اكتب الإجابة'),
    Exercise.clocks => say(
      'How many minutes from left to right?',
      'كم دقيقة من اليسار إلى اليمين؟',
    ),
    Exercise.aliens => say(
      'Tap the answer before it lands',
      'اضغط على الإجابة قبل أن تهبط',
    ),
    Exercise.train when answering => say('What is the total?', 'ما المجموع؟'),
    Exercise.train => say('Add up the numbers', 'اجمع الأعداد'),
    Exercise.web => say(
      'Where does the spider come out?',
      'من أين يخرج العنكبوت؟',
    ),
    Exercise.slider => say(
      'Slide the tiles into place',
      'حرّك القطع إلى أماكنها',
    ),
    Exercise.weights => say(
      'How many squares does it weigh?',
      'كم مربعًا يزن؟',
    ),
    Exercise.odd => say(
      'Which one doesn’t belong?',
      'أيها لا ينتمي إلى البقية؟',
    ),
  };
}

/// Such as `12 right, 1 wrong`. A picture can only be skipped.
String roundCount(RoundResult round) => switch (round.exercise) {
  Exercise.slider => say(
    '${round.rightCount} solved, ${round.wrongCount} skipped',
    '${round.rightCount} محلولة، ${round.wrongCount} متخطّاة',
  ),
  _ => say(
    '${round.rightCount} right, ${round.wrongCount} wrong',
    '${round.rightCount} صحيحة، ${round.wrongCount} خاطئة',
  ),
};

/// 1234 as `1,234`.
String withComma(int number) => number < 1000
    ? '$number'
    : '${number ~/ 1000},${'${number % 1000}'.padLeft(3, '0')}';
