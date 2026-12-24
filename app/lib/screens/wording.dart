import 'package:brain_crown/drawing/shapes.dart';
import 'package:brain_crown/drawing/spotlight_view.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_engine/brain_engine.dart';

/// The question in words. [answering] is false while shapes flash or birds
/// fly.
String askFor(
  Question question, {
  required bool answering,
}) => switch (question) {
  OrderQuestion(lightestFirst: true) => say(
    'Tap from light to heavy',
    'اضغط من الأخف إلى الأثقل',
  ),
  OrderQuestion() => say('Tap from heavy to light', 'اضغط من الأثقل إلى الأخف'),
  WeighQuestion(:final asked) => say(
    'How many squares balance the ${asked.name}?',
    'كم مربعًا يوازن ال${asked.title}؟',
  ),
  CalculationQuestion() => say('What number is missing?', 'ما العدد الناقص؟'),
  MemoryQuestion(:final backwards) => switch ((answering, backwards)) {
    (false, false) => say('Watch the shapes', 'راقب الأشكال'),
    (false, true) => say(
      'Watch, then repeat backwards',
      'راقب، ثم كرّر بالعكس',
    ),
    (true, false) => say(
      'Tap them in the same order',
      'اضغط عليها بالترتيب نفسه',
    ),
    (true, true) => say('Now tap them backwards', 'اضغط عليها الآن بالعكس'),
  },
  VisualQuestion() when answering => say(
    'How many ${countedThings(question)}?',
    'كم عدد ${countedThings(question)}؟',
  ),
  VisualQuestion(askedAfter: true) => say(
    'Watch everything that flies past',
    'راقب كل ما يطير أمامك',
  ),
  VisualQuestion() => say(
    'Count the ${countedThings(question)}',
    'عُدّ ${countedThings(question)}',
  ),
  PictureQuestion(neighboursOnly: true) => say(
    'Swap neighbours to fix the picture',
    'بدّل القطع المتجاورة لإصلاح الصورة',
  ),
  PictureQuestion() => say(
    'Swap pieces to fix the picture',
    'بدّل القطع لإصلاح الصورة',
  ),
  PathQuestion(:final target) => say(
    'Find a path that adds up to $target',
    'جد مسارًا مجموعه $target',
  ),
  NumberQuestion(:final backwards) => switch ((answering, backwards)) {
    (false, false) => say('Remember this number', 'تذكّر هذا الرقم'),
    (false, true) => say(
      'Remember it, then type it backwards',
      'تذكّره، ثم اكتبه بالعكس',
    ),
    (true, false) => say('Type the number', 'اكتب الرقم'),
    (true, true) => say('Now type it backwards', 'اكتبه الآن بالعكس'),
  },
  SpotlightQuestion() => say(
    'What is hiding in the dark?',
    'ما الذي يختبئ في الظلام؟',
  ),
  FloodQuestion() => say(
    'Fill the board with one colour',
    'املأ اللوحة بلون واحد',
  ),
  CandyQuestion() => say('Sort the candies by colour', 'رتّب الحلوى حسب اللون'),
  UntangleQuestion() => say(
    'Drag stars to untangle the lines',
    'اسحب النجوم لفك تشابك الخطوط',
  ),
  LampsQuestion() => say(
    'Turn pieces to light every lamp',
    'أدر القطع لتضيء كل المصابيح',
  ),
  _ => throw ArgumentError.value(question, 'question'),
};

/// Puts the [name] of the player into [words], such as `Well done, Ada!`.
/// Arabic calls people with a word of its own.
String calling(String? name, String words) {
  if (name == null) return words;
  // Names in other scripts must not move the marks around them.
  final apart = '\u2068$name\u2069';
  final mark = RegExp(r'[!?؟.]$').stringMatch(words) ?? '';
  final start = words.substring(0, words.length - mark.length);
  return say('$start, $apart$mark', '$start يا $apart$mark');
}

