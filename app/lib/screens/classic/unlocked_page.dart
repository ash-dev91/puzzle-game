import 'dart:math';

import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/burst.dart';
import 'package:brain_crown/drawing/classic/exercise_icon.dart';
import 'package:brain_crown/drawing/coach.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/page_body.dart';
import 'package:brain_crown/widgets/professor_says.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The exercises that the brain rating just opened. Each locked card shakes,
/// cracks open and turns to show what is on it.
class UnlockedPage extends ConsumerStatefulWidget {
  const new({
    required this.exercises,
    required this.onExercises,
    required this.onQuit,
    super.key,
  });

  final List<Exercise> exercises;

  /// Opens the page with all exercises.
  final VoidCallback onExercises;
  final VoidCallback onQuit;

  @override
  ConsumerState<UnlockedPage> createState() => _UnlockedPageState();
}

class _UnlockedPageState extends ConsumerState<UnlockedPage>
    with TickerProviderStateMixin {
  static const _confettiLength = Duration(milliseconds: 2200);

  /// When the first card moves, and how long after it the next one does.
  static const int _startMs = 420;
  static const int _stepMs = 260;
  static const int _cardMs = 900;

  late final int _endMs =
      _startMs + _stepMs * (widget.exercises.length - 1) + _cardMs;
  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _endMs),
  )..addListener(_cheer);
  late final AnimationController _confetti = AnimationController(
    vsync: this,
    duration: _confettiLength,
  );

  /// How many cards have cracked.
  int _cracked = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_time.value > 0) return;
    if (lessMotionOf(context)) {
      _cracked = widget.exercises.length;
      _time.value = 1;
      ref.read(feedbackProvider).crown();
    } else {
      _time.forward();
    }
  }

  /// How far the card at [place] is, from 0 to 1.
  double _partOf(int place) {
    final from = _startMs + _stepMs * place;
    return partOf(_time.value * _endMs, from.toDouble(), from + 1.0 * _cardMs);
  }

  void _cheer() {
    if (_cracked == widget.exercises.length ||
        _partOf(_cracked) < _LockedFace.crackedAt) {
      return;
    }
    _cracked++;
    final feedback = ref.read(feedbackProvider);
    if (_cracked < widget.exercises.length) return feedback.lightUp(_cracked);
    feedback.crown();
    _confetti.forward();
  }

  @override
  void dispose() {
    _time.dispose();
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final exercises = widget.exercises;
    return PageBody(
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          BigButton(
            label: say('Try them now', 'جرّبها الآن'),
            onPressed: widget.onExercises,
          ),
          BigButton.quiet(
            label: say('Back to home', 'العودة إلى الرئيسية'),
            onPressed: widget.onQuit,
          ),
        ],
      ),
      children: [
        const SizedBox(height: 8),
        Text(
          say('New exercises!', 'تمارين جديدة!'),
          textAlign: TextAlign.center,
          style: text.headlineLarge,
        ),
        const PageGap(),
        Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedBuilder(
              animation: _time,
              builder: (context, _) => Column(
                spacing: 12,
                children: [
                  for (var row = 0; row < exercises.length; row += 2)
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 12,
                        children: [
                          for (final place in [row, row + 1])
                            Expanded(
                              child: place < exercises.length
                                  ? _OpeningCard(
                                      exercises[place],
                                      time: _partOf(place),
                                    )
                                  : const SizedBox(),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: LayoutBuilder(
                  builder: (context, limits) => CustomPaint(
                    painter: BurstPainter(
                      time: _confetti,
                      length: _confettiLength,
                      kind: BurstKind.confetti,
                      origin: limits.biggest.center(Offset.zero),
                      colours: [
                        Colors.white,
                        for (final area in Area.values) area.colour,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const PageGap(),
        ProfessorSays(
          mood: Mood.happy,
          child: Column(
            spacing: 4,
            children: [
              Text(
                say(
                  'Your brain rating is over ${exercises.first.opensAt}',
                  'تجاوز تقييم عقلك ${exercises.first.opensAt}',
                ),
                textAlign: TextAlign.center,
                style: text.titleLarge!.copyWith(
                  color: Palette.background,
                  height: 1.15,
                ),
              ),
              Text(
                say(
                  'These join your four daily rounds from tomorrow.',
                  'تنضم هذه إلى جولاتك اليومية الأربع ابتداءً من الغد.',
                ),
                textAlign: TextAlign.center,
                style: text.bodyMedium!.copyWith(color: Palette.ink),
              ),
            ],
          ),
        ),
        const PageGap(),
      ],
    );
  }
}

/// A card at one moment of its opening.
class _OpeningCard extends StatelessWidget {
  const new(this.exercise, {required this.time});

  final Exercise exercise;

  /// From 0, locked, to 1, open.
  final double time;

  @override
  Widget build(BuildContext context) {
    final turn = partOf(time, 0.56, 1);
    final shake = partOf(time, 0, 0.5);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Opacity(
          opacity: turn > 0 ? 1 : 0,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0014)
              ..rotateY((1 - const Springy(7).transform(turn)) * -pi / 2),
            child: _OpenFace(exercise),
          ),
        ),
        if (time < 1)
          Positioned.fill(
            child: ExcludeSemantics(
              child: Transform.rotate(
                angle: 0.055 * sin(shake * 7 * pi) * sin(shake * pi),
                child: CustomPaint(painter: _LockedFace(time)),
              ),
            ),
          ),
      ],
    );
  }
}

/// The side of the card with its exercise.
class _OpenFace extends StatelessWidget {
  const new(this.exercise);

  final Exercise exercise;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: PaperCard(
      hasCorners: false,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: exercise.area.colour,
              shape: BoxShape.circle,
              border: Border.all(color: Palette.ink, width: 2),
            ),
            child: ExerciseIcon(exercise, colour: Palette.ink, size: 38),
          ),
          Text(
            exercise.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge!
                .copyWith(color: Palette.ink, height: 1.1),
          ),
          Text(
            exercise.area.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall!
                .copyWith(color: Palette.quietInk),
          ),
        ],
      ),
    ),
  );
}

