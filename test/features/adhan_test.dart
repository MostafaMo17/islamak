import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';
import 'package:sakina/core/storage/preference_keys.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/features/prayer_times/application/adhan_schedule_sync.dart';
import 'package:sakina/features/prayer_times/data/adhan_prayer_times_calculator.dart';
import 'package:sakina/features/prayer_times/domain/nearest_city.dart';
import 'package:sakina/features/prayer_times/domain/prayer_calendar.dart';
import 'package:sakina/features/prayer_times/domain/prayer_settings.dart';

import '../helpers/fake_adhan_platform.dart';
import '../helpers/fake_downloads.dart';
import '../helpers/launch_app.dart';
import '../helpers/test_environment.dart';

void main() {
  group('buildAdhanSchedule', () {
    const calculator = AdhanPrayerTimesCalculator();
    final calendar = PrayerCalendar(
      location: const PrayerLocation(
        latitude: 30.0444,
        longitude: 31.2357,
        label: 'القاهرة',
        timeZone: 'Africa/Cairo',
      ),
      settings: const PrayerSettings(
        calcMethod: CalcMethod.egyptian,
        madhab: AsrMadhab.standard,
        hijriOffsetDays: 0,
        adjustments: {},
      ),
      calculator: calculator,
    );
    AdhanSettings settings({Set<PrayerSlot>? enabled, bool preAdhan = false}) =>
        AdhanSettings(
          muadhin: Muadhin.refaat,
          enabledSlots: enabled ?? {...PrayerSlot.values},
          preAdhanEnabled: preAdhan,
          preAdhanMinutes: 15,
          respectSilentMode: true,
        );
    // 13:00 in Cairo: Asr is next.
    final now = DateTime.utc(2026, 12, 30, 11);

    test('covers two weeks from today in order, without sunrise', () {
      final payload = buildAdhanSchedule(
        calendar: calendar,
        settings: settings(),
        hijriOffsetDays: 0,
        now: now,
      );
      expect(payload.prayers, hasLength(14 * 5));
      // Fajr of today is over, but tells the widget which day it is.
      expect(payload.prayers.first.slot, PrayerSlot.fajr);
      final next = payload.prayers.firstWhere((p) => p.time.isAfter(now));
      expect(next.slot, PrayerSlot.asr);
      expect(next.timeLabel, '٢:٤٦ م');
      expect(next.dateLabel, 'الأربعاء ٢١ رجب ١٤٤٨ هـ');
      expect(
        payload.prayers.map((p) => p.slot),
        isNot(contains(PrayerSlot.sunrise)),
      );
      final times = [for (final p in payload.prayers) p.time];
      expect(times, [...times]..sort());
      expect(times.last.difference(now).inDays, 13);
      expect((payload.city, payload.muadhin), ('القاهرة', Muadhin.refaat));
      expect(payload.respectSilentMode, isTrue);
      expect(payload.preAdhanMinutes, isNull);
    });

    test('keeps muted prayers for the widget, and passes the reminder on', () {
      final payload = buildAdhanSchedule(
        calendar: calendar,
        settings: settings(enabled: {PrayerSlot.isha}, preAdhan: true),
        hijriOffsetDays: -1,
        now: now,
      );
      for (final prayer in payload.prayers) {
        expect(prayer.adhanEnabled, prayer.slot == PrayerSlot.isha);
      }
      expect(payload.preAdhanMinutes, 15);
      expect(payload.prayers.first.dateLabel, 'الأربعاء ٢٠ رجب ١٤٤٨ هـ');
    });
  });

  test('finds the nearest city by distance over the globe', () {
    // Cairo to Alexandria, and across the date line.
    expect(distanceKm(30.0444, 31.2357, 31.2001, 29.9187), closeTo(180, 3));
    expect(distanceKm(0, 179.5, 0, -179.5), closeTo(111, 1));
    expect(nearestCity([], 0, 0), isNull);
  });

  group('app', () {
    late AppDatabase database;
    late FakeAdhanPlatform platform;
    final now = DateTime.utc(2026, 12, 30, 11);

    setUp(() async {
      database = createTestDatabase();
      await seedBundledContent(database);
      platform = FakeAdhanPlatform();
    });
    tearDown(() => database.close());

    Future<PreferencesService> launch(
      WidgetTester tester, {
      int? cityId = 1,
      bool onboarded = true,
      FakeDownloads? downloads,
      Directory? storage,
      Map<String, Object> stored = const {},
    }) async {
      final preferences = await launchApp(
        tester,
        database: database,
        adhan: platform,
        downloads: downloads,
        storage: storage,
        clock: () => now,
        onboarded: onboarded,
        preferences: {PreferenceKeys.cityId: ?cityId, ...stored},
      );
      await skipDedication(tester);
      await tester.pump(const Duration(seconds: 1));
      return preferences;
    }

    Future<void> openAdhan(WidgetTester tester) async {
      await tester.tap(tabLabel('المواقيت'));
      await tester.pumpAndSettle();
      await scrollAndTap(tester, find.text('إعدادات الأذان والأصوات'));
      await tester.pumpAndSettle();
    }

    Future<void> returnFromSettings(WidgetTester tester) async {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
    }

    testWidgets('schedules at launch, after changes and on return', (
      tester,
    ) async {
      await launch(tester);
      expect(platform.schedules, hasLength(1));
      expect(platform.schedules.last.city, 'القاهرة');

      await tester.tap(tabLabel('المواقيت'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('إعدادات المواقيت'));
      await tester.pumpAndSettle();
      DateTime firstAsr() => platform.schedules.last.prayers
          .firstWhere((p) => p.slot == PrayerSlot.asr)
          .time;
      final before = firstAsr();
      final plus = find.byTooltip('زيادة العصر');
      await tester.ensureVisible(plus);
      await tester.pumpAndSettle();
      for (var i = 0; i < 3; i++) {
        await tester.tap(plus);
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(seconds: 1));
      // Three quick taps are one change.
      expect(platform.schedules, hasLength(2));
      expect(firstAsr().difference(before), const Duration(minutes: 3));

      await returnFromSettings(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(platform.schedules, hasLength(3));
    });

    testWidgets('without a city there is nothing to ring', (tester) async {
      platform.permissions = FakeAdhanPlatform.permissionsWith(
        notifications: false,
      );
      await launch(tester, cityId: null);
      expect(platform.schedules, isEmpty);
      expect(platform.calls, contains('cancelSchedule'));
      expect(find.text('الأذان يحتاج إلى إذن'), findsNothing);
    });

    testWidgets('a missing permission is announced, then disappears', (
      tester,
    ) async {
      platform.permissions = FakeAdhanPlatform.permissionsWith(
        notifications: false,
        exactAlarms: false,
      );
      await launch(tester);
      await tester.tap(find.text('الأذان يحتاج إلى إذن'));
      await tester.pumpAndSettle();
      expect(screenTitle('الأذان'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.text('الإشعارات'))),
        TextDirection.rtl,
      );
      expect(find.text('مفعّل'), findsNWidgets(2));
      expect(find.text('مطلوب'), findsNWidgets(2));

      await tester.tap(find.widgetWithText(FilledButton, 'سماح'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'تفعيل'));
      await tester.pumpAndSettle();
      expect(
        platform.calls,
        containsAllInOrder([
          'askNotificationPermission',
          'openExactAlarmSettings',
        ]),
      );

      platform.permissions = FakeAdhanPlatform.permissionsWith();
      await returnFromSettings(tester);
      expect(find.text('مفعّل'), findsNWidgets(4));
      await tester.tap(tabLabel('اليوم'));
      await tester.pumpAndSettle();
      expect(find.text('الأذان يحتاج إلى إذن'), findsNothing);
    });

    testWidgets('warns that a test can be late without exact alarms', (
      tester,
    ) async {
      platform.permissions = FakeAdhanPlatform.permissionsWith(
        exactAlarms: false,
      );
      await launch(tester);
      await openAdhan(tester);
      await scrollAndTap(tester, find.textContaining('قد تتأخر التجربة'));
      expect(find.textContaining('أقفل الشاشة لترى'), findsNothing);
    });

    testWidgets('voices that can ring come first, the others wait closed', (
      tester,
    ) async {
      platform.permissions = FakeAdhanPlatform.permissionsWith();
      await launch(tester);
      await openAdhan(tester);
      expect(find.text('مدمج · جاهز'), findsNWidgets(2));
      expect(find.byTooltip('استمع: أذان الحرم المكي'), findsOneWidget);
      final others = find.text('مشايخ بلا تسجيل مرفق');
      final button = find.text('اختيار صوت شيخ من جهازك (MP3)');
      double top(Finder finder) => tester.getTopLeft(finder).dy;
      expect(top(find.text('القارئ عاقب عزيز')), lessThan(top(button)));
      expect(top(button), lessThan(top(others)));
      const silent = [
        'الشيخ عبد الباسط عبد الصمد',
        'الشيخ مشاري راشد العفاسي',
        'الشيخ سيد النقشبندي',
        'الشيخ محمد رفعت',
      ];
      for (final name in silent) {
        expect(find.text(name), findsNothing);
      }
      await scrollAndTap(tester, others);
      await tester.pumpAndSettle();
      for (final name in silent) {
        expect(find.text(name), findsOneWidget);
        expect(find.byTooltip('استمع: $name'), findsNothing);
      }
    });

    testWidgets('a file added to the build is all a voice needs', (
      tester,
    ) async {
      platform
        ..permissions = FakeAdhanPlatform.permissionsWith()
        ..bundledVoices = {Muadhin.aaqib, Muadhin.abdelbasset};
      await launch(tester);
      await openAdhan(tester);
      expect(find.text('مدمج · جاهز'), findsNWidgets(2));
      const name = 'الشيخ عبد الباسط عبد الصمد';
      expect(find.byTooltip('استمع: $name'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(name)).dy,
        lessThan(tester.getTopLeft(find.text('القارئ عاقب عزيز')).dy),
      );
    });

    testWidgets('new users start with the first bundled voice', (tester) async {
      platform.permissions = FakeAdhanPlatform.permissionsWith();
      final preferences = await launch(tester, onboarded: false);
      expect(preferences.muadhin, Muadhin.makkah);
      expect(preferences.hasMuadhin, isTrue);
    });

    testWidgets('an update changes no voice, chosen or not', (tester) async {
      platform.permissions = FakeAdhanPlatform.permissionsWith();
      final preferences = await launch(tester);
      expect(preferences.muadhin, Muadhin.aaqib);
      expect(platform.schedules.last.muadhin, Muadhin.aaqib);
    });

    testWidgets('a chosen voice stays, also when its file is gone', (
      tester,
    ) async {
      platform.permissions = FakeAdhanPlatform.permissionsWith();
      final preferences = await launch(
        tester,
        stored: {PreferenceKeys.muadhinId: 'refaat'},
      );
      await openAdhan(tester);
      expect(preferences.muadhin, Muadhin.refaat);
      expect(find.text('الشيخ محمد رفعت'), findsOneWidget);
      expect(find.textContaining('فيرن صوت آخر'), findsOneWidget);
    });

    testWidgets('a bundled voice can be chosen and previewed', (tester) async {
      platform.permissions = FakeAdhanPlatform.permissionsWith();
      final preferences = await launch(tester);
      await openAdhan(tester);
      await scrollAndTap(tester, find.text('أذان الحرم المكي'));
      await tester.pumpAndSettle();
      expect(preferences.muadhin, Muadhin.makkah);

      final play = find.byTooltip('استمع: القارئ عاقب عزيز');
      final stop = find.byTooltip('إيقاف التجربة');
      await scrollAndTap(tester, play);
      await tester.pumpAndSettle();
      expect(platform.calls, contains('previewAdhan aaqib'));
      expect(stop, findsOneWidget);
      platform.endPreview();
      await tester.pumpAndSettle();
      expect(stop, findsNothing);

      await tester.tap(play);
      await tester.pumpAndSettle();
      platform.calls.clear();
      await tester.tap(find.byType(BackButton).hitTestable());
      await tester.pumpAndSettle();
      expect(platform.calls, contains('stopPreview'));
    });

    testWidgets('a voice is downloaded, played, and deleted again', (
      tester,
    ) async {
      platform.permissions = FakeAdhanPlatform.permissionsWith();
      final downloads = FakeDownloads();
      final storage = createTestStorage();
      final preferences = await launch(
        tester,
        downloads: downloads,
        storage: storage,
        stored: {
          PreferenceKeys.adhanVoiceLinks: '{"refaat":"https://x.org/a.mp3"}',
        },
      );
      await openAdhan(tester);
      final file = File('${storage.path}/adhan_voices/refaat.mp3');
      final start = find.byTooltip('تحميل: الشيخ محمد رفعت');
      await scrollAndTap(tester, start);
      await tester.pump();
      downloads.report(50, 100);
      await tester.pumpAndSettle();
      expect(find.text('جارٍ التحميل ٥٠٪'), findsOneWidget);
      await tester.tap(find.byTooltip('إلغاء التحميل'));
      await tester.pumpAndSettle();
      expect(start, findsOneWidget);

      await tester.tap(start);
      await tester.pump();
      downloads.fail(AppFailureKind.invalidData);
      await tester.pumpAndSettle();
      expect(find.textContaining('ليس تسجيلًا صالحًا'), findsOneWidget);

      // Tapping the voice itself chooses it, once it can ring.
      final name = find.text('الشيخ محمد رفعت');
      await tester.ensureVisible(name);
      await tester.pumpAndSettle();
      await tester.tap(name);
      await tester.pump();
      expect(preferences.muadhin, Muadhin.aaqib);
      downloads.succeed();
      await tester.pumpAndSettle();
      expect(downloads.requested.last.host, 'x.org');
      expect(file.existsSync(), isTrue);
      expect(find.textContaining('محمّل، '), findsOneWidget);
      expect(preferences.muadhin, Muadhin.refaat);

      final delete = find.byTooltip('حذف الملف: الشيخ محمد رفعت');
      await tester.ensureVisible(delete);
      await tester.pumpAndSettle();
      await tester.tap(delete);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'حذف'));
      await tester.pumpAndSettle();
      expect(file.existsSync(), isFalse);
      // The adhan must not depend on a file that is gone.
      expect(preferences.muadhin, Muadhin.makkah);
    });

    testWidgets('a link of the user is checked, kept and used', (tester) async {
      platform.permissions = FakeAdhanPlatform.permissionsWith();
      final downloads = FakeDownloads();
      final preferences = await launch(tester, downloads: downloads);
      await openAdhan(tester);
      await scrollAndTap(tester, find.text('مشايخ بلا تسجيل مرفق'));
      await tester.pumpAndSettle();
      await scrollAndTap(tester, find.byTooltip('إضافة رابط: الشيخ محمد رفعت'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'http://x.org/a.mp3');
      await tester.tap(find.text('حفظ الرابط'));
      await tester.pumpAndSettle();
      expect(find.textContaining('يجب أن يبدأ الرابط'), findsOneWidget);
      expect(downloads.requested, isEmpty);

      const link = 'https://example.org/refaat.mp3';
      await tester.enterText(find.byType(TextField), link);
      await tester.tap(find.text('حفظ الرابط'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(downloads.requested.single, Uri.parse(link));
      expect(preferences.adhanVoiceLinks, {'refaat': link});
      downloads.succeed();
      await tester.pumpAndSettle();
      expect(find.textContaining('محمّل، '), findsOneWidget);
      expect(preferences.muadhin, Muadhin.refaat);
    });

    testWidgets('a sound from the phone is selected, and can go again', (
      tester,
    ) async {
      platform
        ..permissions = FakeAdhanPlatform.permissionsWith()
        ..nextPick = const Err(AppFailure(AppFailureKind.invalidData));
      final preferences = await launch(tester);
      await openAdhan(tester);
      final pick = find.text('اختيار صوت شيخ من جهازك (MP3)');
      await scrollAndTap(tester, pick);
      await tester.pumpAndSettle();
      expect(find.textContaining('لا يمكن تشغيل هذا الملف'), findsOneWidget);
      expect(preferences.muadhin, Muadhin.aaqib);

      platform.nextPick = const Ok('أذان جدي');
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await scrollAndTap(tester, pick);
      await tester.pumpAndSettle();
      expect(find.text('أذان جدي'), findsOneWidget);
      expect(preferences.muadhin, Muadhin.custom);
      await tester.pump(const Duration(seconds: 1));
      expect(platform.schedules.last.muadhin, Muadhin.custom);

      await scrollAndTap(tester, find.byTooltip('حذف الصوت'));
      await tester.pumpAndSettle();
      expect(find.text('أذان جدي'), findsNothing);
      expect(preferences.muadhin, Muadhin.makkah);
    });

    testWidgets('reminder, silent mode and tests reach the native side', (
      tester,
    ) async {
      platform.permissions = FakeAdhanPlatform.permissionsWith();
      final preferences = await launch(tester);
      await openAdhan(tester);
      await scrollAndTap(tester, find.text('تنبيه قبل الأذان'));
      await tester.pumpAndSettle();
      await scrollAndTap(tester, find.text('٢٠ دقيقة'));
      await tester.pumpAndSettle();
      await scrollAndTap(tester, find.text('احترام الوضع الصامت للهاتف'));
      await tester.pumpAndSettle();
      expect(preferences.preAdhanMinutes, 20);
      await tester.pump(const Duration(seconds: 1));
      expect(platform.schedules.last.preAdhanMinutes, 20);
      expect(platform.schedules.last.respectSilentMode, isTrue);

      await scrollAndTap(tester, find.text('جرّب الأذان بعد ١٠ ثواني'));
      await tester.pumpAndSettle();
      expect(find.textContaining('أقفل الشاشة الآن'), findsOneWidget);
      expect(platform.calls, contains('scheduleSingleTest 10'));
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await scrollAndTap(tester, find.text('جرّب تنبيه ما قبل الأذان'));
      await tester.pumpAndSettle();
      expect(platform.calls, contains('scheduleTestPreAdhanReminder 5'));
    });

    testWidgets('onboarding offers notifications with a reason', (
      tester,
    ) async {
      platform.permissions = FakeAdhanPlatform.permissionsWith(
        notifications: false,
      );
      await launch(tester, cityId: null, onboarded: false);
      await tester.tap(find.widgetWithText(ActionChip, 'القاهرة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
      expect(find.textContaining('نحتاج إذن الإشعارات'), findsOneWidget);
      platform.permissions = FakeAdhanPlatform.permissionsWith();
      await tester.tap(find.text('السماح بالإشعارات'));
      await tester.pumpAndSettle();
      expect(find.textContaining('نحتاج إذن الإشعارات'), findsNothing);
      await tester.tap(find.text('ابدأ'));
      await tester.pumpAndSettle();
      expect(screenTitle('اليوم'), findsOneWidget);
    });

    group('GPS', () {
      final tile = find.text('تحديد موقعي تلقائيًا');

      Future<PreferencesService> openPicker(WidgetTester tester) async {
        final preferences = await launch(tester);
        await tester.tap(tabLabel('المواقيت'));
        await tester.pumpAndSettle();
        await scrollAndTap(tester, find.byIcon(Icons.location_city_outlined));
        await tester.pumpAndSettle();
        return preferences;
      }

      testWidgets('names the nearest city and schedules at once', (
        tester,
      ) async {
        platform.nextLocation = const Ok(
          DeviceLocation(latitude: 21.40, longitude: 39.85),
        );
        final preferences = await openPicker(tester);
        await tester.tap(tile);
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 1));
        expect(tile, findsNothing);
        expect(find.textContaining('مكة'), findsWidgets);
        expect(preferences.cityId, isNull);
        expect((preferences.gpsLat, preferences.gpsLng), (21.40, 39.85));
        expect(preferences.gpsCountryCode, 'SA');
        expect(preferences.calcMethod, CalcMethod.ummAlQura);
        expect(platform.schedules.last.city, contains('مكة'));
      });

      testWidgets('far from every city it shows the coordinates', (
        tester,
      ) async {
        platform.nextLocation = const Ok(
          DeviceLocation(latitude: -10.5, longitude: -140.25),
        );
        final preferences = await openPicker(tester);
        final method = preferences.calcMethod;
        await tester.tap(tile);
        await tester.pumpAndSettle();
        expect(find.textContaining('موقعك ('), findsWidgets);
        expect(preferences.calcMethod, method);
      });

      testWidgets('explains a refusal and offers to switch location on', (
        tester,
      ) async {
        final preferences = await openPicker(tester);
        await tester.tap(tile);
        await tester.pumpAndSettle();
        expect(find.textContaining('لم يُسمح بالموقع'), findsOneWidget);
        expect(preferences.cityId, 1);

        platform.nextLocation = const Err(
          AppFailure(AppFailureKind.serviceDisabled),
        );
        await tester.tap(tile);
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('اضغط هنا لتشغيله'));
        await tester.pumpAndSettle();
        expect(platform.calls, contains('openLocationSettings'));
        expect(find.textContaining('اضغط هنا لتشغيله'), findsNothing);
      });
    });
  });
}
