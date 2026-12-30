import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/features/prayer_times/domain/daily_prayer_times.dart';
import 'package:sakina/features/prayer_times/domain/prayer_settings.dart';
import 'package:sakina/features/prayer_times/domain/prayer_times_calculator.dart';

/// Where one instant falls between the prayers.
final class PrayerMoment {
  const PrayerMoment({
    required this.localNow,
    required this.today,
    required this.next,
    required this.nextTime,
    required this.isNextToday,
  });

  /// The instant on the clock of the chosen place.
  final DateTime localNow;
  final DailyPrayerTimes today;
  final PrayerSlot next;
  final DateTime nextTime;

  /// `false` after Isha, when [next] is tomorrow's Fajr.
  final bool isNextToday;

  PrayerSlot? get current => today.currentPrayer(localNow);
  Duration get remaining => nextTime.difference(localNow);
}

/// Prayer times of one place under one set of settings, for any day. Screens
/// ask for the current moment on every tick, so midnight needs no handling.
final class PrayerCalendar {
  PrayerCalendar({
    required this.location,
    required this._settings,
    required this._calculator,
  });

  final PrayerLocation location;
  final PrayerSettings _settings;
  final PrayerTimesCalculator _calculator;

  final Map<DateTime, DailyPrayerTimes> _days = {};

  DailyPrayerTimes timesOn(DateTime day) {
    final key = DateTime.utc(day.year, day.month, day.day);
    if (_days.length > 7) _days.clear();
    return _days[key] ??= _calculator.calculate(
      date: key,
      location: location,
      settings: _settings,
    );
  }

  PrayerMoment momentAt(DateTime instant) {
    final now = _calculator.localTime(instant, location);
    final today = timesOn(now);
    final next = today.nextPrayer(now);
    final tomorrow = DateTime.utc(now.year, now.month, now.day + 1);
    return PrayerMoment(
      localNow: now,
      today: today,
      next: next ?? PrayerSlot.fajr,
      nextTime: next == null ? timesOn(tomorrow)[PrayerSlot.fajr] : today[next],
      isNextToday: next != null,
    );
  }
}
