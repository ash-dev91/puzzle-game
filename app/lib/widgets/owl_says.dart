import 'package:brain_crown/drawing/coach.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:material_ui/material_ui.dart';

/// Words on paper that the owl says. With large text or on a short screen the
/// owl leaves its room to the words.
class OwlSays extends StatelessWidget {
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
        const CustomPaint(
          size: Size(22, 24),
          painter: SpeechTail(isSideways: true),
        ),
        SizedBox(width: 112, child: Coach(mood: mood)),
      ],
    );
  }
}
