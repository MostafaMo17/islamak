import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';

final adhanSchedulerServiceProvider = Provider<AdhanSchedulerService>(
  (ref) => MethodChannelAdhanSchedulerService(),
);

/// One exact alarm. Times cross the channel as UTC epoch milliseconds.
final class AdhanAlarm {
  const AdhanAlarm({required this.slot, required this.time});

  final PrayerSlot slot;
  final DateTime time;

  Map<String, Object?> toMap() => {
    'slot': slot.key,
    'label': slot.labelAr,
    'timeMillis': time.millisecondsSinceEpoch,
  };
}

/// Everything the native side needs to ring without Flutter running. It must
/// store this payload itself so that `BOOT_COMPLETED` can re-arm the alarms.
final class AdhanSchedulePayload {
  const AdhanSchedulePayload({
    required this.alarms,
    required this.muadhinId,
    this.preAdhanMinutes,
  });

  final List<AdhanAlarm> alarms;
  final String muadhinId;

  /// `null` turns the pre-adhan reminder off.
  final int? preAdhanMinutes;

  Map<String, Object?> toMap() => {
    'alarms': [for (final alarm in alarms) alarm.toMap()],
    'muadhinId': muadhinId,
    'preAdhanMinutes': preAdhanMinutes,
  };
}

final class AdhanPermissions {
  const AdhanPermissions({
    required this.notifications,
    required this.exactAlarms,
    required this.fullScreenIntent,
  });

  factory AdhanPermissions.fromMap(Map<String, Object?> map) =>
      AdhanPermissions(
        notifications: map['notifications'] == true,
        exactAlarms: map['exactAlarms'] == true,
        fullScreenIntent: map['fullScreenIntent'] == true,
      );

  final bool notifications;
  final bool exactAlarms;
  final bool fullScreenIntent;
}

final class DeviceLocation {
  const DeviceLocation({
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

/// Contract of the native Android adhan module.
///
/// No method throws when the native side is missing: it returns an [Err] with
/// [AppFailureKind.unsupported] instead.
abstract interface class AdhanSchedulerService {
  /// Replaces every previously scheduled alarm.
  Future<Result<void>> scheduleAlarms(AdhanSchedulePayload payload);
  Future<Result<void>> cancelSchedule();

  Future<Result<void>> scheduleSingleTest();
  Future<Result<void>> scheduleTestPreAdhanReminder();

  Future<Result<DeviceLocation>> getCurrentLocation();
  Future<Result<void>> openLocationSettings();

  Future<Result<AdhanPermissions>> askNotificationAndExactAlarmPermissions();

  /// Whether the app is exempt from battery optimisation after the request.
  Future<Result<bool>> requestBatteryExemption();

  Future<Result<void>> setKeepScreenOn(bool enabled);
}

class MethodChannelAdhanSchedulerService implements AdhanSchedulerService {
  MethodChannelAdhanSchedulerService({
    this._channel = const MethodChannel(AppConstants.adhanChannel),
  });

  final MethodChannel _channel;

  @override
  Future<Result<void>> scheduleAlarms(AdhanSchedulePayload payload) =>
      _run('scheduleAlarms', payload.toMap());

  @override
  Future<Result<void>> cancelSchedule() => _run('cancelSchedule');

  @override
  Future<Result<void>> scheduleSingleTest() => _run('scheduleSingleTest');

  @override
  Future<Result<void>> scheduleTestPreAdhanReminder() =>
      _run('scheduleTestPreAdhanReminder');

  @override
  Future<Result<DeviceLocation>> getCurrentLocation() =>
      _invoke('getCurrentLocation', null, (value) {
        final map = _asMap(value);
        return DeviceLocation(
          latitude: (map['latitude']! as num).toDouble(),
          longitude: (map['longitude']! as num).toDouble(),
          countryCode: map['countryCode'] as String?,
          label: map['label'] as String?,
        );
      });

  @override
  Future<Result<void>> openLocationSettings() => _run('openLocationSettings');

  @override
  Future<Result<AdhanPermissions>> askNotificationAndExactAlarmPermissions() =>
      _invoke(
        'askNotificationAndExactAlarmPermissions',
        null,
        (value) => AdhanPermissions.fromMap(_asMap(value)),
      );

  @override
  Future<Result<bool>> requestBatteryExemption() =>
      _invoke('requestBatteryExemption', null, (value) => value == true);

  @override
  Future<Result<void>> setKeepScreenOn(bool enabled) =>
      _run('setKeepScreenOn', {'enabled': enabled});

  Future<Result<void>> _run(String method, [Map<String, Object?>? arguments]) =>
      _invoke<void>(method, arguments, (_) {});

  Future<Result<T>> _invoke<T>(
    String method,
    Map<String, Object?>? arguments,
    T Function(Object? value) parse,
  ) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return Err(AppFailure(AppFailureKind.unsupported, method));
    }
    try {
      return Ok(parse(await _channel.invokeMethod<Object?>(method, arguments)));
    } on MissingPluginException {
      return Err(AppFailure(AppFailureKind.unsupported, method));
    } on PlatformException catch (error) {
      final kind = error.code == 'PERMISSION_DENIED'
          ? AppFailureKind.permissionDenied
          : AppFailureKind.platform;
      return Err(AppFailure(kind, '$method: ${error.code} ${error.message}'));
    } on TypeError catch (error) {
      return Err(AppFailure(AppFailureKind.invalidData, '$method: $error'));
    }
  }

  static Map<String, Object?> _asMap(Object? value) =>
      (value! as Map<Object?, Object?>).cast<String, Object?>();
}
