import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';

final locationServiceProvider = Provider<LocationService>(
  (ref) => PlatformLocationService(ref.watch(adhanSchedulerServiceProvider)),
);

/// Features ask for a location here, so they do not depend on the fact that
/// the adhan channel happens to provide it.
abstract interface class LocationService {
  Future<Result<DeviceLocation>> getCurrentLocation();
  Future<Result<void>> openLocationSettings();
}

class PlatformLocationService implements LocationService {
  const PlatformLocationService(this._platform);

  final AdhanSchedulerService _platform;

  @override
  Future<Result<DeviceLocation>> getCurrentLocation() =>
      _platform.getCurrentLocation();

  @override
  Future<Result<void>> openLocationSettings() =>
      _platform.openLocationSettings();
}
