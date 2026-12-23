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
  static const _perRow = 3;

  HiddenObject? _chosen;

  void _choose(HiddenObject object) {
    setState(() => _chosen = object);
    widget.onAnswer(object == widget.question.object);
  }

  KeyMark _markOf(HiddenObject object) {
    if (widget.phase != QuestionPhase.feedback) return KeyMark.none;
    if (object == widget.question.object) return KeyMark.right;
    return object == _chosen ? KeyMark.wrong : KeyMark.none;
  }

  @override
  Widget build(BuildContext context) {
    final options = widget.question.options;
    return Column(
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
        Column(
          spacing: 10,
          children: [
            for (var first = 0; first < options.length; first += _perRow)
              SizedBox(
                height: 46,
                child: Row(
                  spacing: 8,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final object in options.skip(first).take(_perRow))
                      Expanded(child: _key(object)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _key(HiddenObject object) => AnswerKey(
    label: object.title,
    area: Area.visual,
    mark: _markOf(object),
    onTap: widget.phase == QuestionPhase.answer ? () => _choose(object) : null,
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
