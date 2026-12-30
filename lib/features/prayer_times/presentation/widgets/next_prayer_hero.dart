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
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/ticking_builder.dart';

/// Hijri date, city, next prayer and a live countdown to it. Asks for a city
/// while none is chosen.
class NextPrayerHero extends ConsumerWidget {
  const NextPrayerHero({this.onTap, super.key});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(prayerCalendarProvider);
    final calendar = async.value;
    if (calendar == null && async.hasError) {
      return CalmCard(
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
    return CalmCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      onTap: calendar == null ? null : onTap,
      child: TickingBuilder(
        every: const Duration(seconds: 1),
        builder: (context, now) {
          final moment = calendar?.momentAt(now);
          return Column(
            children: [
              _HijriDate(moment?.localNow ?? now),
              const SizedBox(height: AppSpacing.sm),
              if (moment != null)
                _Countdown(moment: moment, city: calendar!.location.label)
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
      textAlign: TextAlign.center,
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.moment, required this.city});

  final PrayerMoment moment;
  final String? city;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final city = this.city;
    final time = TimeFormatter.time12h(moment.nextTime);
    return Column(
      children: [
        Text(
          'صلاة ${moment.next.labelAr}',
          style: theme.textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            TimeFormatter.countdown(moment.remaining),
            style: AppTypography.countdown(context)
                .copyWith(color: theme.colorScheme.primary),
          ),
        ),
        Text(
          moment.isNextToday ? time : 'غدًا $time',
          style: AppTypography.tabular(theme.textTheme.bodyMedium!),
          textAlign: TextAlign.center,
        ),
        if (city != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.location_on_outlined, size: 16, color: muted),
              const SizedBox(width: AppSpacing.xs),
              Flexible(child: Text(city, style: theme.textTheme.bodySmall)),
            ],
          ),
        ],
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
