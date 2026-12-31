import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/native_channel.dart';

final adhanSchedulerServiceProvider = Provider<AdhanSchedulerService>((ref) {
  final service = MethodChannelAdhanSchedulerService(
    ref.watch(nativeChannelProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

/// One prayer as the native side needs it: when, and texts ready to show.
final class ScheduledPrayer {
  const ScheduledPrayer({
    required this.slot,
    required this.time,
    required this.timeLabel,
    required this.dateLabel,
    required this.adhanEnabled,
  });

  final PrayerSlot slot;
  final DateTime time;

  /// `٥:١٨ ص` on the clock of the chosen city.
  final String timeLabel;

  /// The Hijri date of that day.
  final String dateLabel;

  /// `false` for a muted prayer, which the home screen widget still shows.
  final bool adhanEnabled;

  Map<String, Object?> toMap() => {
    'slot': slot.key,
    'label': slot.labelAr,
    'timeMillis': time.millisecondsSinceEpoch,
    'timeLabel': timeLabel,
    'dateLabel': dateLabel,
    'adhanEnabled': adhanEnabled,
  };
}

/// Everything the native side needs to ring without Flutter running.
final class AdhanSchedulePayload {
  const AdhanSchedulePayload({
    required this.prayers,
    required this.city,
    required this.muadhin,
    required this.respectSilentMode,
    this.preAdhanMinutes,
  });

  final List<ScheduledPrayer> prayers;
  final String city;
  final Muadhin muadhin;
  final bool respectSilentMode;

  /// `null` turns the reminder before the adhan off.
  final int? preAdhanMinutes;

  Map<String, Object?> toMap() => {
    'prayers': [for (final prayer in prayers) prayer.toMap()],
    'city': city,
    'muadhinId': muadhin.key,
    'respectSilentMode': respectSilentMode,
    'preAdhanMinutes': preAdhanMinutes,
  };
}

/// An optional reminder that Android repeats by itself, every day or every week.
final class QuietReminder {
  const QuietReminder({
    required this.id,
    required this.title,
    required this.text,
    required this.route,
    required this.minutesOfDay,
    this.weekday,
  });

  final String id;
  final String title;
  final String text;

  /// Where a tap leads.
  final String route;
  final int minutesOfDay;

  /// `DateTime.friday`, or `null` for every day.
  final int? weekday;

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'text': text,
    'route': route,
    'minutesOfDay': minutesOfDay,
    // `Calendar` in Java counts from Sunday as 1. 0 is every day.
    'dayOfWeek': weekday == null ? 0 : weekday! % 7 + 1,
  };
}

/// What Android allows right now.
final class AdhanPermissions {
  const AdhanPermissions({
    required this.notifications,
    required this.exactAlarms,
    required this.fullScreenIntent,
    required this.batteryUnrestricted,
    required this.location,
    required this.sdkInt,
  });

  factory AdhanPermissions.fromMap(Map<String, Object?> map) =>
      AdhanPermissions(
        notifications: map['notifications']! as bool,
        exactAlarms: map['exactAlarms']! as bool,
        fullScreenIntent: map['fullScreenIntent']! as bool,
        batteryUnrestricted: map['batteryUnrestricted']! as bool,
        location: map['location']! as bool,
        sdkInt: map['sdkInt']! as int,
      );

  final bool notifications;

  /// To the minute. Without it Android may delay the adhan.
  final bool exactAlarms;

  /// The adhan screen over the lock screen (a choice since Android 14).
  final bool fullScreenIntent;
  final bool batteryUnrestricted;

  /// Not needed for the adhan itself.
  final bool location;
  final int sdkInt;

  bool get isAdhanReady =>
      notifications && exactAlarms && fullScreenIntent && batteryUnrestricted;
}

/// Which voices have a sound file, and where it comes from.
final class AdhanVoices {
  const AdhanVoices({
    this.bundled = const {},
    this.downloaded = const {},
    this.hasCustom = false,
    this.customName,
  });

  factory AdhanVoices.fromMap(Map<String, Object?> map) {
    Set<Muadhin> read(String name) {
      final keys = (map[name]! as List<Object?>).toSet();
      return {
        for (final muadhin in Muadhin.values)
          if (keys.contains(muadhin.key)) muadhin,
      };
    }

    return AdhanVoices(
      bundled: read('bundled'),
      downloaded: read('downloaded'),
      hasCustom: map['hasCustom']! as bool,
      customName: map['customName'] as String?,
    );
  }

  /// Part of the app itself.
  final Set<Muadhin> bundled;
  final Set<Muadhin> downloaded;

  /// Whether [Muadhin.custom] has its file.
  final bool hasCustom;

  /// The voice of somebody who has not chosen one.
  Muadhin get standard =>
      Muadhin.values.firstWhere(bundled.contains, orElse: () => Muadhin.aaqib);

  /// Name of the file behind [Muadhin.custom].
  final String? customName;
}

final class DeviceLocation {
  const DeviceLocation({
    required this.latitude,
    required this.longitude,
    this.accuracy,
    this.countryCode,
  });

  factory DeviceLocation.fromMap(Map<String, Object?> map) => DeviceLocation(
    latitude: (map['latitude']! as num).toDouble(),
    longitude: (map['longitude']! as num).toDouble(),
    accuracy: (map['accuracy'] as num?)?.toDouble(),
    countryCode: map['countryCode'] as String?,
  );

  final double latitude;
  final double longitude;

  /// In metres.
  final double? accuracy;

  /// From the mobile network, so `null` without a SIM card.
  final String? countryCode;
}

/// The native Android side of the adhan, and the few other things only the
/// activity can do. No method throws; see [NativeChannel].
abstract interface class AdhanSchedulerService {
  /// Replaces every previously scheduled alarm.
  Future<Result<void>> scheduleAlarms(AdhanSchedulePayload payload);
  Future<Result<void>> cancelSchedule();

  /// Replaces the optional reminders. An empty list turns them all off.
  Future<Result<void>> scheduleReminders(List<QuietReminder> reminders);

  /// The route of the reminder that started the app, once. `Ok(null)` otherwise.
  Future<Result<String?>> takeLaunchRoute();

  /// Routes of reminders that are tapped while the app is open.
  Stream<String> get openedRoutes;

  /// Rings like a real adhan after [seconds], also with the screen locked.
  Future<Result<void>> scheduleSingleTest({int seconds = 10});
  Future<Result<void>> scheduleTestPreAdhanReminder({int seconds = 5});

  Future<Result<AdhanPermissions>> getPermissionStatus();

  /// Asks once; after a refusal it opens the settings instead. Returns whether
  /// notifications are on now.
  Future<Result<bool>> askNotificationPermission();
  Future<Result<void>> openExactAlarmSettings();
  Future<Result<void>> openFullScreenIntentSettings();

  /// `true` when the app is exempt already, `false` when Android now asks.
  Future<Result<bool>> requestBatteryExemption();

  Future<Result<AdhanVoices>> getAvailableVoices();
  Future<Result<void>> previewAdhan(Muadhin muadhin);
  Future<Result<void>> stopPreview();

  /// Emits whenever a preview ends, by itself or not.
  Stream<void> get previewStopped;

  /// Lets the user choose a sound and copies it. `Ok(null)` when they cancel.
  Future<Result<String?>> pickCustomAdhanAudio();
  Future<Result<void>> clearCustomAdhanAudio();

  /// Asks for the permission if needed. Can take up to half a minute.
  Future<Result<DeviceLocation>> getCurrentLocation();
  Future<Result<void>> openLocationSettings();

  /// Whether the phone can tell where north is.
  Future<Result<bool>> hasCompass();
  Future<Result<void>> setKeepScreenOn(bool enabled);
}

class MethodChannelAdhanSchedulerService implements AdhanSchedulerService {
  MethodChannelAdhanSchedulerService(this._native) {
    _native.listen((method, arguments) async {
      if (method == 'onPreviewStopped') _previewStopped.add(null);
      if (method == 'onOpenRoute') _openedRoutes.add(arguments! as String);
    });
  }

  final NativeChannel _native;
  final StreamController<void> _previewStopped = StreamController.broadcast();
  final StreamController<String> _openedRoutes = StreamController.broadcast();

  void dispose() {
    _native.listen(null);
    _previewStopped.close();
    _openedRoutes.close();
  }

  @override
  Future<Result<void>> scheduleAlarms(AdhanSchedulePayload payload) =>
      _native.run('scheduleAlarms', payload.toMap());

  @override
  Future<Result<void>> cancelSchedule() => _native.run('cancelSchedule');

  @override
  Future<Result<void>> scheduleReminders(List<QuietReminder> reminders) =>
      _native.run('scheduleReminders', {
        'reminders': [for (final reminder in reminders) reminder.toMap()],
      });

  @override
  Future<Result<String?>> takeLaunchRoute() =>
      _native.call('takeLaunchRoute', (reply) => reply as String?);

  @override
  Stream<String> get openedRoutes => _openedRoutes.stream;

  @override
  Future<Result<void>> scheduleSingleTest({int seconds = 10}) =>
      _native.run('scheduleSingleTest', {'seconds': seconds});

  @override
  Future<Result<void>> scheduleTestPreAdhanReminder({int seconds = 5}) =>
      _native.run('scheduleTestPreAdhanReminder', {'seconds': seconds});

  @override
  Future<Result<AdhanPermissions>> getPermissionStatus() => _native.call(
    'getPermissionStatus',
    (reply) => AdhanPermissions.fromMap(NativeChannel.asMap(reply)),
  );

  @override
  Future<Result<bool>> askNotificationPermission() =>
      _native.call('askNotificationPermission', (reply) => reply == true);

  @override
  Future<Result<void>> openExactAlarmSettings() =>
      _native.run('openExactAlarmSettings');

  @override
  Future<Result<void>> openFullScreenIntentSettings() =>
      _native.run('openFullScreenIntentSettings');

  @override
  Future<Result<bool>> requestBatteryExemption() =>
      _native.call('requestBatteryExemption', (reply) => reply == true);

  @override
  Future<Result<AdhanVoices>> getAvailableVoices() => _native.call(
    'getAvailableVoices',
    (reply) => AdhanVoices.fromMap(NativeChannel.asMap(reply)),
  );

  @override
  Future<Result<void>> previewAdhan(Muadhin muadhin) =>
      _native.run('previewAdhan', {'muadhinId': muadhin.key});

  @override
  Future<Result<void>> stopPreview() => _native.run('stopPreview');

  @override
  Stream<void> get previewStopped => _previewStopped.stream;

  @override
  Future<Result<String?>> pickCustomAdhanAudio() =>
      _native.call('pickCustomAdhanAudio', (reply) => reply as String?);

  @override
  Future<Result<void>> clearCustomAdhanAudio() =>
      _native.run('clearCustomAdhanAudio');

  @override
  Future<Result<DeviceLocation>> getCurrentLocation() => _native.call(
    'getCurrentLocation',
    (reply) => DeviceLocation.fromMap(NativeChannel.asMap(reply)),
  );

  @override
  Future<Result<void>> openLocationSettings() =>
      _native.run('openLocationSettings');

  @override
  Future<Result<bool>> hasCompass() =>
      _native.call('hasCompass', (reply) => reply == true);

  @override
  Future<Result<void>> setKeepScreenOn(bool enabled) =>
      _native.run('setKeepScreenOn', {'enabled': enabled});
}
