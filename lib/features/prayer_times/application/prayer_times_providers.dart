import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/features/prayer_times/application/prayer_settings_controller.dart';
import 'package:sakina/features/prayer_times/data/adhan_prayer_times_calculator.dart';
import 'package:sakina/features/prayer_times/data/drift_cities_repository.dart';
import 'package:sakina/features/prayer_times/domain/city.dart';
import 'package:sakina/features/prayer_times/domain/daily_prayer_times.dart';
import 'package:sakina/features/prayer_times/domain/prayer_settings.dart';
import 'package:sakina/features/prayer_times/domain/prayer_times_calculator.dart';

final prayerTimesCalculatorProvider = Provider<PrayerTimesCalculator>(
  (ref) => const AdhanPrayerTimesCalculator(),
);

final citiesRepositoryProvider = Provider<CitiesRepository>(
  (ref) => DriftCitiesRepository(ref.watch(appDatabaseProvider).citiesDao),
);

/// The chosen city, else the last GPS fix, else `null` (nothing chosen yet).
final prayerLocationProvider = FutureProvider<PrayerLocation?>((ref) async {
  final settings = ref.watch(prayerSettingsControllerProvider);
  final cityId = settings.cityId;
  if (cityId == null) return settings.gpsLocation;
  final city = await ref.watch(citiesRepositoryProvider).byId(cityId);
  return city?.location ?? settings.gpsLocation;
});

/// `null` until a location is chosen. Pass midnight of the wanted day, so the
/// same day always maps to the same cached entry.
final dailyPrayerTimesProvider = FutureProvider.autoDispose
    .family<DailyPrayerTimes?, DateTime>((ref, day) async {
      final settings = ref.watch(prayerSettingsControllerProvider);
      final calculator = ref.watch(prayerTimesCalculatorProvider);
      final location = await ref.watch(prayerLocationProvider.future);
      if (location == null) return null;
      return calculator.calculate(
        date: day,
        location: location,
        settings: settings,
      );
    });
