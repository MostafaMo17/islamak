import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/storage/preference_keys.dart';
import 'package:sakina/features/prayer_times/prayer_times.dart';
import 'package:sakina/features/qibla/application/qibla_controller.dart';
import 'package:sakina/features/qibla/data/platform_compass_heading_service.dart';
import 'package:sakina/features/qibla/domain/compass_heading_service.dart';
import 'package:sakina/features/qibla/domain/heading.dart';
import 'package:sakina/features/qibla/presentation/widgets/qibla_dial.dart';

import '../helpers/fake_adhan_platform.dart';
import '../helpers/launch_app.dart';

class _FakeCompass implements CompassHeadingService {
  final StreamController<CompassReading> _readings = StreamController();

  @override
  Future<bool> isAvailable() async => true;

  @override
  Stream<CompassReading> readings({
    required double latitude,
    required double longitude,
  }) => _readings.stream;

  void turnTo(double heading, {bool needsCalibration = false}) => _readings.add(
    CompassReading(heading: heading, needsCalibration: needsCalibration),
  );
}

void main() {
  test('bearings match published values', () async {
    // City, latitude, longitude, degrees from true north.
    const places = [
      ('Cairo', 30.0444, 31.2357, 136.1),
      ('London', 51.5074, -0.1278, 119.0),
      ('New York', 40.7128, -74.0060, 58.5),
      ('Jakarta', -6.2088, 106.8456, 295.2),
    ];
    for (final (name, latitude, longitude, expected) in places) {
      final container = ProviderContainer(
        overrides: [
          adhanSchedulerServiceProvider.overrideWithValue(FakeAdhanPlatform()),
          prayerLocationProvider.overrideWith(
            (ref) async =>
                PrayerLocation(latitude: latitude, longitude: longitude),
          ),
        ],
      );
      final qibla = (await container.read(qiblaProvider.future))!;
      expect(qibla.bearing, closeTo(expected, 0.5), reason: name);
      container.dispose();
    }
  });

  test('smooths trembling, and crosses north the short way', () {
    final smoother = HeadingSmoother();
    expect(smoother.add(358), 358);
    // A quarter of the way from 358 to 6, which passes 0.
    expect(smoother.add(6), closeTo(0, 1e-9));
    expect(smoother.add(352), closeTo(358, 1e-9));

    final settled = HeadingSmoother()..add(90);
    var last = 90.0;
    for (var i = 0; i < 40; i++) {
      final next = settled.add(180);
      expect(next, greaterThan(last));
      last = next;
    }
    expect(last, closeTo(180, 0.01));

    final trembling = HeadingSmoother()..add(100);
    for (var i = 0; i < 20; i++) {
      expect(trembling.add(i.isEven ? 104 : 96), closeTo(100, 1.5));
    }
  });

  test('faces the qibla within three degrees, and lets go after five', () {
    expect(angleBetween(359, 2), 3);
    expect(isFacing(139, 136, wasFacing: false), isTrue);
    expect(isFacing(140, 136, wasFacing: false), isFalse);
    expect(isFacing(140, 136, wasFacing: true), isTrue);
    expect(isFacing(141.5, 136, wasFacing: true), isFalse);
    expect(isFacing(359, 1, wasFacing: false), isTrue);
  });

  test('reads the native stream and sends the place along', () async {
    final messenger =
        TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    const channel = EventChannel(AppConstants.compassChannel);
    Object? sentPlace;
    var isCancelled = false;
    messenger.setMockStreamHandler(
      channel,
      MockStreamHandler.inline(
        onListen: (arguments, events) {
          sentPlace = arguments;
          events
            ..success({'heading': 100.0, 'accuracy': 3})
            ..success({'heading': 104.0, 'accuracy': 1});
        },
        onCancel: (_) => isCancelled = true,
      ),
    );
    addTearDown(() => messenger.setMockStreamHandler(channel, null));

    final service = PlatformCompassHeadingService(
      FakeAdhanPlatform()..hasCompassSensor = true,
    );
    expect(await service.isAvailable(), isTrue);
    final readings = await service
        .readings(latitude: 30, longitude: 31)
        .take(2)
        .toList();
    expect([for (final r in readings) r.heading], [100, 101]);
    expect([for (final r in readings) r.needsCalibration], [false, true]);
    expect(sentPlace, {'latitude': 30.0, 'longitude': 31.0});
    // The sensors must stop with the last listener.
    await pumpEventQueue();
    expect(isCancelled, isTrue);
  });

  group('screen', () {
    Future<void> open(
      WidgetTester tester, {
      int? cityId = 1,
      CompassHeadingService? compass,
      HapticsService? haptics,
    }) async {
      await launchApp(
        tester,
        haptics: haptics,
        preferences: {PreferenceKeys.cityId: ?cityId},
        overrides: [
          if (compass != null)
            compassHeadingServiceProvider.overrideWithValue(compass),
        ],
      );
      await skipDedication(tester);
      await tester.tap(tabLabel('المواقيت'));
      await tester.pumpAndSettle();
      await scrollAndTap(tester, find.text('القبلة'));
      await tester.pumpAndSettle();
    }

    double turns(WidgetTester tester) => tester
        .widget<AnimatedRotation>(
          find.descendant(
            of: find.byType(QiblaDial),
            matching: find.byType(AnimatedRotation),
          ),
        )
        .turns;

    testWidgets('shows a fixed bearing without a compass', (tester) async {
      await open(tester);
      expect(find.text('القبلة من القاهرة'), findsOneWidget);
      expect(find.text('١٣٦°'), findsOneWidget);
      expect(find.textContaining('هاتفك بلا بوصلة'), findsOneWidget);
      expect(turns(tester), 0);
    });

    testWidgets('asks for a city first', (tester) async {
      await open(tester, cityId: null);
      expect(find.byType(QiblaDial), findsNothing);
      await tester.tap(find.text('المواقيت').hitTestable().first);
      await tester.pumpAndSettle();
      expect(screenTitle('المواقيت'), findsOneWidget);
    });

    testWidgets('follows the compass the short way round', (tester) async {
      final compass = _FakeCompass();
      final haptics = RecordingHaptics();
      await open(tester, compass: compass, haptics: haptics);
      Future<void> turnTo(double heading, {bool calibrate = false}) async {
        compass.turnTo(heading, needsCalibration: calibrate);
        await tester.pump();
        await tester.pumpAndSettle();
      }

      await turnTo(350);
      expect(turns(tester), closeTo(10 / 360, 1e-9));
      await turnTo(5);
      expect(turns(tester), closeTo(-5 / 360, 1e-9));
      expect(find.text('أنت الآن باتجاه القبلة'), findsNothing);
      expect(haptics.events, isNot(contains('success')));

      await turnTo(135);
      expect(find.text('أنت الآن باتجاه القبلة'), findsOneWidget);
      await turnTo(137);
      // One pulse on arrival, not one per reading.
      expect(haptics.events.where((e) => e == 'success'), hasLength(1));
      await turnTo(135, calibrate: true);
      expect(find.textContaining('تحتاج إلى معايرة'), findsOneWidget);
    });
  });
}
