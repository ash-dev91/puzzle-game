import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/lamps_view.dart';
import 'package:brain_crown/flow/question_clock.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_crown/widgets/tap_spot.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Pieces of wire that turn with each tap.
class LampsBoard extends ConsumerStatefulWidget {
  const new({
    required this.question,
    required this.phase,
    required this.onAnswer,
    required this.ask,
    super.key,
  });

  final LampsQuestion question;
  final QuestionPhase phase;
  final ValueChanged<bool> onAnswer;

  /// What to do, or how it went.
  final Widget ask;

  @override
  ConsumerState<LampsBoard> createState() => _LampsBoardState();
}

class _LampsBoardState extends ConsumerState<LampsBoard> {
  late final List<int> _turns = List.filled(_question.start.length, 0);

  LampsQuestion get _question => widget.question;

  bool get _isOpen => widget.phase == QuestionPhase.answer;

  int _piece(int place) =>
      LampsQuestion.turned(_question.start[place], _turns[place]);

  List<int> get _pieces => [
    for (var place = 0; place < _turns.length; place++) _piece(place),
  ];

  void _tap(int place) {
    if (!_isOpen) return;
    ref.read(feedbackProvider).tap();
    setState(() => _turns[place]++);
    if (_question.isSolved(_pieces)) widget.onAnswer(true);
  }

  /// The turns that also bring every piece to its place in the answer.
  List<int> get _answerTurns => [
    for (var place = 0; place < _turns.length; place++)
      [0, 1, 2, 3]
          .map((more) => _turns[place] + more)
          .firstWhere(
            (turns) =>
                LampsQuestion.turned(_question.start[place], turns) ==
                _question.answer[place],
          ),
  ];

  @override
  Widget build(BuildContext context) {
    final isOver = widget.phase == QuestionPhase.feedback;
    final isSolved = _question.isSolved(_pieces);
    final lit = LampsQuestion.lit(
      _pieces,
      _question.columns,
      _question.battery,
    );
    return Column(
      spacing: 12,
      children: [
        Expanded(
          child: PictureFrame(
            colour: PictureFrame.night,
            padding: const EdgeInsets.all(8),
            child: Center(
              child: AspectRatio(
                aspectRatio: _question.columns / _question.rows,
                child: Stack(
                  children: [
                    Pop(
                      trigger: isSolved ? isSolved : null,
                      size: 0.05,
                      child: LampsView(
                        columns: _question.columns,
                        battery: _question.battery,
                        pieces: _question.start,
                        turns: isOver && !isSolved ? _answerTurns : [..._turns],
                      ),
                    ),
                    Column(
                      children: [
                        for (var row = 0; row < _question.rows; row++)
                          Expanded(
                            child: Row(
                              children: [
                                for (var i = 0; i < _question.columns; i++)
                                  Expanded(
                                    child: _spot(
                                      row * _question.columns + i,
                                      lit,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        widget.ask,
      ],
    );
  }

  Widget _spot(int place, Set<int> lit) {
    final piece = _piece(place);
    final sides = [
      say('top', 'أعلى'),
      say('right', 'يمين'),
      say('bottom', 'أسفل'),
      say('left', 'يسار'),
    ];
    return TapSpot(
      label: [
        say(
          'Row ${place ~/ _question.columns + 1}',
          'الصف ${place ~/ _question.columns + 1}',
        ),
        say(
          'column ${place % _question.columns + 1}',
          'العمود ${place % _question.columns + 1}',
        ),
        if (place == _question.battery)
          say('battery', 'بطارية')
        else ...[
          if (LampsQuestion.isEnd(piece))
            say('lamp', 'مصباح')
          else
            say('wire', 'سلك'),
          if (lit.contains(place)) say('lit', 'مضاء') else say('dark', 'مطفأ'),
        ],
        [
          say('open to the', 'مفتوح إلى'),
          [
            for (final (side, name) in sides.indexed)
              if (piece & 1 << side != 0) name,
          ].join(say(' and ', ' و')),
        ].join(' '),
      ].join(comma),
      onTap: _isOpen ? () => _tap(place) : null,
    );
  }
}
