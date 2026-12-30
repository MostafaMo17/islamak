import 'package:adhan/adhan.dart' show Coordinates, Qibla;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/features/prayer_times/prayer_times.dart';
import 'package:sakina/features/qibla/data/unavailable_compass_service.dart';
import 'package:sakina/features/qibla/domain/compass_service.dart';

final compassServiceProvider = Provider<CompassService>(
  (ref) => const UnavailableCompassService(),
);

final class QiblaState {
  const QiblaState({required this.bearing, required this.hasCompass});

  /// Degrees clockwise from true north, or `null` until a location is chosen.
  final double? bearing;
  final bool hasCompass;
}

final qiblaControllerProvider =
    AsyncNotifierProvider<QiblaController, QiblaState>(QiblaController.new);

class QiblaController extends AsyncNotifier<QiblaState> {
  @override
  Future<QiblaState> build() async {
    final compass = ref.watch(compassServiceProvider);
    final location = await ref.watch(prayerLocationProvider.future);
    return QiblaState(
      bearing: location == null
          ? null
          : Qibla(Coordinates(location.latitude, location.longitude)).direction,
      hasCompass: await compass.isAvailable(),
    );
  }
}

/// Live heading. Listened to only while the qibla screen is open.
final compassReadingProvider = StreamProvider.autoDispose<CompassReading>(
  (ref) => ref.watch(compassServiceProvider).readings(),
);
