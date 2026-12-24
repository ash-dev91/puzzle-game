import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/untangle_view.dart';
import 'package:brain_crown/flow/question_clock.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Stars that the player drags until their lines no longer cross.
class UntangleBoard extends ConsumerStatefulWidget {
  const new({
    required this.question,
    required this.phase,
    required this.onAnswer,
    required this.ask,
    super.key,
  });

  final UntangleQuestion question;
  final QuestionPhase phase;
  final ValueChanged<bool> onAnswer;

  /// What to do, or how it went.
  final Widget ask;

  @override
  ConsumerState<UntangleBoard> createState() => _UntangleBoardState();
}

class _UntangleBoardState extends ConsumerState<UntangleBoard> {
  /// How near to a star a finger has to be, on the screen.
  static const double _reach = 44;

  /// How far a screen reader moves a star at a time.
  static const double _stride = 100;

  static const int _edge = UntangleQuestion.side;

  late List<Spot> _spots = _question.start;
  int? _held;

  /// From the finger to the middle of the held star, so that it doesn't jump.
  Offset _grip = Offset.zero;

  UntangleQuestion get _question => widget.question;

  bool get _isOpen => widget.phase == QuestionPhase.answer;

  static Offset _offset(Spot spot) =>
      Offset(spot.$1.toDouble(), spot.$2.toDouble());

  static Spot _spot(Offset place) =>
      (place.dx.round().clamp(0, _edge), place.dy.round().clamp(0, _edge));

  void _take(Offset finger, double size) {
    if (!_isOpen) return;
    double away(int star) =>
        (UntangleView.toScreen(_offset(_spots[star]), size) - finger).distance;
    final nearest = [for (var star = 0; star < _spots.length; star++) star]
        .reduce((a, b) => away(a) <= away(b) ? a : b);
    if (away(nearest) > _reach) return;
    ref.read(feedbackProvider).tap();
    _grip = UntangleView.toScreen(_offset(_spots[nearest]), size) - finger;
    setState(() => _held = nearest);
  }

  void _pull(Offset finger, double size) {
    final held = _held;
    if (!_isOpen || held == null) return;
    _move(held, UntangleView.toBoard(finger + _grip, size));
  }

  void _move(int star, Offset place) =>
      setState(() => _spots = [..._spots]..[star] = _spot(place));

  void _drop() {
    if (_held == null) return;
    setState(() => _held = null);
    _check();
  }

  void _check() {
    if (_isOpen && _question.isSolved(_spots)) widget.onAnswer(true);
  }

  @override
  Widget build(BuildContext context) {
    final isOver = widget.phase == QuestionPhase.feedback;
    final isSolved = _question.isSolved(_spots) && _held == null;
    return Column(
      spacing: 12,
      children: [
        Expanded(
          child: PictureFrame(
            colour: PictureFrame.night,
            padding: const EdgeInsets.all(8),
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: LayoutBuilder(
                  builder: (context, limits) {
                    final size = limits.biggest.shortestSide;
                    return GestureDetector(
                      dragStartBehavior: DragStartBehavior.down,
                      onPanStart: (drag) => _take(drag.localPosition, size),
                      onPanUpdate: (drag) => _pull(drag.localPosition, size),
                      onPanEnd: (_) => _drop(),
                      onPanCancel: _drop,
                      excludeFromSemantics: true,
                      child: Stack(
                        children: [
                          // After the time is up, the stars go to an answer.
                          Glide(
                            value: isOver && !isSolved ? 1 : 0,
                            duration: const Duration(milliseconds: 800),
                            curve: Curves.easeInOutCubic,
                            builder: (context, moved) => UntangleView(
                              lines: _question.lines,
                              spots: [
                                for (var i = 0; i < _spots.length; i++)
                                  Offset.lerp(
                                    _offset(_spots[i]),
                                    _offset(_question.answer[i]),
                                    moved,
                                  )!,
                              ],
                              crossed: moved == 0
                                  ? UntangleQuestion.crossed(
                                      _spots,
                                      _question.lines,
                                    )
                                  : const {},
                              held: isOver ? null : _held,
                              isSolved: isOver && isSolved,
                            ),
                          ),
                          for (var star = 0; star < _spots.length; star++)
                            _spokenStar(star, size),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        widget.ask,
      ],
    );
  }

  /// What a screen reader says, and how it moves a star.
  Widget _spokenStar(int star, double size) {
    final crossed = UntangleQuestion.crossed(_spots, _question.lines);
    final count = crossed.where((line) {
      final (a, b) = _question.lines[line];
      return a == star || b == star;
    }).length;
    void by(double dx, double dy) {
      ref.read(feedbackProvider).tap();
      _move(star, _offset(_spots[star]) + Offset(dx, dy));
      _check();
    }

    return Positioned.fromRect(
      rect: Rect.fromCircle(
        center: UntangleView.toScreen(_offset(_spots[star]), size),
        radius: 24,
      ),
      child: Semantics(
        container: true,
        label: say(
          'Star ${star + 1}, '
              '${count == 1 ? '1 crossed line' : '$count crossed lines'}',
          'النجمة ${star + 1}، الخطوط المتقاطعة: $count',
        ),
        customSemanticsActions: _isOpen
            ? {
                CustomSemanticsAction(
                  label: say('Move up', 'حرّك لأعلى'),
                ): () =>
                    by(0, -_stride),
                CustomSemanticsAction(
                  label: say('Move down', 'حرّك لأسفل'),
                ): () =>
                    by(0, _stride),
                CustomSemanticsAction(
                  label: say('Move left', 'حرّك يسارًا'),
                ): () =>
                    by(-_stride, 0),
                CustomSemanticsAction(
                  label: say('Move right', 'حرّك يمينًا'),
                ): () =>
                    by(_stride, 0),
              }
            : null,
        child: const SizedBox.expand(),
      ),
    );
  }
}
