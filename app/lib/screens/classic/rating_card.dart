import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/classic/rating_chart.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/simple_page.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The brain rating, how it grew, and what the next step opens.
class RatingCard extends ConsumerWidget {
  const new({this.day, this.isShort = false, super.key});

  /// Shows the rating as it was after this day. Null for now.
  final Day? day;

  /// Leaves out what the next step opens.
  final bool isShort;

  static String get _howItGrows => say(
    'Every finished day moves it a part of the way to the average of that '
        'day. It never drops.',
    'كل يوم تكمله يقرّبه من متوسط ذلك اليوم. ولا ينخفض أبدًا.',
  );

  /// How many days the line shows at most.
  static const _mostDays = 30;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final quiet = text.bodySmall!.copyWith(color: Palette.quietText);
    final classic = ref.watch(progressProvider.select((one) => one.classic));
    final today = ref.read(progressProvider.notifier).today;
    final day = this.day ?? today;
    final ratings = {
      for (final MapEntry(key: one, value: rating) in classic.ratings.entries)
        if (!(one > day)) one: rating,
    };
    // Part of a point doesn't open anything, so it isn't shown.
    final now = (ratings.values.lastOrNull ?? 0).floor();
    final before = classic.ratingBefore(day).floor();
    final next = Exercise.steps.where((one) => now < one).firstOrNull;
    final news = [
      if (ratings.containsKey(day))
        if (now == before)
          say('No change', 'بلا تغيير')
        else
          say(
            '+${now - before} ${day == today ? 'today' : 'that day'}',
            '${leftToRight('+${now - before}')} '
                '${day == today ? 'اليوم' : 'ذلك اليوم'}',
          ),
    ].join();
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(say('Brain rating', 'تقييم العقل'), style: quiet),
        Text('$now', style: plainStyle(32, Palette.text)),
        if (news.isNotEmpty) Text(news, style: quiet),
      ],
    );
    // It starts at 0 before the first day.
    final line = [0.0, ...ratings.values];
    final chart = SizedBox(
      height: 84,
      child: RatingChart(
        ratings: line.sublist(
          line.length > _mostDays ? line.length - _mostDays : 0,
        ),
        steps: Exercise.steps,
      ),
    );
    final isLarge = MediaQuery.textScalerOf(context).scale(16) > 16 * 1.4;
    return MergeSemantics(
      child: InfoCard(
        padding: EdgeInsets.all(isShort ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            if (ratings.isEmpty)
              words
            else if (isLarge) ...[
              words,
              chart,
            ] else
              Row(
                spacing: 18,
                children: [
                  words,
                  Expanded(child: chart),
                ],
              ),
            if (!isShort)
              Text(
                [
                  _howItGrows,
                  if (next == null)
                    say(
                      'All exercises are open. Higher levels still lift it.',
                      'كل التمارين مفتوحة. المستويات الأعلى ما زالت ترفعه.',
                    )
                  else
                    say(
                      'Four new exercises open at $next.',
                      'تُفتح أربعة تمارين جديدة عند $next.',
                    ),
                ].join('\n'),
                style: quiet,
              ),
          ],
        ),
      ),
    );
  }
}
