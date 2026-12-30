import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/database/seed/content_dataset.dart';
import 'package:sakina/core/database/seed/content_seeder.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';
import 'package:sakina/core/services/location_service.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/prayer_times/application/prayer_settings_controller.dart';
import 'package:sakina/features/prayer_times/application/prayer_times_providers.dart';
import 'package:sakina/features/prayer_times/domain/nearest_city.dart';
import 'package:sakina/features/prayer_times/domain/prayer_settings.dart';

/// Whether a search runs, and what went wrong with the last one.
typedef GpsSearch = ({bool isSearching, AppFailure? failure});

final gpsLocationControllerProvider =
    NotifierProvider.autoDispose<GpsLocationController, GpsSearch>(
      GpsLocationController.new,
    );

class GpsLocationController extends Notifier<GpsSearch> {
  /// Up to here the place is named after the city.
  static const double _sameCityKm = 60;

  @override
  GpsSearch build() => (isSearching: false, failure: null);

  /// Finds and saves the current position. Returns whether that worked.
  Future<bool> detect() async {
    if (state.isSearching) return false;
    state = (isSearching: true, failure: null);
    final result = await ref.read(locationServiceProvider).getCurrentLocation();
    if (!ref.mounted) return false;
    switch (result) {
      case Err(:final failure):
        state = (isSearching: false, failure: failure);
        return false;
      case Ok(value: final location):
        await _save(location);
        if (ref.mounted) state = (isSearching: false, failure: null);
        return true;
    }
  }

  Future<void> openLocationSettings() =>
      ref.read(locationServiceProvider).openLocationSettings();

  Future<void> _save(DeviceLocation location) async {
    // Read before the wait: this controller may be gone afterwards.
    final settings = ref.read(prayerSettingsControllerProvider.notifier);
    final repository = ref.read(citiesRepositoryProvider);
    await ref.read(contentReadyProvider(ContentDataset.cities).future);
    final cities = await repository.search('');
    final nearest = nearestCity(cities, location.latitude, location.longitude);
    final isInCity = nearest != null && nearest.distanceKm <= _sameCityKm;
    final countryCode =
        location.countryCode ??
        (isInCity ? nearest.city.location.countryCode : null);
    await settings.useGpsLocation(
      PrayerLocation(
        latitude: location.latitude,
        longitude: location.longitude,
        countryCode: countryCode,
        label: isInCity ? nearest.city.nameAr : _coordinates(location),
      ),
      // The method follows the country, like with a chosen city.
      calcMethod:
          nearest != null &&
              (isInCity || nearest.city.location.countryCode == countryCode)
          ? nearest.city.defaultCalcMethod
          : null,
    );
  }

  static String _coordinates(DeviceLocation location) =>
      'موقعك (${location.latitude.toStringAsFixed(2)}، '
              '${location.longitude.toStringAsFixed(2)})'
          .toArabicDigits();
}
