import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/constants/reminder_kind.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/storage/preference_keys.dart';
import 'package:sakina/features/qibla/application/qibla_controller.dart';
import 'package:sakina/features/qibla/domain/compass_heading_service.dart';

import '../helpers/fake_adhan_platform.dart';
import '../helpers/launch_app.dart';
import '../helpers/test_environment.dart';

class _Compass implements CompassHeadingService {
  @override
  Future<bool> isAvailable() async => true;

  @override
  Stream<CompassReading> readings({
    required double latitude,
    required double longitude,
  }) =>
      Stream.value(const CompassReading(heading: 100, needsCalibration: true));
}

/// The screens as an older reader sees them: a small phone with the text at 140%.
/// Anything that does not fit reports an overflow, which fails the test. Uses the
/// real fonts, because the test font has other widths.
void main() {
  late AppDatabase database;

  setUpAll(() async {
    final plex = FontLoader('IBMPlexSansArabic');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      final bytes = File('assets/fonts/IBMPlexSansArabic-$weight.ttf');
      plex.addFont(Future.value(ByteData.sublistView(bytes.readAsBytesSync())));
    }
    await plex.load();
    database = createTestDatabase();
    await seedBundledContent(database);
    await importSyntheticQuran(database, {1: 7, 2: 30, 18: 12});
  });
  tearDownAll(() => database.close());

  const screens = {
    'home': '/home',
    'mushaf': '/quran',
    'prayer times': '/prayer-times',
    'adhan': '/prayer-times/adhan',
    'qibla': '/prayer-times/qibla',
    'zad': '/zad',
    'adhkar': '/zad/adhkar',
    'morning adhkar': '/zad/adhkar/morning',
    'tasbih': '/zad/tasbih',
    'recitation': '/zad/recitation',
    'duas': '/zad/duas',
    'khatmah': '/zad/khatmah',
    'tracker': '/zad/tracker',
    'fiqh': '/zad/fiqh',
    'sadaqah': '/zad/sadaqah',
    'settings': '/zad/settings',
    'reminders': '/zad/settings/reminders',
    'tafsir packs': '/zad/settings/tafsir',
    'backup': '/zad/settings/backup',
    'battery guide': '/zad/settings/battery-guide',
    'privacy': '/zad/settings/privacy',
  };

  Future<void> launch(WidgetTester tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await launchApp(
      tester,
      size: const Size(360, 800),
      database: database,
      // A Friday in the month before Ramadan: home shows everything it can.
      clock: () => DateTime.utc(2027, 1, 15, 11),
      adhan: FakeAdhanPlatform()
        ..permissions = FakeAdhanPlatform.permissionsWith(
          notifications: false,
          exactAlarms: false,
        )
        ..availableVoices = {Muadhin.aaqib},
      preferences: {
        PreferenceKeys.cityId: 1,
        for (final kind in ReminderKind.values)
          PreferenceKeys.reminderEnabled(kind): true,
      },
      overrides: [compassHeadingServiceProvider.overrideWithValue(_Compass())],
    );
    expect(
      MediaQuery.textScalerOf(tester.element(find.byType(Scaffold).first))
          .scale(10),
      14,
    );
  }

  Future<void> frames(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 80));
    }
  }

  testWidgets('the dedication fits', (tester) async {
    await launch(tester);
    await skipDedication(tester);
  });

  for (final MapEntry(key: name, value: location) in screens.entries) {
    testWidgets('$name fits, down to its end', (tester) async {
      await launch(tester);
      await skipDedication(tester);
      tester.element(find.byType(Scaffold).first).go(location);
      await frames(tester);
      final lists = find.byType(Scrollable).hitTestable();
      for (var i = 0; i < 14 && lists.evaluate().isNotEmpty; i++) {
        await tester.drag(lists.first, const Offset(0, -500));
        await frames(tester);
      }
    });
  }

  testWidgets('the rings of the week stay in one line', (tester) async {
    await launch(tester);
    await skipDedication(tester);
    tester.element(find.byType(Scaffold).first).go('/zad/tracker');
    await frames(tester);
    final rings = find.byType(CircularProgressIndicator);
    expect(rings, findsNWidgets(7));
    final tops = {
      for (var i = 0; i < 7; i++)
        tester.getTopLeft(rings.at(i)).dy.toStringAsFixed(1),
    };
    expect(tops, hasLength(1));
  });

  testWidgets('the sheets of the Mushaf fit', (tester) async {
    await launch(tester);
    await skipDedication(tester);
    await tester.tap(tabLabel('المصحف'));
    await tester.pumpAndSettle();
    for (final button in [
      'الفهرس والبحث',
      'الانتقال السريع',
      'إعدادات القراءة',
    ]) {
      await tester.tap(find.byTooltip(button));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      await tester.tapAt(const Offset(180, 5));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byTooltip('تمرير تلقائي'));
    await frames(tester);
    await tester.tap(find.byTooltip('إيقاف التمرير التلقائي'));
    await tester.pumpAndSettle();
  });
}
