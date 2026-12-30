import 'package:sakina/core/constants/app_enums.dart';

final class DailyPrayerTimes {
  const DailyPrayerTimes(this._times);

  /// Local device times, one for every slot.
  final Map<PrayerSlot, DateTime> _times;

  DateTime operator [](PrayerSlot slot) => _times[slot]!;

  /// The first prayer after [now], or `null` once Isha has started.
  PrayerSlot? nextPrayer(DateTime now) {
    for (final slot in PrayerSlot.values) {
      if (slot.isPrayer && this[slot].isAfter(now)) return slot;
    }
    return null;
  }
}
