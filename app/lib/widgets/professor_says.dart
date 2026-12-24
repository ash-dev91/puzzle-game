import 'package:brain_crown/drawing/coach.dart';
import 'package:brain_crown/widgets/direction.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:material_ui/material_ui.dart';

/// Words on paper that the professor says. With large text or on a short screen
/// he leaves his room to the words.
class ProfessorSays extends StatelessWidget {
  const new({required this.child, this.mood = Mood.calm, super.key});

  final Widget child;
  final Mood mood;

  @override
  Widget build(BuildContext context) {
    final card = PaperCard(
      cornerSize: 14,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: child,
    );
    if (CoachSpot.isTight(context)) return card;
    return Row(
      children: [
        Expanded(child: card),
        const Mirrored(
          child: CustomPaint(
            size: Size(22, 24),
            painter: SpeechTail(isSideways: true),
          ),
        ),
        SizedBox(width: 112, child: Coach(mood: mood)),
      ],
    );
  }
}