/// The locked side of a card. A crack runs down it, and then the two halves
/// fall away.
class _LockedFace extends CustomPainter {
  const new(this.time);

  final double time;

  /// When the crack reaches the lower edge.
  static const double crackedAt = 0.55;

  /// How far the crack is to the side of the middle, from the top down.
  static const _bends = [0.03, -0.08, 0.05, -0.05, 0.09, -0.02];

  @override
  void paint(Canvas canvas, Size size) {
    final crack = [
      for (final (i, bend) in _bends.indexed)
        Offset(
          (0.5 + bend) * size.width,
          i * size.height / (_bends.length - 1),
        ),
    ];
    final fall = partOf(time, crackedAt, 0.9);
    if (fall == 0) {
      _face(canvas, size);
      _crack(canvas, size, crack, partOf(time, 0.38, crackedAt));
      return;
    }
    if (fall == 1) return;
    for (final side in const [-1, 1]) {
      final edge = side < 0 ? 0.0 : size.width;
      canvas
        ..saveLayer(
          (Offset.zero & size).inflate(size.width),
          Paint()
            ..color = Colors.white.withValues(alpha: 1 - partOf(fall, 0.4, 1)),
        )
        ..translate(side * 70 * fall, 150 * fall * fall)
        ..translate(edge, size.height)
        ..rotate(side * 0.5 * fall)
        ..translate(-edge, -size.height)
        ..clipPath(
          Path()..addPolygon([
            Offset(edge, 0),
            ...crack,
            Offset(edge, size.height),
          ], true),
        );
      _face(canvas, size);
      canvas.restore();
    }
  }

  void _face(Canvas canvas, Size size) {
    final card = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(1.5),
      const Radius.circular(10),
    );
    canvas
      ..drawRRect(card, Paint()..color = Palette.deepBoard)
      ..drawRRect(
        card,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = Palette.metal,
      );
    // A padlock.
    final middle = size.center(Offset.zero);
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: middle + const Offset(0, 10),
        width: 48,
        height: 38,
      ),
      const Radius.circular(7),
    );
    canvas
      ..drawArc(
        Rect.fromCenter(
          center: middle - const Offset(0, 9),
          width: 30,
          height: 34,
        ),
        pi,
        pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..color = Palette.darkMetal,
      )
      ..drawRRect(body, Paint()..color = Palette.metal)
      ..drawCircle(
        middle + const Offset(0, 7),
        5,
        Paint()..color = Palette.deepBoard,
      )
      ..drawRect(
        Rect.fromCenter(
          center: middle + const Offset(0, 14),
          width: 4,
          height: 12,
        ),
        Paint()..color = Palette.deepBoard,
      );
  }

  /// The upper [part] of the crack.
  void _crack(Canvas canvas, Size size, List<Offset> crack, double part) {
    if (part == 0) return;
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(0, 0, size.width, size.height * part))
      ..drawPath(
        Path()..addPolygon(crack, false),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeJoin = StrokeJoin.round
          ..color = Palette.glow,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_LockedFace old) => old.time != time;
}
