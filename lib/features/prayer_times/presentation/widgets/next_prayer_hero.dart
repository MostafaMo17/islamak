import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/utils/hijri_formatter.dart';
import 'package:sakina/core/utils/time_formatter.dart';
import 'package:sakina/features/prayer_times/application/prayer_settings_controller.dart';
import 'package:sakina/features/prayer_times/application/prayer_times_providers.dart';
import 'package:sakina/features/prayer_times/domain/prayer_calendar.dart';
import 'package:sakina/features/prayer_times/presentation/widgets/city_picker_sheet.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/lapis_card.dart';
import 'package:sakina/shared/widgets/ticking_builder.dart';

/// Hijri date, city, next prayer and a live countdown to it, on the lapis card.
/// Asks for a city while none is chosen.
class NextPrayerHero extends ConsumerWidget {
  const NextPrayerHero({this.onTap, super.key});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(prayerCalendarProvider);
    final calendar = async.value;
    if (calendar == null && async.hasError) {
      return LapisCard(
        child: Center(
          child: AppStateView(
            icon: Icons.error_outline,
            title: 'تعذّر حساب المواقيت',
            actionLabel: 'إعادة المحاولة',
            onAction: () => ref.invalidate(prayerLocationProvider),
          ),
        ),
      );
    }
    return LapisCard(
      onTap: calendar == null ? null : onTap,
      child: TickingBuilder(
        every: const Duration(seconds: 1),
        builder: (context, now) {
          final moment = calendar?.momentAt(now);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Next to each other, or below each other with large text.
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: AppSpacing.md,
                children: [
                  _HijriDate(moment?.localNow ?? now),
                  if (calendar?.location.label case final city?) _City(city),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (moment != null)
                _Countdown(moment)
              // Say nothing while loading: a city may well be chosen.
              else if (async.hasValue)
                const _ChooseCity(),
            ],
          );
        },
      ),
    );
  }
}

class _HijriDate extends ConsumerWidget {
  const _HijriDate(this.date);

  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offset = ref.watch(
      prayerSettingsControllerProvider.select((s) => s.hijriOffsetDays),
    );
    return Text(
      HijriFormatter.format(date, offsetDays: offset),
      style: Theme.of(context).textTheme.bodySmall,
    );
  }
}

class _City extends StatelessWidget {
  const _City(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.location_on_outlined,
          size: 15,
          color: theme.colorScheme.secondary,
        ),
        const SizedBox(width: AppSpacing.xs),
        Flexible(child: Text(name, style: theme.textTheme.bodySmall)),
      ],
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown(this.moment);

  final PrayerMoment moment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final time = TimeFormatter.time12h(moment.nextTime);
    return Column(
      children: [
        Text(
          'صلاة ${moment.next.labelAr}',
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            TimeFormatter.countdown(moment.remaining),
            style: AppTypography.countdown(context)
                .copyWith(fontSize: 44, color: scheme.secondary),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          moment.isNextToday ? time : 'غدًا $time',
          style: AppTypography.tabular(theme.textTheme.titleMedium!),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ChooseCity extends StatelessWidget {
  const _ChooseCity();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'اختر مدينتك لعرض المواقيت',
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton(
          onPressed: () => showCityPicker(context),
          child: const Text('اختيار المدينة'),
        ),
      ],
    );
  }
}
