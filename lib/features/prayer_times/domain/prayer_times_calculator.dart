import 'package:sakina/features/prayer_times/domain/daily_prayer_times.dart';
import 'package:sakina/features/prayer_times/domain/prayer_settings.dart';

abstract interface class PrayerTimesCalculator {
  /// Times for the calendar day of [date], with manual adjustments applied.
  DailyPrayerTimes calculate({
    required DateTime date,
    required PrayerLocation location,
    required PrayerSettings settings,
  });
}
