import 'package:sakina/features/qibla/domain/compass_service.dart';

/// Stands in until a sensor-backed implementation exists.
class UnavailableCompassService implements CompassService {
  const UnavailableCompassService();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Stream<CompassReading> readings() => const Stream.empty();
}
