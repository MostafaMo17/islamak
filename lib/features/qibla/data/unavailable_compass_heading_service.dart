import 'package:sakina/features/qibla/domain/compass_heading_service.dart';

/// Stands in until a sensor-backed implementation exists.
class UnavailableCompassHeadingService implements CompassHeadingService {
  const UnavailableCompassHeadingService();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Stream<CompassReading> readings() => const Stream.empty();
}
