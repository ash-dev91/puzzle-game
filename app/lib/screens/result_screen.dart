import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/brain_view.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/bar.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/page_body.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The brain of one day: four scores and the crown.
class ResultScreen extends ConsumerStatefulWidget {
  const new({required this.day, this.reveal = false, super.key});

  final Day day;

  /// Whether the areas light up one by one before the crown drops.
  final bool reveal;

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen>
    with SingleTickerProviderStateMixin {
  static const _perAreaMs = 520;
  static const _crownMs = 620;
  static final int _totalMs = Area.values.length * _perAreaMs + _crownMs;

  late final TestResult _result = ref
      .read(progressProvider)
      .results[widget.day]!;

  /// The weakest area lights up first, so the strongest comes last.
  late final List<Area> _order = [...Area.values]
    ..sort((a, b) => _result.scores[a]!.compareTo(_result.scores[b]!));

  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _totalMs),
  )..addListener(_soundAlong);

  int _soundsPlayed = 0;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.reveal && !lessMotionOf(context, ref)) {
      _reveal.forward();
    } else {
      _soundsPlayed = Area.values.length + 1;
      _reveal.value = 1;
      if (widget.reveal && _result.crown != null) {
        ref.read(feedbackProvider).crown();
      }
    }
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  /// How far area number [place] has lit up, from 0 to 1.
  double _lightAt(int place) => Curves.easeOut.transform(
    ((_reveal.value * _totalMs - place * _perAreaMs) / _perAreaMs).clamp(0, 1),
  );

  /// How far the crown has dropped, from 0 to 1.
  double get _crownDrop => Curves.easeInCubic.transform(
    ((_reveal.value * _totalMs - Area.values.length * _perAreaMs) / _crownMs)
        .clamp(0, 1),
  );

  /// Plays a rising note as each area lights up, and the crown as it lands.
  void _soundAlong() {
    final feedback = ref.read(feedbackProvider);
    while (_soundsPlayed < Area.values.length &&
        _reveal.value * _totalMs >= _soundsPlayed * _perAreaMs) {
      feedback.lightUp(_soundsPlayed++);
    }
    if (_soundsPlayed == Area.values.length && _reveal.value == 1) {
      _soundsPlayed++;
      if (_result.crown != null) feedback.crown();
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => _reveal.value = 1,
    child: AnimatedBuilder(
      animation: _reveal,
      builder: (context, _) => _page(context),
    ),
  );

  Widget _page(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final crown = _result.crown;
    final level = ref.watch(progressProvider.select((one) => one.level));
    final percents = {
      for (final area in Area.values) area: _result.scores[area]!.round(),
    };
    final shown = {
      for (final (place, area) in _order.indexed) area: _lightAt(place),
    };
    final isDone = _reveal.value == 1;
    return PageBody(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      children: [
        AnimatedOpacity(
          opacity: isDone ? 1 : 0,
          duration: const Duration(milliseconds: 250),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  crown == null
                      ? 'No crown today'
                      : 'You’re a ${crown.title} brain',
                  style: text.headlineLarge,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${_result.overall.round()}% overall, ${level.title} level',
                textAlign: TextAlign.center,
                style: text.bodyLarge!.copyWith(color: Palette.quietText),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        BrainView(
          light: {
            for (final area in Area.values)
              area:
                  shown[area]! *
                  (area == crown ? 1 : 0.3 + 0.6 * _result.scores[area]! / 100),
          },
          percents: {
            for (final area in Area.values)
              if (shown[area]! > 0) area: percents[area]!,
          },
          leader: isDone || _crownDrop > 0 ? crown : null,
          crownDrop: _crownDrop,
          lessMotion: lessMotionOf(context, ref),
          label: [
            for (final area in Area.values)
              '${area.title} ${percents[area]} percent',
            if (crown != null) 'the crown is on ${crown.title}',
          ].join(', '),
        ),
        const PageGap(),
        for (final area in _order.reversed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: _ScoreRow(
              area: area,
              percent: percents[area]!,
              shown: shown[area]!,
            ),
          ),
        const PageGap(),
        BigButton(label: 'Back to home', onPressed: () => context.go('/')),
      ],
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const new({required this.area, required this.percent, required this.shown});

  final Area area;
  final int percent;

  /// How much of the bar is drawn yet, from 0 to 1.
  final double shown;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                area.title,
                style: text.bodyMedium!.copyWith(fontWeight: FontWeight.w500),
              ),
            ),
            Opacity(
              opacity: shown,
              child: Text('$percent%', style: text.labelLarge),
            ),
          ],
        ),
        ExcludeSemantics(
          child: Bar(
            value: percent / 100 * shown,
            colour: area.colour,
            label: '',
          ),
        ),
      ],
    );
  }
}
