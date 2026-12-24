import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/flood_view.dart';
import 'package:brain_crown/drawing/shapes.dart';
import 'package:brain_crown/flow/question_clock.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_crown/widgets/tap_spot.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const _answerMove = Duration(milliseconds: QuestionClock.floodMoveMs);

/// A board that the player fills with one colour. A tap on a key or on a tile
/// picks the next colour.
class FloodBoard extends ConsumerStatefulWidget {
  const new({
    required this.question,
    required this.phase,
    required this.onAnswer,
    required this.ask,
    super.key,
  });

  final FloodQuestion question;
  final QuestionPhase phase;
  final ValueChanged<bool> onAnswer;

  /// What to do, or how it went.
  final Widget ask;

  @override
  ConsumerState<FloodBoard> createState() => _FloodBoardState();
}

class _FloodBoardState extends ConsumerState<FloodBoard> {
  late List<Tint> _tiles = _question.start;
  int _used = 0;

  FloodQuestion get _question => widget.question;

  bool get _isOpen => widget.phase == QuestionPhase.answer;

  int get _left => _question.moves - _used;

  void _pick(Tint tint) {
    if (!_isOpen || tint == _tiles.first) return;
    ref.read(feedbackProvider).tap();
    setState(() {
      _tiles = FloodQuestion.filled(_tiles, _question.side, tint);
      _used++;
    });
    if (FloodQuestion.isSolved(_tiles)) {
      widget.onAnswer(true);
    } else if (_left == 0) {
      widget.onAnswer(false);
    }
  }

  /// The board after the first [moves] of the shortest answer.
  List<Tint> _answered(int moves) => _question.answer
      .take(moves)
      .fold(
        _question.start,
        (tiles, tint) => FloodQuestion.filled(tiles, _question.side, tint),
      );

  @override
  Widget build(BuildContext context) {
    final isOver = widget.phase == QuestionPhase.feedback;
    final isSolved = FloodQuestion.isSolved(_tiles);
    return Column(
      spacing: 10,
      children: [
        _MovesLeft(_left),
        Expanded(
          child: PictureFrame(
            colour: PictureFrame.night,
            padding: const EdgeInsets.all(10),
            child: Center(
              child: Pop(
                trigger: isSolved ? isSolved : null,
                size: 0.05,
                child: isOver && !isSolved ? _replay() : _board(),
              ),
            ),
          ),
        ),
        widget.ask,
        SizedBox(
          height: 60,
          child: isOver && !isSolved ? _AnswerRow(_question.answer) : _keys(),
        ),
      ],
    );
  }

  Widget _keys() => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 10,
    children: [
      for (final tint in _question.tints)
        Flexible(
          child: _TintKey(
            tint,
            onTap: _isOpen && tint != _tiles.first ? () => _pick(tint) : null,
          ),
        ),
    ],
  );

  Widget _board() => AspectRatio(
    aspectRatio: 1,
    child: Semantics(
      container: true,
      label: _spokenBoard,
      child: LayoutBuilder(
        builder: (context, limits) => GestureDetector(
          excludeFromSemantics: true,
          onTapUp: (tap) {
            final cell = limits.biggest.shortestSide / _question.side;
            final column = tap.localPosition.dx ~/ cell;
            final row = tap.localPosition.dy ~/ cell;
            final place = row * _question.side + column;
            if (place >= 0 && place < _tiles.length) _pick(_tiles[place]);
          },
          child: FloodView(side: _question.side, tiles: _tiles),
        ),
      ),
    ),
  );

  /// The colours of each row.
  String get _spokenBoard {
    final side = _question.side;
    return [
      for (var row = 0; row < side; row++)
        [
          say('Row ${row + 1}', 'الصف ${row + 1}'),
          for (final tint in _tiles.skip(row * side).take(side))
            tint.title.toLowerCase(),
        ].join(comma),
    ].join('. ');
  }

  /// Plays the shortest answer from the start.
  Widget _replay() {
    final moves = _question.answer.length;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: moves.toDouble()),
      duration: lessMotionOf(context) ? Duration.zero : _answerMove * moves,
      builder: (context, move, _) => FloodView(
        side: _question.side,
        hasWave: false,
        tiles: _answered(move.floor().clamp(0, moves)),
      ),
    );
  }
}

/// The colours of the shortest answer in their order. Each one jumps when the
/// board above takes it.
class _AnswerRow extends StatelessWidget {
  const new(this.answer);

  final List<Tint> answer;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: [
      say('The colours in order', 'الألوان بالترتيب'),
      answer.map((tint) => tint.title.toLowerCase()).join(comma),
    ].join(': '),
    child: ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 6,
        children: [
          for (final (place, tint) in answer.indexed)
            Flexible(
              child: Entrance(
                delay: _answerMove * (place + 1),
                scaleFrom: 0.5,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 52),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: FittedBox(child: _TintTile(tint, size: 52)),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _MovesLeft extends StatelessWidget {
  const new(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 10,
        children: [
          Pop(
            trigger: count,
            size: 0.25,
            child: Text('$count', style: plainStyle(26, Palette.ink)),
          ),
          Text(
            say(count == 1 ? 'move left' : 'moves left', 'الحركات المتبقية'),
            style: text.bodyLarge!.copyWith(color: context.quietColour),
          ),
        ],
      ),
    );
  }
}

/// A key in one of the colours.
class _TintKey extends StatelessWidget {
  const new(this.tint, {required this.onTap});

  final Tint tint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: TapSpot(
      label: tint.title,
      onTap: onTap,
      child: Pressable(
        enabled: onTap != null,
        depth: 0.08,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 120),
          opacity: onTap == null ? 0.3 : 1,
          child: _TintTile(tint),
        ),
      ),
    ),
  );
}

/// A colour with its mark.
class _TintTile extends StatelessWidget {
  const new(this.tint, {this.size});

  final Tint tint;

  /// The length of a side, or null to fill the room.
  final double? size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: tint.colour,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Palette.ink, width: 2),
    ),
    child: ShapeIcon(tint.mark, size: 30, colour: Palette.ink),
  );
}
