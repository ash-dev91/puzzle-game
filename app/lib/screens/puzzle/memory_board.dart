import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/data/sounds.dart';
import 'package:brain_crown/drawing/shapes.dart';
import 'package:brain_crown/flow/question_clock.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Six shapes that light up in turn and are then tapped in order.
class MemoryBoard extends ConsumerStatefulWidget {
  const new({
    required this.question,
    required this.phase,
    required this.shownMs,
    required this.onAnswer,
    required this.ask,
    super.key,
  });

  final MemoryQuestion question;
  final QuestionPhase phase;
  final ValueListenable<int> shownMs;
  final ValueChanged<bool> onAnswer;

  /// What to do now.
  final Widget ask;

  @override
  ConsumerState<MemoryBoard> createState() => _MemoryBoardState();
}

class _MemoryBoardState extends ConsumerState<MemoryBoard> {
  /// The shapes after a mistake. White ones would look like the empty dots.
  static final Color _stillToCome = Color.lerp(
    Palette.memory,
    Palette.paper,
    0.55,
  )!;

  int? _litIndex;
  int _tapped = 0;
  Shape? _mistake;

  @override
  void initState() {
    super.initState();
    widget.shownMs.addListener(_follow);
  }

  @override
  void dispose() {
    widget.shownMs.removeListener(_follow);
    super.dispose();
  }

  void _follow() {
    final index = widget.question.litAt(widget.shownMs.value);
    if (index == _litIndex) return;
    if (index != null) {
      ref
          .read(feedbackProvider)
          .play(Sound.ofShape(widget.question.sequence[index]));
    }
    setState(() => _litIndex = index);
  }

  void _tap(Shape shape) {
    final answer = widget.question.answer;
    final right = shape == answer[_tapped];
    if (right) ref.read(feedbackProvider).shapeTap(shape);
    setState(() => right ? _tapped++ : _mistake = shape);
    if (!right) {
      widget.onAnswer(false);
    } else if (_tapped == answer.length) {
      widget.onAnswer(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.question;
    final isOver = widget.phase == QuestionPhase.feedback;
    final lit = widget.phase == QuestionPhase.show && _litIndex != null
        ? question.sequence[_litIndex!]
        : null;
    return Column(
      spacing: 12,
      children: [
        SizedBox(
          height: 34,
          child: isOver
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    spacing: 8,
                    children: [
                      for (final (i, shape) in question.answer.indexed)
                        Entrance(
                          delay: Duration(milliseconds: 45 * i),
                          duration: const Duration(milliseconds: 320),
                          from: Offset.zero,
                          scaleFrom: 0.3,
                          curve: const Springy(10),
                          child: ShapeIcon(
                            shape,
                            size: 32,
                            colour: i < _tapped ? Palette.memory : _stillToCome,
                            hasEdge: true,
                          ),
                        ),
                    ],
                  ),
                )
              : _Dots(done: _tapped, count: question.sequence.length),
        ),
        Expanded(
          child: PictureFrame(
            colour: PictureFrame.night,
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 15),
            child: Column(
              spacing: 14,
              children: [
                for (var row = 0; row < 3; row++)
                  Expanded(
                    child: Row(
                      spacing: 12,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final shape in Shape.values.skip(row * 2).take(2))
                          Expanded(
                            child: AnswerKey(
                              label: shape.title,
                              area: Area.memory,
                              radius: 14,
                              lit: shape == lit,
                              glows: true,
                              mark: isOver && shape == _mistake
                                  ? KeyMark.wrong
                                  : KeyMark.none,
                              onTap: widget.phase == QuestionPhase.answer
                                  ? () => _tap(shape)
                                  : null,
                              child: (ink) => Pop(
                                trigger: shape == lit ? _litIndex : null,
                                size: 0.2,
                                child: ShapeIcon(shape, size: 74, colour: ink),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        widget.ask,
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  const new({required this.done, required this.count});

  final int done;
  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    label: say('$done of $count done', 'أنهيت $done من $count'),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 12,
      children: [
        for (var i = 0; i < count; i++)
          Pop(
            trigger: i < done ? i : null,
            size: 0.4,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < done ? Palette.memory : Palette.paper,
                border: Border.all(color: Palette.darkMetal, width: 2),
              ),
              child: const SizedBox.square(dimension: 22),
            ),
          ),
      ],
    ),
  );
}
