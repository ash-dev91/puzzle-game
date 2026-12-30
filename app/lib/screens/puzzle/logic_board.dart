import 'dart:math';

import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/scales_view.dart';
import 'package:brain_crown/drawing/shapes.dart';
import 'package:brain_crown/flow/question_clock.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/number_pad.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The scales, with the shapes to order or a number pad below them.
class LogicBoard extends StatelessWidget {
  const new({
    required this.question,
    required this.phase,
    required this.onAnswer,
    required this.ask,
    super.key,
  });

  final LogicQuestion question;
  final QuestionPhase phase;
  final ValueChanged<bool> onAnswer;

  /// What to do now.
  final Widget ask;

  /// Below each other or, in low and wide [room], side by side. Whichever
  /// makes the scales larger.
  Axis _directionIn(Size room) {
    final count = question.scales.length;
    final stacked = min(
      room.width,
      room.height / count * ScalesView.aspectRatio,
    );
    final beside = min(
      room.width / count,
      room.height * ScalesView.aspectRatio,
    );
    return beside > stacked ? Axis.horizontal : Axis.vertical;
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: 12,
    children: [
      Expanded(
        child: PictureFrame(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: LayoutBuilder(
            builder: (context, limits) => Flex(
              direction: _directionIn(limits.biggest),
              children: [
                for (final scales in question.scales)
                  Expanded(child: Center(child: SwingingScales(scales))),
              ],
            ),
          ),
        ),
      ),
      ask,
      switch (question) {
        final OrderQuestion question => _OrderKeys(
          question: question,
          phase: phase,
          onAnswer: onAnswer,
        ),
        WeighQuestion(:final answer) => NumberPad(
          area: Area.logic,
          answer: answer,
          isOpen: phase == QuestionPhase.answer,
          isOver: phase == QuestionPhase.feedback,
          onAnswer: onAnswer,
        ),
      },
    ],
  );
}

/// Taps number the shapes. Tapping a numbered shape takes its number back.
class _OrderKeys extends ConsumerStatefulWidget {
  const new({
    required this.question,
    required this.phase,
    required this.onAnswer,
  });

  final OrderQuestion question;
  final QuestionPhase phase;
  final ValueChanged<bool> onAnswer;

  @override
  ConsumerState<_OrderKeys> createState() => _OrderKeysState();
}

class _OrderKeysState extends ConsumerState<_OrderKeys> {
  final List<Shape> _tapped = [];

  void _tap(Shape shape) {
    ref.read(feedbackProvider).tap();
    setState(() {
      if (!_tapped.remove(shape)) _tapped.add(shape);
    });
    final answer = widget.question.answer;
    if (_tapped.length < answer.length) return;
    widget.onAnswer(
      [for (final (i, shape) in _tapped.indexed) shape == answer[i]]
          .every((right) => right),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOver = widget.phase == QuestionPhase.feedback;
    final answer = widget.question.answer;
    final numbered = isOver ? answer : _tapped;
    return SizedBox(
      height: 104,
      child: Row(
        spacing: 10,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final shape in widget.question.choices)
            Expanded(
              child: AnswerKey(
                label: numbered.contains(shape)
                    ? say(
                        '${shape.title}, number ${numbered.indexOf(shape) + 1}',
                        '${shape.title}، رقم ${numbered.indexOf(shape) + 1}',
                      )
                    : shape.title,
                area: Area.logic,
                radius: 14,
                lit: !isOver && _tapped.contains(shape),
                mark: isOver ? KeyMark.right : KeyMark.none,
                popDelay: Duration(
                  milliseconds: 70 * max(0, numbered.indexOf(shape)),
                ),
                onTap: widget.phase == QuestionPhase.answer
                    ? () => _tap(shape)
                    : null,
                child: (ink) => _OrderKeyFace(
                  shape: shape,
                  number: numbered.indexOf(shape) + 1,
                  ink: ink,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OrderKeyFace extends StatelessWidget {
  const new({required this.shape, required this.number, required this.ink});

  final Shape shape;

  /// The place in the order, or 0 before the shape is tapped.
  final int number;
  final Color ink;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (number > 0)
          Entrance(
            duration: const Duration(milliseconds: 240),
            from: const Offset(0, 8),
            scaleFrom: 0.5,
            curve: const Springy(),
            child: Text('$number', style: plainStyle(22, ink)),
          ),
        Glide(
          value: number > 0 ? 46 : 54,
          curve: const Springy(),
          builder: (context, size) =>
              ShapeIcon(shape, size: size, colour: shape.colour, hasEdge: true),
        ),
      ],
    ),
  );
}
