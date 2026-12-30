import 'package:adhan/adhan.dart' as adhan;
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/features/prayer_times/domain/daily_prayer_times.dart';
import 'package:sakina/features/prayer_times/domain/prayer_settings.dart';
import 'package:sakina/features/prayer_times/domain/prayer_times_calculator.dart';
import 'package:timezone/data/latest_all.dart';
import 'package:timezone/timezone.dart' as tz;

class AdhanPrayerTimesCalculator implements PrayerTimesCalculator {
  const AdhanPrayerTimesCalculator();

  /// Parsed on first use, then kept. The full data set on purpose: the smaller
  /// `10y` one lacks zones such as Kuwait and loses daylight saving after 2030.
  static final tz.LocationDatabase _zones = () {
    initializeTimeZones();
    return tz.timeZoneDatabase;
  }();

  @override
  DateTime localTime(DateTime instant, PrayerLocation location) {
    final zone = location.timeZone;
    return zone == null
        ? instant.toLocal()
        : tz.TZDateTime.from(instant, _zones.get(zone));
  }

  @override
  DailyPrayerTimes calculate({
    required DateTime date,
    required PrayerLocation location,
    required PrayerSettings settings,
  }) {
    int minutes(PrayerSlot slot) => settings.adjustments[slot] ?? 0;

    final parameters = _method(settings.calcMethod).getParameters()
      ..madhab = switch (settings.madhab) {
        AsrMadhab.standard => adhan.Madhab.shafi,
        AsrMadhab.hanafi => adhan.Madhab.hanafi,
      }
      ..adjustments = adhan.PrayerAdjustments(
        fajr: minutes(PrayerSlot.fajr),
        sunrise: minutes(PrayerSlot.sunrise),
        dhuhr: minutes(PrayerSlot.dhuhr),
        asr: minutes(PrayerSlot.asr),
        maghrib: minutes(PrayerSlot.maghrib),
        isha: minutes(PrayerSlot.isha),
      );

    final times = adhan.PrayerTimes.utc(
      adhan.Coordinates(location.latitude, location.longitude),
      adhan.DateComponents.from(date),
      parameters,
    );
    return DailyPrayerTimes({
      PrayerSlot.fajr: localTime(times.fajr, location),
      PrayerSlot.sunrise: localTime(times.sunrise, location),
      PrayerSlot.dhuhr: localTime(times.dhuhr, location),
      PrayerSlot.asr: localTime(times.asr, location),
      PrayerSlot.maghrib: localTime(times.maghrib, location),
      PrayerSlot.isha: localTime(times.isha, location),
    });
  }

  static adhan.CalculationMethod _method(CalcMethod method) => switch (method) {
    CalcMethod.egyptian => adhan.CalculationMethod.egyptian,
    CalcMethod.ummAlQura => adhan.CalculationMethod.umm_al_qura,
    CalcMethod.muslimWorldLeague => adhan.CalculationMethod.muslim_world_league,
    CalcMethod.karachi => adhan.CalculationMethod.karachi,
    CalcMethod.dubai => adhan.CalculationMethod.dubai,
    CalcMethod.kuwait => adhan.CalculationMethod.kuwait,
    CalcMethod.qatar => adhan.CalculationMethod.qatar,
    CalcMethod.singapore => adhan.CalculationMethod.singapore,
    CalcMethod.turkey => adhan.CalculationMethod.turkey,
    CalcMethod.northAmerica => adhan.CalculationMethod.north_america,
    CalcMethod.moonsightingCommittee =>
      adhan.CalculationMethod.moon_sighting_committee,
  };
}
