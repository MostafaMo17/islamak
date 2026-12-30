import 'package:flutter/services.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';
import 'package:sakina/features/qibla/domain/compass_heading_service.dart';
import 'package:sakina/features/qibla/domain/heading.dart';

/// Reads `CompassStreamHandler.kt`, which only runs its sensors while somebody
/// listens and the app is in front.
class PlatformCompassHeadingService implements CompassHeadingService {
  const PlatformCompassHeadingService(this._platform);

  static const EventChannel _channel = EventChannel(
    AppConstants.compassChannel,
  );

  final AdhanSchedulerService _platform;

  @override
  Future<bool> isAvailable() async =>
      (await _platform.hasCompass()).valueOrNull ?? false;

  @override
  Stream<CompassReading> readings({
    required double latitude,
    required double longitude,
  }) {
    final smoother = HeadingSmoother();
    return _channel
        .receiveBroadcastStream({'latitude': latitude, 'longitude': longitude})
        .map((event) {
          final reading = (event! as Map<Object?, Object?>)
              .cast<String, Object?>();
          return CompassReading(
            heading: smoother.add((reading['heading']! as num).toDouble()),
            // 0 is unreliable and 1 is low, out of 3.
            needsCalibration: (reading['accuracy']! as int) < 2,
          );
        });
  }
}
