import 'dart:math';

import 'package:brain_crown/drawing/coach.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/puzzle/puzzle_header.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/direction.dart';
import 'package:brain_crown/widgets/long_page.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// The professor explains a game on a sheet of paper, with a moving example.
class LessonPage extends StatelessWidget {
  const new({
    required this.area,
    required this.title,
    required this.rule,
    required this.example,
    required this.onGo,
    required this.onQuit,
    this.note = '',
    this.choice,
    this.mostExampleHeight = 210,
    this.coachWidth = 200,
    super.key,
  });

  final Area area;
  final String title;
  final String rule;
  final Widget example;
  final double mostExampleHeight;

  /// A few words beside the professor, such as `5 questions`.
  final String note;

  /// What the player can set before the game, below the example.
  final Widget? choice;
  final double coachWidth;
  final VoidCallback onGo;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) =>
      WallTheme(child: Builder(builder: _page));

  Widget _page(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: Ground(
        child: Column(
          children: [
            ChalkBar(
              title: area.title,
              left: QuitButton(onQuit, tooltip: say('Back', 'رجوع')),
              right: RoundBadge.area(area),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, limits) => LongPage(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: maxContentWidth,
                        minHeight: limits.maxHeight,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
                            child: Entrance(
                              scaleFrom: 0.94,
                              child: _bubble(context, text),
                            ),
                          ),
                          _coach(context, text),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            MetalFooter(
              child: SizedBox(
                width: double.infinity,
                child: BigButton(label: say('Go', 'ابدأ'), onPressed: onGo),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bubble(BuildContext context, TextTheme text) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      PaperCard(
        cornerSize: 22,
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            OneLine(
              title,
              style: text.headlineLarge,
              alignment: Alignment.center,
            ),
            Text(
              rule,
              textAlign: TextAlign.center,
              style: text.bodyLarge!.copyWith(fontSize: 17),
            ),
            SizedBox(
              height: exampleHeight(context, most: mostExampleHeight),
              child: LeftToRight(child: example),
            ),
            ?choice,
          ],
        ),
      ),
      if (!CoachSpot.isTight(context))
        Padding(
          padding: EdgeInsetsDirectional.only(end: coachWidth * 0.6),
          child: Transform.translate(
            offset: const Offset(0, -1),
            child: const Mirrored(
              child: CustomPaint(size: Size(46, 30), painter: SpeechTail()),
            ),
          ),
        ),
    ],
  );

  /// The note and the professor. Without room for all of him, only the note
  /// stays.
  Widget _coach(BuildContext context, TextTheme text) {
    if (CoachSpot.isTight(context)) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
        child: Text(note, textAlign: TextAlign.center, style: text.titleMedium),
      );
    }
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 22, end: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 40),
              child: Text(note, style: text.titleMedium),
            ),
          ),
          SizedBox(width: coachWidth, child: const Coach()),
        ],
      ),
    );
  }
}

/// How high an example may be, so that the rule below it fits on a small phone
/// and with large text. Large text needs more lines, and each is higher.
double exampleHeight(BuildContext context, {required double most}) {
  final growth = max(1, MediaQuery.textScalerOf(context).scale(16) / 16);
  final bars = MediaQuery.viewPaddingOf(context).vertical;
  final screen = (MediaQuery.heightOf(context) - bars) / 780;
  return (most * screen / (growth * growth)).clamp(0.42 * most, most);
}
