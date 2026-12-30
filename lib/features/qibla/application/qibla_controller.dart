import 'package:adhan/adhan.dart' show Coordinates, Qibla;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/features/prayer_times/prayer_times.dart';
import 'package:sakina/features/qibla/data/unavailable_compass_heading_service.dart';
import 'package:sakina/features/qibla/domain/compass_heading_service.dart';

final compassHeadingServiceProvider = Provider<CompassHeadingService>(
  (ref) => const UnavailableCompassHeadingService(),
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
  final compass = ref.watch(compassHeadingServiceProvider);
  final location = await ref.watch(prayerLocationProvider.future);
  if (location == null) return null;
  return QiblaState(
    bearing: Qibla(Coordinates(location.latitude, location.longitude))
        .direction,
    placeName: location.label,
    hasCompass: await compass.isAvailable(),
  );
});

/// Live heading. Listened to only while the qibla screen is open.
final compassReadingProvider = StreamProvider.autoDispose<CompassReading>(
  (ref) => ref.watch(compassHeadingServiceProvider).readings(),
);
