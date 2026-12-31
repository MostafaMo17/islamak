import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';
import 'package:sakina/core/services/native_channel.dart';
import 'package:sakina/core/services/share_service.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const channel = MethodChannel(AppConstants.nativeChannel);
  late MethodChannelAdhanSchedulerService service;
  late NativeShareService share;

  void answer(Future<Object?>? Function(MethodCall call)? handler) =>
      messenger.setMockMethodCallHandler(channel, handler);

  AppFailureKind? failureOf(Result<Object?> result) => switch (result) {
    Err(:final failure) => failure.kind,
    Ok() => null,
  };

  final payload = AdhanSchedulePayload(
    prayers: [
      ScheduledPrayer(
        slot: PrayerSlot.fajr,
        time: DateTime.utc(2027, 1, 1, 3, 18),
        timeLabel: '٥:١٨ ص',
        dateLabel: 'الجمعة',
        adhanEnabled: false,
      ),
    ],
    city: 'القاهرة',
    muadhin: Muadhin.makkah,
    respectSilentMode: true,
    preAdhanMinutes: 10,
  );

  /// Every method of the channel, once.
  Future<List<Result<Object?>>> callAll() async => [
    await service.scheduleAlarms(payload),
    await service.cancelSchedule(),
    await service.scheduleSingleTest(),
    await service.scheduleTestPreAdhanReminder(),
    await service.getPermissionStatus(),
    await service.askNotificationPermission(),
    await service.openExactAlarmSettings(),
    await service.openFullScreenIntentSettings(),
    await service.requestBatteryExemption(),
    await service.getAvailableVoices(),
    await service.previewAdhan(Muadhin.refaat),
    await service.stopPreview(),
    await service.pickCustomAdhanAudio(),
    await service.clearCustomAdhanAudio(),
    await service.getCurrentLocation(),
    await service.openLocationSettings(),
    await service.hasCompass(),
    await service.setKeepScreenOn(true),
    await share.sharePng(Uint8List(1), fileName: 'a.png'),
    await share.shareJson('{}', fileName: 'a.json'),
    await share.shareText('نص'),
  ];

  setUp(() {
    service = MethodChannelAdhanSchedulerService(NativeChannel());
    share = NativeShareService(NativeChannel());
  });

  tearDown(() {
    service.dispose();
    answer(null);
    debugDefaultTargetPlatformOverride = null;
  });

  test('nothing throws while the native side is missing', () async {
    expect(
      (await callAll()).map(failureOf),
      everyElement(AppFailureKind.unsupported),
    );
  });

  test('never reaches the channel on other platforms', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    var calls = 0;
    answer((_) async => calls++);
    expect(
      (await callAll()).map(failureOf),
      everyElement(AppFailureKind.unsupported),
    );
    expect(calls, 0);
  });

  test('Kotlin answers every method, and knows every argument', () async {
    final calls = <MethodCall>[];
    answer((call) async {
      calls.add(call);
      return null;
    });
    await callAll();
    expect({for (final call in calls) call.method}, hasLength(21));

    const root = 'android/app/src/main/kotlin/com/islamak/app';
    final activity = File('$root/MainActivity.kt').readAsStringSync();
    expect(activity, contains('"${AppConstants.nativeChannel}"'));
    expect(activity, contains('"${AppConstants.compassChannel}"'));
    for (final call in calls) {
      expect(activity, contains('"${call.method}" ->'), reason: call.method);
      for (final name
          in (call.arguments as Map<Object?, Object?>? ?? {}).keys) {
        expect(activity, contains('"$name"'), reason: '${call.method} $name');
      }
    }
    // Voices are ids on both sides, and stand in for each other in one order.
    final voices = File('$root/adhan/AdhanVoices.kt').readAsStringSync();
    expect(voices, contains('CUSTOM = "${Muadhin.custom.key}"'));
    final ids = RegExp(r'ids =\s+listOf\(([^)]*)\)').firstMatch(voices)![1]!;
    expect(ids.replaceAll(RegExp(r'["\s]'), '').split(',')..remove(''), [
      for (final muadhin in Muadhin.values)
        if (muadhin != Muadhin.custom) muadhin.key,
    ]);
  });

  test('new users start with the best voice that is really there', () {
    Muadhin standard(Set<Muadhin> bundled) =>
        AdhanVoices(bundled: bundled).standard;
    expect(standard({Muadhin.aaqib, Muadhin.makkah}), Muadhin.makkah);
    expect(standard({Muadhin.makkah, Muadhin.refaat}), Muadhin.refaat);
    expect(
      standard({Muadhin.refaat, Muadhin.nakshabandi, Muadhin.afasy}),
      Muadhin.afasy,
    );
    expect(standard({...Muadhin.values}), Muadhin.abdelbasset);
    expect(standard({}), Muadhin.aaqib);
  });

  test('sends the schedule with texts ready to show', () async {
    late MethodCall received;
    answer((call) async {
      received = call;
      return null;
    });
    expect((await service.scheduleAlarms(payload)).isOk, isTrue);
    expect(received.arguments, {
      'prayers': [
        {
          'slot': 'fajr',
          'label': 'الفجر',
          'timeMillis': DateTime.utc(2027, 1, 1, 3, 18).millisecondsSinceEpoch,
          'timeLabel': '٥:١٨ ص',
          'dateLabel': 'الجمعة',
          'adhanEnabled': false,
        },
      ],
      'city': 'القاهرة',
      'muadhinId': 'makkah',
      'respectSilentMode': true,
      'preAdhanMinutes': 10,
    });
  });

  test('parses permissions, voices and a location', () async {
    answer(
      (call) async => switch (call.method) {
        'getPermissionStatus' => {
          'notifications': true,
          'exactAlarms': true,
          'fullScreenIntent': false,
          'batteryUnrestricted': true,
          'location': false,
          'sdkInt': 34,
        },
        'getAvailableVoices' => {
          'bundled': ['aaqib', 'makkah', 'someone_new'],
          'downloaded': ['refaat'],
          'hasCustom': true,
          'customName': 'أذان قديم',
        },
        'getCurrentLocation' => {
          'latitude': 30,
          'longitude': 31.2,
          'accuracy': 25.5,
          'countryCode': null,
        },
        _ => null,
      },
    );
    final permissions = (await service.getPermissionStatus()).valueOrNull!;
    expect(permissions.fullScreenIntent, isFalse);
    expect(permissions.isAdhanReady, isFalse);
    expect(permissions.sdkInt, 34);

    final voices = (await service.getAvailableVoices()).valueOrNull!;
    expect(voices.bundled, {Muadhin.makkah, Muadhin.aaqib});
    expect(voices.downloaded, {Muadhin.refaat});
    expect(voices.hasCustom, isTrue);
    expect(voices.customName, 'أذان قديم');

    final location = (await service.getCurrentLocation()).valueOrNull!;
    expect((location.latitude, location.longitude), (30.0, 31.2));
    expect(location.accuracy, 25.5);
    expect(location.countryCode, isNull);
  });

  test('names what went wrong', () async {
    const codes = {
      'PERMISSION_DENIED': AppFailureKind.permissionDenied,
      'LOCATION_DISABLED': AppFailureKind.serviceDisabled,
      'LOCATION_UNAVAILABLE': AppFailureKind.notFound,
      'NOT_PLAYABLE': AppFailureKind.invalidData,
      'SOMETHING_ELSE': AppFailureKind.platform,
    };
    for (final MapEntry(key: code, value: kind) in codes.entries) {
      answer((_) => throw PlatformException(code: code));
      expect(failureOf(await service.getCurrentLocation()), kind, reason: code);
    }
    answer((_) async => {'latitude': 'north'});
    expect(
      failureOf(await service.getCurrentLocation()),
      AppFailureKind.invalidData,
    );
  });

  test('hears from Kotlin that a preview has ended', () async {
    final stopped = expectLater(service.previewStopped, emits(null));
    await messenger.handlePlatformMessage(
      AppConstants.nativeChannel,
      const StandardMethodCodec().encodeMethodCall(
        const MethodCall('onPreviewStopped'),
      ),
      (_) {},
    );
    await stopped;
  });
}
