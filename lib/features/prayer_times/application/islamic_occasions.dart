import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/core/utils/hijri_formatter.dart';
import 'package:sakina/features/prayer_times/application/prayer_settings_controller.dart';

/// Yearly days with their date in the Hijri calendar.
enum IslamicOccasion {
  newYear('رأس السنة الهجرية', 1, 1),
  ashura('يوم عاشوراء', 1, 10),
  mawlid('المولد النبوي', 3, 12),
  ramadan('رمضان المبارك', 9, 1),
  eidAlFitr('عيد الفطر', 10, 1),
  arafah('يوم عرفة', 12, 9),
  eidAlAdha('عيد الأضحى', 12, 10);

  const IslamicOccasion(this.labelAr, this.month, this.day);

  final String labelAr;
  final int month;
  final int day;
}

final class UpcomingOccasion {
  const UpcomingOccasion(this.occasion, this.date, this.daysLeft);

  final IslamicOccasion occasion;

  /// By the calendar and the user's correction. The real day follows the sighting
  /// of the moon.
  final DateTime date;

  /// 0 is today.
  final int daysLeft;
}

/// Every occasion once, the nearest first.
List<UpcomingOccasion> upcomingOccasions(
  DateTime today, {
  required int offsetDays,
}) {
  final upcoming = <UpcomingOccasion>[];
  // A Hijri year has at most 355 days. The correction can hide a day at the end
  // of a month, so look a little further.
  for (var daysLeft = 0; daysLeft < 390; daysLeft++) {
    final date = DateTime(today.year, today.month, today.day + daysLeft);
    final hijri = HijriFormatter.fromGregorian(date, offsetDays: offsetDays);
    for (final occasion in IslamicOccasion.values) {
      if (hijri.month == occasion.month &&
          hijri.day == occasion.day &&
          upcoming.every((other) => other.occasion != occasion)) {
        upcoming.add(UpcomingOccasion(occasion, date, daysLeft));
      }
    }
    if (upcoming.length == IslamicOccasion.values.length) break;
  }
  return upcoming;
}

final upcomingOccasionsProvider = Provider.autoDispose<List<UpcomingOccasion>>(
  (ref) => upcomingOccasions(
    ref.watch(todayProvider),
    offsetDays: ref.watch(
      prayerSettingsControllerProvider.select((s) => s.hijriOffsetDays),
    ),
  ),
);