/// What a Visual question counts, for example `blue birds`.
String countedThings(VisualQuestion question) {
  final kinds = [
    for (final kind in question.kinds)
      switch (kind) {
        FlyerKind.bird => say('birds', 'الطيور'),
        FlyerKind.plane => say('paper planes', 'الطائرات الورقية'),
        FlyerKind.balloon => say('balloons', 'البالونات'),
      },
  ].join(say(' and ', ' و'));
  final colour = question.colour;
  // English puts the colour first, and Arabic puts it after the things.
  return switch (spokenLanguage) {
    Language.english => [
      if (colour != null) colour.name,
      kinds,
      if (question.onlyLeft) 'flying left',
    ],
    Language.arabic => [
      kinds,
      if (colour != null)
        switch (colour) {
          FlyerColour.plain => 'العادية',
          FlyerColour.blue => 'الزرقاء',
          FlyerColour.red => 'الحمراء',
          FlyerColour.green => 'الخضراء',
        },
      if (question.onlyLeft) 'المتجهة يسارًا',
    ],
  }.join(' ');
}

/// What the player sees after a wrong answer, or when time ran out.
/// [pathTotal] is what a wrong path adds up to.
String correction(Question question, {int? pathTotal}) => switch (question) {
  OrderQuestion() => say('This is the right order', 'هذا هو الترتيب الصحيح'),
  WeighQuestion(:final answer) => say(
    'The ${question.asked.name} weighs $answer',
    'وزن ال${question.asked.title} $answer',
  ),
  CalculationQuestion(:final answer) => say(
    'The answer is $answer',
    'الإجابة هي $answer',
  ),
  MemoryQuestion() => say('This was the order', 'كان هذا هو الترتيب'),
  VisualQuestion(:final answer) => say(
    'There were $answer',
    'كان العدد $answer',
  ),
  PictureQuestion() => say('This is the picture', 'هذه هي الصورة'),
  PathQuestion(:final target) when pathTotal != null => say(
    'Yours made $pathTotal, this makes $target',
    'مجموع مسارك $pathTotal، وهذا مجموعه $target',
  ),
  PathQuestion(:final target) => say(
    'This path adds up to $target',
    'مجموع هذا المسار $target',
  ),
  NumberQuestion(backwards: true) => say(
    'This was it, backwards',
    'كان هذا هو الرقم بالعكس',
  ),
  NumberQuestion() => say('This was the number', 'كان هذا هو الرقم'),
  SpotlightQuestion(:final object) => say(
    'It was the ${object.title.toLowerCase()}',
    'كان المختبئ: ${object.title}',
  ),
  FloodQuestion(:final answer) => say(
    'It takes ${answer.length} moves',
    'عدد الحركات اللازمة ${answer.length}',
  ),
  CandyQuestion() => say('This is how they belong', 'هكذا يكون ترتيبها'),
  UntangleQuestion() => say(
    'Like this, no lines cross',
    'هكذا لا يتقاطع أي خط',
  ),
  LampsQuestion() => say('This lights every lamp', 'هكذا تضيء كل المصابيح'),
  _ => throw ArgumentError.value(question, 'question'),
};

/// The rule of each puzzle in one sentence.
String ruleOf(Puzzle puzzle) => switch (puzzle) {
  Puzzle.scales => say(
    'Use the scales to work out how heavy each shape is.',
    'استعن بالميزان لتعرف وزن كل شكل.',
  ),
  Puzzle.picture => say(
    'Swap pieces until the picture is whole again.',
    'بدّل القطع حتى تكتمل الصورة من جديد.',
  ),
  Puzzle.missing => say(
    'Type the number that makes the sum right.',
    'اكتب العدد الذي يجعل العملية صحيحة.',
  ),
  Puzzle.path => say(
    'Go from corner to corner, so that the numbers add up to the target.',
    'انتقل من زاوية إلى زاوية، بحيث يساوي مجموع الأعداد الهدف.',
  ),
  Puzzle.shapes => say(
    'Watch the shapes light up, then tap them in order.',
    'راقب الأشكال وهي تضيء، ثم اضغط عليها بالترتيب.',
  ),
  Puzzle.number => say(
    'Read the number, then type it from memory.',
    'اقرأ الرقم، ثم اكتبه من الذاكرة.',
  ),
  Puzzle.sky => say(
    'Count what you are asked for as it flies past.',
    'عُدّ ما يُطلب منك وهو يطير أمامك.',
  ),
  Puzzle.spotlight => say(
    'Name what is hiding while a small light moves over it.',
    'اكتشف ما يختبئ بينما يمر فوقه ضوء صغير.',
  ),
  Puzzle.flood => say(
    'Pick colours to grow the patch in the corner until it fills the board.',
    'اختر الألوان لتكبر البقعة التي في الزاوية حتى تملأ اللوحة.',
  ),
  Puzzle.candy => say(
    'Move the top candies onto the same colour, or into an empty jar.',
    'انقل الحلوى العليا فوق اللون نفسه، أو إلى جرة فارغة.',
  ),
  Puzzle.untangle => say(
    'Drag the stars until none of their lines cross.',
    'اسحب النجوم حتى لا يتقاطع أي من خطوطها.',
  ),
  Puzzle.lamps => say(
    'Tap a piece to turn it. Join every lamp to the battery.',
    'اضغط على قطعة لتديرها. صِل كل مصباح بالبطارية.',
  ),
};

