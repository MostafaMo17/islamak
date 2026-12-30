import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/storage/preference_keys.dart';
import 'package:sakina/features/prayer_times/prayer_times.dart';
import 'package:sakina/features/qibla/application/qibla_controller.dart';
import 'package:sakina/features/qibla/domain/compass_heading_service.dart';
import 'package:sakina/features/qibla/presentation/widgets/qibla_dial.dart';

import '../helpers/launch_app.dart';

class _FakeCompass implements CompassHeadingService {
  final StreamController<CompassReading> _readings = StreamController();

  @override
  Future<bool> isAvailable() async => true;

  @override
  Stream<CompassReading> readings() => _readings.stream;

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

  group('screen', () {
    Future<void> open(
      WidgetTester tester, {
      int? cityId = 1,
      CompassHeadingService? compass,
    }) async {
      await launchApp(
        tester,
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
      expect(find.textContaining('البوصلة الحية غير متاحة'), findsOneWidget);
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
      await open(tester, compass: compass);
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

      await turnTo(135);
      expect(find.text('أنت الآن باتجاه القبلة'), findsOneWidget);
      await turnTo(135, calibrate: true);
      expect(find.textContaining('تحتاج إلى معايرة'), findsOneWidget);
    });
  });
}
