import 'package:sakina/core/constants/app_enums.dart';

final class DailyPrayerTimes {
  const DailyPrayerTimes(this._times);

  /// Times on the clock of the chosen place, one for every slot.
  final Map<PrayerSlot, DateTime> _times;

  DateTime operator [](PrayerSlot slot) => _times[slot]!;

  /// The first prayer after [now], or `null` once Isha has started.
  PrayerSlot? nextPrayer(DateTime now) {
    for (final slot in PrayerSlot.values) {
      if (slot.isPrayer && this[slot].isAfter(now)) return slot;
    }
    return null;
  }

  /// The prayer whose time it is, or `null` before Fajr and from sunrise to
  /// Dhuhr.
  PrayerSlot? currentPrayer(DateTime now) {
    final started = PrayerSlot.values.where((slot) => !this[slot].isAfter(now));
    final latest = started.lastOrNull;
    return latest != null && latest.isPrayer ? latest : null;
  }
}
