import 'package:adhan/adhan.dart' show Coordinates, Qibla;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';
import 'package:sakina/features/prayer_times/prayer_times.dart';
import 'package:sakina/features/qibla/data/platform_compass_heading_service.dart';
import 'package:sakina/features/qibla/domain/compass_heading_service.dart';
import 'package:sakina/features/qibla/domain/heading.dart';

final compassHeadingServiceProvider = Provider<CompassHeadingService>(
  (ref) =>
      PlatformCompassHeadingService(ref.watch(adhanSchedulerServiceProvider)),
);

final class QiblaState {
  const QiblaState({
    required this.bearing,
    required this.placeName,
    required this.hasCompass,
  });

  /// Degrees clockwise from true north.
  final double bearing;
  final String? placeName;
  final bool hasCompass;
}

/// `null` until a city or GPS location is known.
final qiblaProvider = FutureProvider<QiblaState?>((ref) async {
  final location = await ref.watch(prayerLocationProvider.future);
  if (location == null) return null;
  return QiblaState(
    bearing: Qibla(Coordinates(location.latitude, location.longitude))
        .direction,
    placeName: location.label,
    hasCompass: await ref.watch(compassHeadingServiceProvider).isAvailable(),
  );
});

/// Live heading. Listened to only while the qibla screen is open, which is also
/// the only time the sensors run.
final compassReadingProvider = StreamProvider.autoDispose<CompassReading>((
  ref,
) async* {
  final location = await ref.watch(prayerLocationProvider.future);
  if (location == null) return;
  yield* ref
      .watch(compassHeadingServiceProvider)
      .readings(latitude: location.latitude, longitude: location.longitude);
});

final isFacingQiblaProvider =
    NotifierProvider.autoDispose<FacingQiblaController, bool>(
      FacingQiblaController.new,
    );

class FacingQiblaController extends Notifier<bool> {
  @override
  bool build() {
    ref.listen(compassReadingProvider, (_, reading) {
      final heading = reading.value?.heading;
      final bearing = ref.read(qiblaProvider).value?.bearing;
      state =
          heading != null &&
          bearing != null &&
          isFacing(heading, bearing, wasFacing: state);
    });
    return false;
  }
}
