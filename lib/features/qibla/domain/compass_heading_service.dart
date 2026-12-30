final class CompassReading {
  const CompassReading({required this.heading, required this.needsCalibration});

  /// Where the top of the phone points, in degrees clockwise from **true**
  /// north.
  final double heading;
  final bool needsCalibration;
}

/// The device compass.
abstract interface class CompassHeadingService {
  /// `false` on phones without a magnetometer.
  Future<bool> isAvailable();

  /// Smoothed readings. The place corrects magnetic north to true north.
  Stream<CompassReading> readings({
    required double latitude,
    required double longitude,
  });
}
