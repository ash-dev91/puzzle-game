import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/candy_view.dart';
import 'package:brain_crown/flow/question_clock.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_crown/widgets/tap_spot.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Jars with candies. A tap picks up the top candies of a jar, and a tap on
/// another jar puts them there.
class CandyBoard extends ConsumerStatefulWidget {
  const new({
    required this.question,
    required this.phase,
    required this.onAnswer,
    required this.ask,
    super.key,
  });

  final CandyQuestion question;
  final QuestionPhase phase;
  final ValueChanged<bool> onAnswer;

  /// What to do, or how it went.
  final Widget ask;

  @override
  ConsumerState<CandyBoard> createState() => _CandyBoardState();
}

class _CandyBoardState extends ConsumerState<CandyBoard> {
  /// The colour of each candy, jar by jar.
  late final List<Tint> _tints = [for (final jar in _question.start) ...jar];
  late List<List<int>> _jars = _start;
  int? _selected;

  /// The jars before each move.
  final List<List<List<int>>> _before = [];

  CandyQuestion get _question => widget.question;

  bool get _isOpen => widget.phase == QuestionPhase.answer;

  /// The candies at first, as places in [_tints].
  List<List<int>> get _start {
    var next = 0;
    return [
      for (final jar in _question.start) [for (final _ in jar) next++],
    ];
  }

  /// The candies in their own jars.
  List<List<int>> get _sorted {
    final byTint = {
      for (final tint in _tints)
        tint: [
          for (var one = 0; one < _tints.length; one++)
            if (_tints[one] == tint) one,
        ],
    }.values.toList();
    return [
      for (var jar = 0; jar < _jars.length; jar++)
        if (jar < byTint.length) byTint[jar] else const [],
    ];
  }

  List<List<Tint>> get _colours => [
    for (final jar in _jars) [for (final one in jar) _tints[one]],
  ];

  int _moveCount(int from, int to) => _question.moveCount(_colours, from, to);

  /// Whether no candy can go anywhere.
  bool get _isStuck => [
    for (var from = 0; from < _jars.length; from++)
      for (var to = 0; to < _jars.length; to++) _moveCount(from, to),
  ].every((count) => count == 0);

  void _tap(int jar) {
    if (!_isOpen) return;
    final from = _selected;
    final count = from == null ? 0 : _moveCount(from, jar);
    if (from == null || count == 0) {
      final canSelect = jar != from && _jars[jar].isNotEmpty;
      if (from == null && !canSelect) return;
      ref.read(feedbackProvider).tap();
      return setState(() => _selected = canSelect ? jar : null);
    }
    ref.read(feedbackProvider).tap();
    final left = _jars[from].length - count;
    setState(() {
      _before.add(_jars);
      _jars = [..._jars]
        ..[jar] = [..._jars[jar], ..._jars[from].sublist(left)]
        ..[from] = _jars[from].sublist(0, left);
      _selected = null;
    });
    if (_question.isSolved(_colours)) widget.onAnswer(true);
  }

  void _undo() => _goBack(() => _jars = _before.removeLast());

  void _startOver() => _goBack(() {
    _jars = _before.first;
    _before.clear();
  });

  void _goBack(VoidCallback change) {
    if (!_isOpen || _before.isEmpty) return;
    setState(() {
      change();
      _selected = null;
    });
  }

  /// The candies at the top of the chosen jar that share a colour.
  Set<int> get _lifted {
    final selected = _selected;
    if (selected == null) return const {};
    final jar = _jars[selected];
    return jar.reversed
        .takeWhile((one) => _tints[one] == _tints[jar.last])
        .toSet();
  }

  @override
  Widget build(BuildContext context) {
    final isOver = widget.phase == QuestionPhase.feedback;
    final isSolved = _question.isSolved(_colours);
    final isStuck = _isOpen && _isStuck;
    return Column(
      spacing: 10,
      children: [
        Expanded(
          child: PictureFrame(
            colour: PictureFrame.night,
            padding: const EdgeInsets.all(10),
            child: Center(
              child: CandyView(
                height: _question.height,
                tints: _tints,
                jars: isOver && !isSolved ? _sorted : _jars,
                lifted: isOver ? const {} : _lifted,
                jarBuilder: (jar) => TapSpot(
                  label: _spokenJar(jar),
                  onTap: _isOpen ? () => _tap(jar) : null,
                ),
              ),
            ),
          ),
        ),
        widget.ask,
        AnimatedOpacity(
          opacity: isOver
              ? 0
              : _before.isEmpty
              ? 0.5
              : 1,
          duration: const Duration(milliseconds: 160),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: isStuck
                    ? BigButton(
                        label: say('Undo', 'تراجع'),
                        minHeight: 56,
                        colour: Palette.logic,
                        onPressed: _undo,
                      )
                    : BigButton.quiet(
                        label: say('Undo', 'تراجع'),
                        onPressed: _undo,
                      ),
              ),
              Expanded(
                child: BigButton.quiet(
                  label: say('Start over', 'ابدأ من جديد'),
                  onPressed: _startOver,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _spokenJar(int jar) {
    final colours = [
      for (final one in _jars[jar].reversed) _tints[one].title.toLowerCase(),
    ];
    return [
      say('Jar ${jar + 1}', 'الجرة ${jar + 1}'),
      if (jar == _selected) say('chosen', 'مختارة'),
      if (colours.isEmpty)
        say('empty', 'فارغة')
      else
        say(
          'from the top: ${colours.join(comma)}',
          'من الأعلى: ${colours.join(comma)}',
        ),
    ].join(comma);
  }
}
