/// Difference between two directions, from 0 to 180 degrees.
double angleBetween(double a, double b) {
  final difference = (a - b).abs() % 360;
  return difference > 180 ? 360 - difference : difference;
}

/// Whether the phone points at the qibla. Lets go a little later than it takes
/// hold, so a trembling hand does not switch it on and off.
bool isFacing(double heading, double bearing, {required bool wasFacing}) =>
    angleBetween(heading, bearing) <= (wasFacing ? 5 : 3);

/// Calms a restless compass. Works on the circle: between 359° and 1° lies 0°.
class HeadingSmoother {
  /// Share of every new value. 1 would not smooth at all.
  static const double _weight = 0.25;

  double? _heading;

  /// The smoothed heading, from 0 up to 360.
  double add(double heading) {
    final previous = _heading;
    if (previous == null) return _heading = heading % 360;
    var change = (heading - previous) % 360;
    if (change > 180) change -= 360;
    return _heading = (previous + change * _weight) % 360;
  }
}
