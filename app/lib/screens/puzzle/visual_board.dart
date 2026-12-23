import 'package:brain_crown/drawing/sky_view.dart';
import 'package:brain_crown/flow/question_clock.dart';
import 'package:brain_crown/widgets/number_pad.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The sky, and a number pad that wakes up when the sky is empty.
class VisualBoard extends StatelessWidget {
  const new({
    required this.question,
    required this.phase,
    required this.shownMs,
    required this.lessMotion,
    required this.onAnswer,
    required this.ask,
    super.key,
  });

  final VisualQuestion question;
  final QuestionPhase phase;
  final ValueListenable<int> shownMs;
  final bool lessMotion;
  final ValueChanged<bool> onAnswer;

  /// What to do now.
  final Widget ask;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 12,
    children: [
      Expanded(
        child: PictureFrame(
          child: SkyView(
            question: question,
            clock: shownMs,
            lessMotion: lessMotion,
          ),
        ),
      ),
      ask,
      NumberPad(
        area: Area.visual,
        answer: question.answer,
        isOpen: phase == QuestionPhase.answer,
        isOver: phase == QuestionPhase.feedback,
        onAnswer: onAnswer,
      ),
    ],
  );
}
