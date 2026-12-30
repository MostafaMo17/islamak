import 'package:sakina/core/constants/app_enums.dart';

final class PrayerLocation {
  const PrayerLocation({
    required this.latitude,
    required this.longitude,
    this.countryCode,
    this.label,
  });

  final double latitude;
  final double longitude;
  final String? countryCode;
  final String? label;
}

final class PrayerSettings {
  const PrayerSettings({
    required this.calcMethod,
    required this.madhab,
    required this.hijriOffsetDays,
    required this.adjustments,
    this.cityId,
    this.gpsLocation,
  });

  final CalcMethod calcMethod;
  final AsrMadhab madhab;
  final int hijriOffsetDays;

  /// Manual correction in minutes, for every slot.
  final Map<PrayerSlot, int> adjustments;

  /// A chosen city wins over [gpsLocation].
  final int? cityId;
  final PrayerLocation? gpsLocation;
}

final class AdhanSettings {
  const AdhanSettings({
    required this.muadhinId,
    required this.enabledSlots,
    required this.preAdhanEnabled,
    required this.preAdhanMinutes,
  });

  final String muadhinId;
  final Set<PrayerSlot> enabledSlots;
  final bool preAdhanEnabled;
  final int preAdhanMinutes;
}
