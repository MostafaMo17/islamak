import 'package:sakina/features/prayer_times/domain/daily_prayer_times.dart';
import 'package:sakina/features/prayer_times/domain/prayer_settings.dart';

abstract interface class PrayerTimesCalculator {
  /// [instant] as the clock at [location] shows it.
  DateTime localTime(DateTime instant, PrayerLocation location);

  /// Times for the calendar day of [date], with manual adjustments applied, on
  /// the clock at [location].
  DailyPrayerTimes calculate({
    required DateTime date,
    required PrayerLocation location,
    required PrayerSettings settings,
  });
}
