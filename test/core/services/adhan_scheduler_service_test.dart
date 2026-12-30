import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const channel = MethodChannel(AppConstants.adhanChannel);
  final service = MethodChannelAdhanSchedulerService();

  void answer(Future<Object?>? Function(MethodCall call)? handler) =>
      messenger.setMockMethodCallHandler(channel, handler);

  AppFailureKind? failureOf(Result<Object?> result) => switch (result) {
    Err(:final failure) => failure.kind,
    Ok() => null,
  };

  final payload = AdhanSchedulePayload(
    alarms: [
      AdhanAlarm(slot: PrayerSlot.fajr, time: DateTime.utc(2027, 1, 1, 3, 18)),
    ],
    muadhinId: 'makkah',
    preAdhanMinutes: 10,
  );

  tearDown(() {
    answer(null);
    debugDefaultTargetPlatformOverride = null;
  });

  test('no method throws while the native side is missing', () async {
    final results = <Result<Object?>>[
      await service.scheduleAlarms(payload),
      await service.cancelSchedule(),
      await service.scheduleSingleTest(),
      await service.scheduleTestPreAdhanReminder(),
      await service.getCurrentLocation(),
      await service.openLocationSettings(),
      await service.askNotificationAndExactAlarmPermissions(),
      await service.requestBatteryExemption(),
      await service.setKeepScreenOn(true),
    ];
    expect(results.map(failureOf), everyElement(AppFailureKind.unsupported));
  });

  test('never reaches the channel on other platforms', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    var calls = 0;
    answer((_) async => calls++);
    expect(
      failureOf(await service.cancelSchedule()),
      AppFailureKind.unsupported,
    );
    expect(calls, 0);
  });

  test('sends the documented payload', () async {
    late MethodCall received;
    answer((call) async {
      received = call;
      return null;
    });
    expect((await service.scheduleAlarms(payload)).isOk, isTrue);
    expect(received.method, 'scheduleAlarms');
    expect(received.arguments, {
      'alarms': [
        {
          'slot': 'fajr',
          'label': 'الفجر',
          'timeMillis': DateTime.utc(2027, 1, 1, 3, 18).millisecondsSinceEpoch,
        },
      ],
      'muadhinId': 'makkah',
      'preAdhanMinutes': 10,
    });
  });

  test('parses a location', () async {
    answer(
      (_) async => {'latitude': 30, 'longitude': 31.2, 'countryCode': 'EG'},
    );
    final location = (await service.getCurrentLocation()).valueOrNull!;
    expect(location.latitude, 30.0);
    expect(location.longitude, 31.2);
    expect(location.countryCode, 'EG');
    expect(location.label, isNull);
  });

  test('turns native errors and malformed replies into failures', () async {
    answer((_) => throw PlatformException(code: 'PERMISSION_DENIED'));
    expect(
      failureOf(await service.getCurrentLocation()),
      AppFailureKind.permissionDenied,
    );
    answer((_) => throw PlatformException(code: 'NO_FIX'));
    expect(
      failureOf(await service.getCurrentLocation()),
      AppFailureKind.platform,
    );
    answer((_) async => {'latitude': 'north'});
    expect(
      failureOf(await service.getCurrentLocation()),
      AppFailureKind.invalidData,
    );
  });

  test('the native blueprint covers every method of the channel', () async {
    final called = <String>{};
    answer((call) async {
      called.add(call.method);
      return null;
    });
    await service.scheduleAlarms(payload);
    await service.cancelSchedule();
    await service.scheduleSingleTest();
    await service.scheduleTestPreAdhanReminder();
    await service.getCurrentLocation();
    await service.openLocationSettings();
    await service.askNotificationAndExactAlarmPermissions();
    await service.requestBatteryExemption();
    await service.setKeepScreenOn(true);
    expect(called, hasLength(9));

    final blueprint = File('docs/ANDROID_NATIVE_SETUP.md').readAsStringSync();
    expect(blueprint, contains('"${AppConstants.adhanChannel}"'));
    for (final method in called) {
      expect(blueprint, contains('"$method" ->'), reason: method);
    }
  });
}