extension PuzzleName on Puzzle {
  String get title => switch (this) {
    Puzzle.scales => say('Balance the scales', 'وازن الميزان'),
    Puzzle.picture => say('Scrambled picture', 'الصورة المبعثرة'),
    Puzzle.missing => say('Missing number', 'العدد الناقص'),
    Puzzle.path => say('Number path', 'مسار الأعداد'),
    Puzzle.shapes => say('Repeat the shapes', 'كرّر الأشكال'),
    Puzzle.number => say('Phone number', 'رقم الهاتف'),
    Puzzle.sky => say('Count what flies past', 'عُدّ ما يطير'),
    Puzzle.spotlight => say('Spotlight', 'بقعة الضوء'),
    Puzzle.flood => say('Colour flood', 'فيضان الألوان'),
    Puzzle.candy => say('Candy jars', 'جرار الحلوى'),
    Puzzle.untangle => say('Untangle the stars', 'فك تشابك النجوم'),
    Puzzle.lamps => say('Light the lamps', 'أضئ المصابيح'),
  };
}

/// What the finished picture shows, for a screen reader.
String finishedPicture(Scene scene) => say(
  'The finished picture, ${scene.name}',
  'الصورة المكتملة، ${switch (scene) {
    Scene.balloon => 'منطاد',
    Scene.boat => 'قارب',
    Scene.rocket => 'صاروخ',
    Scene.fish => 'سمكة',
    Scene.house => 'بيت',
    Scene.desert => 'صحراء',
  }}',
);

/// Such as `Junior level, 34% lit`.
String levelAndLight(AreaProgress own) => say(
  '${own.level.title} level, ${own.growth.floor()}% lit',
  'مستوى ${own.level.title}، مضاء ${percent(own.growth)}',
);

/// Such as `76% overall`.
String overallScore(double overall) => say(
  '${overall.round()}% overall',
  'المعدّل العام ${percent(overall.round())}',
);

/// Such as `76% overall, Junior level`.
String overallAndLevel(double overall, Level level) => [
  overallScore(overall),
  say('${level.title} level', 'مستوى ${level.title}'),
].join(comma);

/// What each question of a test is like.
String harderQuestions(int count) => say(
  '$count questions, each a little harder',
  '${Arabic.questions(count)}، كل منها أصعب قليلًا',
);

/// Such as `1,234 points`.
String pointsInWords(int points) =>
    say('${withComma(points)} points', Arabic.points(points));

/// Such as `6-day streak`.
String streakInWords(int days) => say('$days-day streak', Arabic.streak(days));

/// Such as `4 right, 1 wrong`.
String rightAndWrong(int right, int wrong) =>
    say('$right right, $wrong wrong', '$right صحيحة، $wrong خاطئة');

/// Such as `40 more points for gold`.
String morePoints(int points, Medal medal) => say(
  '$points more points for ${medal.name}',
  'تحتاج ${Arabic.pointsNeeded(points)} للميدالية ال${medal.title}',
);

/// Such as `Gold takes 510 points`.
String medalTakes(Medal medal, int points) => say(
  '${medal.title} takes $points points',
  'تتطلب ال${medal.title} $points نقطة',
);

/// Such as `Master trial`.
String trialName(Trial trial) => say(
  '${trial.target.title} trial',
  'اختبار الترقية إلى ${trial.target.title}',
);

String trialIsOpen(Trial trial) =>
    say('${trial.target.title} trial is open', '${trialName(trial)} مفتوح');

