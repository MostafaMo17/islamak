import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/core/utils/hijri_formatter.dart';
import 'package:sakina/core/utils/time_formatter.dart';
import 'package:sakina/features/prayer_times/application/adhan_settings_controller.dart';
import 'package:sakina/features/prayer_times/application/prayer_settings_controller.dart';
import 'package:sakina/features/prayer_times/application/prayer_times_providers.dart';
import 'package:sakina/features/prayer_times/domain/prayer_calendar.dart';
import 'package:sakina/features/prayer_times/domain/prayer_settings.dart';

/// Every prayer of [days] days, from the beginning of today. The native side
/// skips what is over, but the home screen widget needs the date of today.
AdhanSchedulePayload buildAdhanSchedule({
  required PrayerCalendar calendar,
  required AdhanSettings settings,
  required int hijriOffsetDays,
  required DateTime now,
  int days = 14,
}) {
  final today = calendar.momentAt(now).localNow;
  final prayers = <ScheduledPrayer>[];
  for (var offset = 0; offset < days; offset++) {
    final day = DateTime.utc(today.year, today.month, today.day + offset);
    final times = calendar.timesOn(day);
    final dateLabel = HijriFormatter.format(day, offsetDays: hijriOffsetDays);
    for (final slot in PrayerSlot.values) {
      final time = times[slot];
      if (!slot.isPrayer) continue;
      prayers.add(
        ScheduledPrayer(
          slot: slot,
          time: time,
          timeLabel: TimeFormatter.time12h(time),
          dateLabel: dateLabel,
          adhanEnabled: settings.enabledSlots.contains(slot),
        ),
      );
    }
  }
  return AdhanSchedulePayload(
    prayers: prayers,
    city: calendar.location.label ?? '',
    muadhin: settings.muadhin,
    respectSilentMode: settings.respectSilentMode,
    preAdhanMinutes: settings.preAdhanEnabled ? settings.preAdhanMinutes : null,
  );
}

/// Keeps the Android alarms in step with every setting that matters. It also
/// renews them whenever the app opens, because they only reach two weeks ahead.
/// `App` keeps it alive.
final adhanScheduleSyncProvider = Provider<void>((ref) {
  final service = ref.watch(adhanSchedulerServiceProvider);
  final calendar = ref.watch(prayerCalendarProvider);
  final settings = ref.watch(adhanSettingsControllerProvider);
  final hijriOffsetDays = ref.watch(
    prayerSettingsControllerProvider.select((s) => s.hijriOffsetDays),
  );
  final now = ref.watch(clockProvider);

  final lifecycle = AppLifecycleListener(onShow: ref.invalidateSelf);
  // Tapping "+" ten times should schedule once.
  final timer = Timer(const Duration(milliseconds: 500), () {
    if (calendar.isLoading || calendar.hasError) return;
    final value = calendar.value;
    unawaited(
      value == null
          ? service.cancelSchedule()
          : service.scheduleAlarms(
              buildAdhanSchedule(
                calendar: value,
                settings: settings,
                hijriOffsetDays: hijriOffsetDays,
                now: now(),
              ),
            ),
    );
  });
  ref.onDispose(() {
    timer.cancel();
    lifecycle.dispose();
  });
});
