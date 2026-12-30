final class CompassReading {
  const CompassReading({required this.heading, required this.needsCalibration});

  /// Where the top of the phone points, in degrees clockwise from **true**
  /// north. Sensors measure from magnetic north, so implementations have to add
  /// the local declination.
  final double heading;
  final bool needsCalibration;
}

/// The device compass. Phase 2A implements it on top of the platform sensors.
abstract interface class CompassHeadingService {
  /// `false` on phones without a magnetometer.
  Future<bool> isAvailable();

  Stream<CompassReading> readings();
}