/// Where a puzzle is practised.
String practiceRoute(Puzzle puzzle) =>
    '/practise/${puzzle.area.key}/practice/${puzzle.key}';

/// The best points in a puzzle, and the medal they win.
String bestPractice(double? points) => switch (points) {
  null => say('Not practised yet', 'لم تتدرّب عليه بعد'),
  final points => [
    say(
      'Best ${points.floor()} points',
      'الأفضل ${Arabic.points(points.floor())}',
    ),
    if (Medal.of(points) case final medal?) say(medal.name, medal.title),
  ].join(comma),
};

/// What a trial takes, such as `5 questions at step 6, 4 must be right`.
String trialRule(Trial trial) => say(
  '${Trial.length} questions at step ${trial.step}, '
      '${Trial.rightNeeded} must be right',
  '${Arabic.questions(Trial.length)} عند الدرجة ${trial.step}، '
      'يجب أن تصح ${Trial.rightNeeded} منها',
);

/// What an area still needs before its next trial opens.
String trialHint(AreaProgress own) {
  final trial = Trial.from(own.level);
  if (trial == null) {
    return say('You hold the highest level here.', 'بلغت أعلى مستوى هنا.');
  }
  final name = say('The ${trial.target.title} trial', trialName(trial));
  final isFull = own.growth >= own.level.ceiling;
  final hasStep = own.highestStep >= trial.stepNeeded;
  final light = own.level.ceiling.round();
  final step = trial.stepNeeded;
  return switch ((isFull, hasStep)) {
    (true, true) => say(
      '$name opens again after one more practice or daily test.',
      'يُفتح $name مرة أخرى بعد تدريب واحد أو اختبار يومي.',
    ),
    (true, false) => say(
      '$name opens when you reach step $step in practice.',
      'يُفتح $name عندما تبلغ الدرجة $step في التدريب.',
    ),
    (false, true) => say(
      '$name opens at $light% lit.',
      'يُفتح $name عندما يصل النور إلى ${percent(light)}.',
    ),
    (false, false) => say(
      '$name opens at $light% lit, once you reach step $step.',
      'يُفتح $name عندما يصل النور إلى ${percent(light)} وتبلغ الدرجة $step.',
    ),
  };
}

extension BadgeInWords on Badge {
  String get title => switch (this) {
    Badge.firstLight => say('First light', 'أول نور'),
    Badge.fullWeek => say('Full week', 'أسبوع كامل'),
    Badge.fullMonth => say('Full month', 'شهر كامل'),
    Badge.quickThinker => say('Quick thinker', 'سريع البديهة'),
    Badge.allRounder => say('All-rounder', 'متعدد المواهب'),
    Badge.comeback => say('Comeback', 'العودة القوية'),
    Badge.fourCrowns => say('Four crowns', 'أربعة تيجان'),
    Badge.fullColour => say('Full colour', 'ألوان كاملة'),
  };

  String get howToWin => switch (this) {
    Badge.firstLight => say(
      'Finish your first daily test',
      'أكمل أول اختبار يومي لك',
    ),
    Badge.fullWeek => say('Reach a 7-day streak', 'العب 7 أيام متتالية'),
    Badge.fullMonth => say('Reach a 30-day streak', 'العب 30 يومًا متتاليًا'),
    Badge.quickThinker => say(
      'Give ${Badge.quickAnswersNeeded} right answers in a row with the full '
          'speed bonus',
      'أجب ${Badge.quickAnswersNeeded} إجابات صحيحة متتالية بمكافأة السرعة '
          'الكاملة',
    ),
    Badge.allRounder => say(
      'Score 60% or more in all four areas, within 5 points of each other',
      'احصل على \u206660%\u2069 أو أكثر في المجالات الأربعة، '
          'بفارق لا يتجاوز 5 نقاط بينها',
    ),
    Badge.comeback => say(
      'Beat yesterday’s weakest area by 20 points',
      'تفوّق بفارق 20 نقطة في أضعف مجالاتك بالأمس',
    ),
    Badge.fourCrowns => say(
      'Win the crown at least once in every area',
      'فز بالتاج مرة واحدة على الأقل في كل مجال',
    ),
    Badge.fullColour => say(
      'Fill the whole brain to 100%',
      'املأ العقل كله حتى \u2066100%\u2069',
    ),
  };
}
