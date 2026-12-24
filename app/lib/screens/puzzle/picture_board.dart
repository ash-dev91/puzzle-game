import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/picture_pieces.dart';
import 'package:brain_crown/drawing/scene_painter.dart';
import 'package:brain_crown/flow/question_clock.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A scrambled picture. Two taps swap two pieces, and so does dragging one
/// onto another.
class PictureBoard extends ConsumerStatefulWidget {
  const new({
    required this.question,
    required this.phase,
    required this.onAnswer,
    required this.ask,
    super.key,
  });

  final PictureQuestion question;
  final QuestionPhase phase;
  final ValueChanged<bool> onAnswer;

  /// What to do now.
  final Widget ask;

  @override
  ConsumerState<PictureBoard> createState() => _PictureBoardState();
}

class _PictureBoardState extends ConsumerState<PictureBoard> {
  late List<int> _pieces = widget.question.start;
  int _used = 0;
  int? _selected;
  int? _draggedFrom;
  int? _draggedTo;

  /// Where the finger took hold, and how far it has pulled the piece.
  Offset _grip = Offset.zero;
  Offset _pull = Offset.zero;

  /// The pieces of the last swap.
  Set<int> _moved = const {};

  /// The choice before a drag began.
  int? _selectedBefore;

  PictureQuestion get _question => widget.question;

  bool get _isOpen => widget.phase == QuestionPhase.answer;

  int get _left => _question.swaps - _used;

  void _tap(int place) {
    if (!_isOpen) return;
    final selected = _selected;
    if (selected != null && _question.canSwap(selected, place)) {
      return _swap(selected, place);
    }
    ref.read(feedbackProvider).tap();
    setState(() => _selected = place == selected ? null : place);
  }

  void _swap(int a, int b) {
    ref.read(feedbackProvider).tap();
    setState(() {
      _moved = {_pieces[b], _pieces[a]};
      _pieces = PictureQuestion.swapped(_pieces, a, b);
      _used++;
      _selected = null;
    });
    if (PictureQuestion.isSolved(_pieces)) {
      widget.onAnswer(true);
    } else if (_left == 0) {
      widget.onAnswer(false);
    }
  }

  void _drag(Offset position, Size size) {
    if (!_isOpen) return;
    final place = _placeAt(position, size);
    _draggedTo = place;
    if (_draggedFrom != null) {
      return setState(() => _pull = position - _grip);
    }
    _draggedFrom = place;
    _selectedBefore = _selected;
    _grip = position;
    setState(() => _selected = place);
  }

  void _drop() {
    final (from, to) = (_draggedFrom, _draggedTo);
    _draggedFrom = _draggedTo = null;
    _pull = Offset.zero;
    if (!_isOpen || from == null) return;
    if (to == from) {
      // A finger that slipped a little during a tap.
      _selected = _selectedBefore;
      _tap(from);
    } else if (to != null && _question.canSwap(from, to)) {
      _swap(from, to);
    } else {
      setState(() => _selected = null);
    }
  }

  /// The place at [position], or null outside the picture.
  int? _placeAt(Offset position, Size size) {
    final column = (position.dx / size.width * _question.columns).floor();
    final row = (position.dy / size.height * _question.rows).floor();
    final isInside =
        column >= 0 &&
        column < _question.columns &&
        row >= 0 &&
        row < _question.rows;
    return isInside ? row * _question.columns + column : null;
  }

  @override
  Widget build(BuildContext context) {
    final isOver = widget.phase == QuestionPhase.feedback;
    final isSolved = PictureQuestion.isSolved(_pieces);
    final selected = _selected;
    return Column(
      spacing: 12,
      children: [
        _Goal(question: _question, left: _left),
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: _question.columns / _question.rows,
              child: LayoutBuilder(
                builder: (context, limits) => GestureDetector(
                  onTapUp: (tap) {
                    final place = _placeAt(tap.localPosition, limits.biggest);
                    if (place != null) _tap(place);
                  },
                  onPanStart: (drag) =>
                      _drag(drag.localPosition, limits.biggest),
                  onPanUpdate: (drag) =>
                      _drag(drag.localPosition, limits.biggest),
                  onPanEnd: (_) => _drop(),
                  onPanCancel: _drop,
                  excludeFromSemantics: true,
                  child: Stack(
                    children: [
                      Pop(
                        trigger: isSolved && isOver ? isSolved : null,
                        size: 0.05,
                        // A finished picture closes its gaps.
                        child: Glide(
                          value: isOver ? 0 : 4,
                          builder: (context, gap) => ClipRRect(
                            borderRadius: BorderRadius.circular(20 - 5 * gap),
                            clipBehavior: isOver ? Clip.antiAlias : Clip.none,
                            child: PicturePieces(
                              scene: _question.scene,
                              columns: _question.columns,
                              pieces: isOver ? ([..._pieces]..sort()) : _pieces,
                              gap: gap,
                              selected: selected,
                              dragged: _pull,
                              moved: _moved,
                              isDimmed: selected == null
                                  ? null
                                  : (place) =>
                                        place != selected &&
                                        !_question.canSwap(selected, place),
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(child: _spokenPlaces()),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        widget.ask,
      ],
    );
  }

  /// What a screen reader says and taps.
  Widget _spokenPlaces() => Column(
    children: [
      for (var row = 0; row < _question.rows; row++)
        Expanded(
          child: Row(
            children: [
              for (var column = 0; column < _question.columns; column++)
                Expanded(child: _spokenPlace(row * _question.columns + column)),
            ],
          ),
        ),
    ],
  );

  Widget _spokenPlace(int place) => Semantics(
    button: true,
    enabled: _isOpen,
    selected: place == _selected,
    label: say(
      'Place ${place + 1} has piece ${_pieces[place] + 1}',
      'في المكان ${place + 1} القطعة ${_pieces[place] + 1}',
    ),
    onTap: _isOpen ? () => _tap(place) : null,
    child: const SizedBox.expand(),
  );
}

/// The finished picture, and how many swaps are left.
class _Goal extends StatelessWidget {
  const new({required this.question, required this.left});

  final PictureQuestion question;
  final int left;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SizedBox(
      height: 92,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 20,
        children: [
          Semantics(
            image: true,
            label: finishedPicture(question.scene),
            child: AspectRatio(
              aspectRatio: question.columns / question.rows,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CustomPaint(painter: ScenePainter(question.scene)),
              ),
            ),
          ),
          Flexible(
            child: MergeSemantics(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Pop(
                    trigger: left,
                    size: 0.25,
                    child: Text('$left', style: plainStyle(34, Palette.ink)),
                  ),
                  Text(
                    say(
                      left == 1 ? 'swap left' : 'swaps left',
                      'التبديلات المتبقية',
                    ),
                    style: text.bodyMedium!.copyWith(color: Palette.quietInk),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
