import 'package:sakina/core/constants/app_enums.dart';

final class PrayerLocation {
  const PrayerLocation({
    required this.latitude,
    required this.longitude,
    this.countryCode,
    this.label,
    this.timeZone,
  });

  final double latitude;
  final double longitude;
  final String? countryCode;
  final String? label;

  /// IANA name such as `Africa/Cairo`. `null` for a GPS fix, where the phone's
  /// own clock is the right one.
  final String? timeZone;

  @override
  bool operator ==(Object other) =>
      other is PrayerLocation &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.countryCode == countryCode &&
      other.label == label &&
      other.timeZone == timeZone;

  @override
  int get hashCode =>
      Object.hash(latitude, longitude, countryCode, label, timeZone);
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
    required this.muadhin,
    required this.enabledSlots,
    required this.preAdhanEnabled,
    required this.preAdhanMinutes,
    required this.respectSilentMode,
  });

  final Muadhin muadhin;
  final Set<PrayerSlot> enabledSlots;
  final bool preAdhanEnabled;
  final int preAdhanMinutes;
  final bool respectSilentMode;
}
