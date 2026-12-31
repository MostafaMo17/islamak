import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/core/utils/hijri_formatter.dart';
import 'package:sakina/features/prayer_times/application/islamic_occasions.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/icon_medallion.dart';
import 'package:sakina/shared/widgets/section_header.dart';

const _note = 'تواريخ تقديرية، وتثبت وفق الرؤية الشرعية.';

String _daysLeft(int days) => switch (days) {
  0 => 'اليوم',
  1 => 'غدًا',
  2 => 'بعد يومين',
  <= 10 => 'بعد $days أيام',
  _ => 'بعد $days يومًا',
}.toArabicDigits();

/// The next three occasions, for the prayer times screen.
class OccasionsCard extends ConsumerWidget {
  const OccasionsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final occasions = ref.watch(upcomingOccasionsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        const SectionHeader('مناسبات قادمة'),
        CalmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md - AppSpacing.xs,
            children: [
              for (final upcoming in occasions.take(3))
                Row(
                  spacing: AppSpacing.md,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            upcoming.occasion.labelAr,
                            style: text.titleSmall,
                          ),
                          Text(_dateOf(upcoming), style: text.bodySmall),
                        ],
                      ),
                    ),
                    Text(
                      _daysLeft(upcoming.daysLeft),
                      style: text.titleSmall!.copyWith(
                        color: Theme.of(context).colorScheme.tertiary,
                      ),
                    ),
                  ],
                ),
              Text(_note, style: text.labelSmall),
            ],
          ),
        ),
      ],
    );
  }

  static String _dateOf(UpcomingOccasion upcoming) {
    final date = upcoming.date;
    return '${HijriFormatter.weekday(date)}، '
            '${date.day}/${date.month}/${date.year} م'
        .toArabicDigits();
  }
}

/// One quiet card on the home screen during the last month before an occasion.
class NextOccasionCard extends ConsumerWidget {
  const NextOccasionCard({super.key});

  static bool isNeeded(WidgetRef ref) =>
      (ref.watch(upcomingOccasionsProvider).firstOrNull?.daysLeft ?? 99) <= 30;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final upcoming = ref.watch(upcomingOccasionsProvider).first;
    return CalmCard(
      child: Row(
        children: [
          const IconMedallion(Icons.event_outlined),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${upcoming.occasion.labelAr} ${_daysLeft(upcoming.daysLeft)}',
                  style: text.titleMedium,
                ),
                Text(_note, style: text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
