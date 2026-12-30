import 'package:adhan/adhan.dart' as adhan;
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/features/prayer_times/domain/daily_prayer_times.dart';
import 'package:sakina/features/prayer_times/domain/prayer_settings.dart';
import 'package:sakina/features/prayer_times/domain/prayer_times_calculator.dart';

class AdhanPrayerTimesCalculator implements PrayerTimesCalculator {
  const AdhanPrayerTimesCalculator();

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

    final times = adhan.PrayerTimes(
      adhan.Coordinates(location.latitude, location.longitude),
      adhan.DateComponents.from(date),
      parameters,
    );
    return DailyPrayerTimes({
      PrayerSlot.fajr: times.fajr,
      PrayerSlot.sunrise: times.sunrise,
      PrayerSlot.dhuhr: times.dhuhr,
      PrayerSlot.asr: times.asr,
      PrayerSlot.maghrib: times.maghrib,
      PrayerSlot.isha: times.isha,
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
