import 'dart:async';

import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';

/// Stands in for `MainActivity.kt`. Grants nothing until told.
class FakeAdhanPlatform implements AdhanSchedulerService {
  final List<String> calls = [];
  final List<AdhanSchedulePayload> schedules = [];
  final List<bool> screenLocks = [];

  /// `null` behaves like a platform without a native side.
  AdhanPermissions? permissions;

  /// As in the app itself.
  Set<Muadhin> bundledVoices = {Muadhin.makkah, Muadhin.aaqib};
  String? customName;
  Result<String?> nextPick = const Ok(null);
  Result<DeviceLocation> nextLocation = const Err(
    AppFailure(AppFailureKind.permissionDenied),
  );

  bool hasCompassSensor = false;

  final StreamController<void> _previewStopped = StreamController.broadcast();

  static AdhanPermissions permissionsWith({
    bool notifications = true,
    bool exactAlarms = true,
    bool fullScreenIntent = true,
    bool batteryUnrestricted = true,
  }) => AdhanPermissions(
    notifications: notifications,
    exactAlarms: exactAlarms,
    fullScreenIntent: fullScreenIntent,
    batteryUnrestricted: batteryUnrestricted,
    location: false,
    sdkInt: 36,
  );

  /// The recording reached its end.
  void endPreview() => _previewStopped.add(null);

  Result<T> _done<T>(String call, T value) {
    calls.add(call);
    return Ok(value);
  }

  @override
  Future<Result<void>> scheduleAlarms(AdhanSchedulePayload payload) async {
    schedules.add(payload);
    return _done('scheduleAlarms', null);
  }

  @override
  Future<Result<void>> cancelSchedule() async => _done('cancelSchedule', null);

  final List<List<QuietReminder>> reminders = [];

  /// Set to start the app from a reminder.
  String? launchRoute;
  final StreamController<String> _openedRoutes = StreamController.broadcast();

  void openRoute(String route) => _openedRoutes.add(route);

  @override
  Future<Result<void>> scheduleReminders(List<QuietReminder> reminders) async {
    this.reminders.add(reminders);
    return const Ok(null);
  }

  @override
  Future<Result<String?>> takeLaunchRoute() async {
    final route = launchRoute;
    launchRoute = null;
    return Ok(route);
  }

  @override
  Stream<String> get openedRoutes => _openedRoutes.stream;

  @override
  Future<Result<void>> scheduleSingleTest({int seconds = 10}) async =>
      _done('scheduleSingleTest $seconds', null);

  @override
  Future<Result<void>> scheduleTestPreAdhanReminder({int seconds = 5}) async =>
      _done('scheduleTestPreAdhanReminder $seconds', null);

  @override
  Future<Result<AdhanPermissions>> getPermissionStatus() async =>
      switch (permissions) {
        final permissions? => Ok(permissions),
        null => const Err(AppFailure(AppFailureKind.unsupported)),
      };

  @override
  Future<Result<bool>> askNotificationPermission() async =>
      _done('askNotificationPermission', permissions?.notifications ?? false);

  @override
  Future<Result<void>> openExactAlarmSettings() async =>
      _done('openExactAlarmSettings', null);

  @override
  Future<Result<void>> openFullScreenIntentSettings() async =>
      _done('openFullScreenIntentSettings', null);

  @override
  Future<Result<bool>> requestBatteryExemption() async =>
      _done('requestBatteryExemption', false);

  @override
  Future<Result<AdhanVoices>> getAvailableVoices() async => permissions == null
      ? const Err(AppFailure(AppFailureKind.unsupported))
      : Ok(
          AdhanVoices(
            bundled: bundledVoices,
            hasCustom: customName != null,
            customName: customName,
          ),
        );

  @override
  Future<Result<void>> previewAdhan(Muadhin muadhin) async =>
      _done('previewAdhan ${muadhin.key}', null);

  @override
  Future<Result<void>> stopPreview() async => _done('stopPreview', null);

  @override
  Stream<void> get previewStopped => _previewStopped.stream;

  @override
  Future<Result<String?>> pickCustomAdhanAudio() async {
    if (nextPick case Ok(value: final name?)) customName = name;
    return nextPick;
  }

  @override
  Future<Result<void>> clearCustomAdhanAudio() async {
    customName = null;
    return _done('clearCustomAdhanAudio', null);
  }

  @override
  Future<Result<DeviceLocation>> getCurrentLocation() async => nextLocation;

  @override
  Future<Result<void>> openLocationSettings() async =>
      _done('openLocationSettings', null);

  @override
  Future<Result<bool>> hasCompass() async => Ok(hasCompassSensor);

  @override
  Future<Result<void>> setKeepScreenOn(bool enabled) async {
    screenLocks.add(enabled);
    return const Ok(null);
  }
}
