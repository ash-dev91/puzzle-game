import 'package:brain_crown/drawing/spotlight_view.dart';
import 'package:brain_crown/flow/question_clock.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// An object in the dark, and nine names to choose from.
class SpotlightBoard extends StatefulWidget {
  const new({
    required this.question,
    required this.phase,
    required this.answeringMs,
    required this.lessMotion,
    required this.onAnswer,
    required this.ask,
    super.key,
  });

  final SpotlightQuestion question;
  final QuestionPhase phase;

  /// How long the player has been looking.
  final ValueListenable<int> answeringMs;
  final bool lessMotion;
  final ValueChanged<bool> onAnswer;

  /// What to do now.
  final Widget ask;

  @override
  State<SpotlightBoard> createState() => _SpotlightBoardState();
}

class _SpotlightBoardState extends State<SpotlightBoard> {
  HiddenObject? _chosen;

  void _choose(HiddenObject object) {
    setState(() => _chosen = object);
    widget.onAnswer(object == widget.question.object);
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: 12,
    children: [
      Expanded(
        child: Center(
          child: PictureFrame(
            child: SpotlightView(
              question: widget.question,
              shownMs: widget.answeringMs,
              lessMotion: widget.lessMotion,
              isLit: widget.phase == QuestionPhase.feedback,
            ),
          ),
        ),
      ),
      widget.ask,
      ObjectKeys(
        question: widget.question,
        chosen: _chosen,
        isOver: widget.phase == QuestionPhase.feedback,
        onChosen: widget.phase == QuestionPhase.answer ? _choose : null,
      ),
    ],
  );
}

/// A key for each name that the object in the dark could have.
class ObjectKeys extends StatelessWidget {
  const new({
    required this.question,
    required this.chosen,
    required this.isOver,
    required this.onChosen,
    super.key,
  });

  static const _perRow = 3;

  final SpotlightQuestion question;

  /// What the player tapped.
  final HiddenObject? chosen;

  /// Whether the right answer is on show.
  final bool isOver;

  /// Null while a tap does nothing.
  final ValueChanged<HiddenObject>? onChosen;

  KeyMark _markOf(HiddenObject object) {
    if (!isOver) return KeyMark.none;
    if (object == question.object) return KeyMark.right;
    return object == chosen ? KeyMark.wrong : KeyMark.none;
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: 9,
    children: [
      for (var first = 0; first < question.options.length; first += _perRow)
        SizedBox(
          height: 48,
          child: Row(
            spacing: 8,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final object in question.options.skip(first).take(_perRow))
                Expanded(child: _key(context, object)),
            ],
          ),
        ),
    ],
  );

  Widget _key(BuildContext context, HiddenObject object) => AnswerKey(
    label: object.title,
    area: Area.visual,
    mark: _markOf(object),
    onTap: onChosen == null ? null : () => onChosen!(object),
    child: (ink) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          object.title,
          style: Theme.of(context).textTheme.labelLarge!.copyWith(color: ink),
        ),
      ),
    ),
  );
}
