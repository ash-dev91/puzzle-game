import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/number_grid.dart';
import 'package:brain_crown/flow/question_clock.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A grid of numbers to cross by dragging or tapping from corner to corner.
class PathBoard extends ConsumerStatefulWidget {
  const new({
    required this.question,
    required this.phase,
    required this.onAnswer,
    required this.ask,
    super.key,
  });

  final PathQuestion question;
  final QuestionPhase phase;

  /// Gets what the numbers of the player's path add up to.
  final ValueChanged<int> onAnswer;

  /// What to do now.
  final Widget ask;

  @override
  ConsumerState<PathBoard> createState() => _PathBoardState();
}

class _PathBoardState extends ConsumerState<PathBoard> {
  List<int> _path = const [0];

  PathQuestion get _question => widget.question;

  bool get _isOpen => widget.phase == QuestionPhase.answer;

  void _touch(int? place) {
    if (!_isOpen || place == null) return;
    final path = _question.touched(_path, place);
    if (path == null) return;
    ref.read(feedbackProvider).tap();
    setState(() => _path = path);
    if (path.last == _question.numbers.length - 1) {
      widget.onAnswer(_question.totalOf(path));
    }
  }

  /// The place under a finger. While dragging, the edges of a place don't
  /// count, so that cutting a corner doesn't touch the place beside it.
  int? _placeAt(Offset position, Size size, {double edge = 0}) {
    final x = position.dx / size.width * _question.columns;
    final y = position.dy / size.height * _question.rows;
    final (column, row) = (x.floor(), y.floor());
    final isInside =
        column >= 0 &&
        column < _question.columns &&
        row >= 0 &&
        row < _question.rows;
    if (!isInside) return null;
    final isAtEdge = [
      for (final way in [x - column, y - row]) way < edge || way > 1 - edge,
    ].contains(true);
    return isAtEdge ? null : row * _question.columns + column;
  }

  @override
  Widget build(BuildContext context) {
    final isOver = widget.phase == QuestionPhase.feedback;
    return Column(
      spacing: 12,
      children: [
        Expanded(
          child: PictureFrame(
            colour: PictureFrame.night,
            padding: const EdgeInsets.all(10),
            child: _grid(isOver: isOver),
          ),
        ),
        widget.ask,
      ],
    );
  }

  Widget _grid({required bool isOver}) => Center(
    child: AspectRatio(
      aspectRatio: _question.columns / _question.rows,
      child: LayoutBuilder(
        builder: (context, limits) {
          void drag(Offset position) =>
              _touch(_placeAt(position, limits.biggest, edge: 0.16));
          return GestureDetector(
            onTapUp: (tap) =>
                _touch(_placeAt(tap.localPosition, limits.biggest)),
            onPanStart: (start) => drag(start.localPosition),
            onPanUpdate: (update) => drag(update.localPosition),
            excludeFromSemantics: true,
            child: Stack(
              children: [
                ExcludeSemantics(
                  child: NumberGrid(
                    columns: _question.columns,
                    numbers: _question.numbers,
                    path: isOver ? _question.answer : _path,
                    next: _isOpen ? _question.nextFor(_path) : const {},
                    isSolved:
                        isOver &&
                        _question.totalOf(_path) == _question.target &&
                        _path.last == _question.numbers.length - 1,
                  ),
                ),
                Positioned.fill(child: _spokenPlaces()),
              ],
            ),
          );
        },
      ),
    ),
  );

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
    enabled: _isOpen && _question.touched(_path, place) != null,
    selected: _path.contains(place),
    label:
        '${NumberGrid.signed(_question.numbers[place])}, '
        '${say('row', 'الصف')} ${place ~/ _question.columns + 1}, '
        '${say('column', 'العمود')} ${place % _question.columns + 1}',
    onTap: _isOpen ? () => _touch(place) : null,
    child: const SizedBox.expand(),
  );
}
