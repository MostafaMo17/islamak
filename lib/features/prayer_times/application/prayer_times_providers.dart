import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_dataset.dart';
import 'package:sakina/core/database/seed/content_seeder.dart';
import 'package:sakina/features/prayer_times/application/prayer_settings_controller.dart';
import 'package:sakina/features/prayer_times/data/adhan_prayer_times_calculator.dart';
import 'package:sakina/features/prayer_times/data/drift_cities_repository.dart';
import 'package:sakina/features/prayer_times/domain/city.dart';
import 'package:sakina/features/prayer_times/domain/prayer_calendar.dart';
import 'package:sakina/features/prayer_times/domain/prayer_settings.dart';
import 'package:sakina/features/prayer_times/domain/prayer_times_calculator.dart';

final prayerTimesCalculatorProvider = Provider<PrayerTimesCalculator>(
  (ref) => const AdhanPrayerTimesCalculator(),
);

final citiesRepositoryProvider = Provider<CitiesRepository>(
  (ref) => DriftCitiesRepository(ref.watch(appDatabaseProvider).citiesDao),
);

/// Imports the bundled city list the first time a city is needed.
final _citiesReadyProvider = FutureProvider<void>(
  (ref) => ref.watch(contentSeederProvider).seed(ContentDataset.cities),
);

final citySearchProvider = FutureProvider.autoDispose
    .family<List<City>, String>((ref, query) async {
      final repository = ref.watch(citiesRepositoryProvider);
      await ref.watch(_citiesReadyProvider.future);
      return repository.search(query);
    });

/// The chosen city, else the last GPS fix, else `null` (nothing chosen yet).
final prayerLocationProvider = FutureProvider<PrayerLocation?>((ref) async {
  final (cityId, gpsLocation) = ref.watch(
    prayerSettingsControllerProvider.select((s) => (s.cityId, s.gpsLocation)),
  );
  if (cityId == null) return gpsLocation;
  final repository = ref.watch(citiesRepositoryProvider);
  await ref.watch(_citiesReadyProvider.future);
  return (await repository.byId(cityId))?.location ?? gpsLocation;
});

/// `null` until a location is chosen.
final prayerCalendarProvider = FutureProvider<PrayerCalendar?>((ref) async {
  final settings = ref.watch(prayerSettingsControllerProvider);
  final calculator = ref.watch(prayerTimesCalculatorProvider);
  final location = await ref.watch(prayerLocationProvider.future);
  if (location == null) return null;
  return PrayerCalendar(
    location: location,
    settings: settings,
    calculator: calculator,
  );
});
