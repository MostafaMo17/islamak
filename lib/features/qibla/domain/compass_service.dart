final class CompassReading {
  const CompassReading({required this.heading, required this.needsCalibration});

  /// Degrees clockwise from true north, 0 to 360.
  final double heading;
  final bool needsCalibration;
}

/// Device compass. Implemented in Phase 2A on top of the platform sensors.
abstract interface class CompassService {
  /// `false` on phones without a magnetometer: show the bearing as text only.
  Future<bool> isAvailable();

  Stream<CompassReading> readings();
}
