import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/storage/preference_keys.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/features/adhkar/presentation/widgets/dua_card.dart';
import 'package:sakina/features/home/domain/home_shortcut.dart';
import 'package:sakina/features/prayer_times/presentation/widgets/prayer_timeline.dart';

import '../helpers/launch_app.dart';
import '../helpers/test_environment.dart';

void main() {
  late AppDatabase database;
  late DateTime now;

  setUp(() async {
    database = createTestDatabase();
    await seedBundledContent(database);
    // Wednesday 13:00 in Cairo: Dhuhr has started, Asr is at 14:46.
    now = DateTime.utc(2026, 12, 30, 11);
  });
  tearDown(() => database.close());

  /// City 1 is Cairo.
  Future<PreferencesService> launch(
    WidgetTester tester, {
    int? cityId = 1,
    Map<String, Object> preferences = const {},
    Size size = const Size(360, 780),
  }) async {
    final store = await launchApp(
      tester,
      database: database,
      clock: () => now,
      size: size,
      preferences: {PreferenceKeys.cityId: ?cityId, ...preferences},
    );
    await skipDedication(tester);
    return store;
  }

  Future<void> advance(WidgetTester tester, Duration duration) async {
    now = now.add(duration);
    await tester.pump(duration);
    await tester.pump();
  }

  Future<void> openPrayerTimes(WidgetTester tester) async {
    await tester.tap(tabLabel('المواقيت'));
    await tester.pumpAndSettle();
  }

  group('home', () {
    testWidgets('shows the next prayer, city and Hijri date', (tester) async {
      await launch(tester);
      final prayer = find.text('صلاة العصر');
      expect(prayer, findsOneWidget);
      expect(Directionality.of(tester.element(prayer)), TextDirection.rtl);
      expect(find.text('٢:٤٦ م'), findsOneWidget);
      expect(find.text('القاهرة'), findsOneWidget);
      expect(find.text('الأربعاء ٢١ رجب ١٤٤٨ هـ'), findsOneWidget);
    });

    testWidgets('counts down every second and moves on by itself', (
      tester,
    ) async {
      await launch(tester);
      expect(find.text('٠١:٤٦:٠٠'), findsOneWidget);
      await advance(tester, const Duration(seconds: 1));
      expect(find.text('٠١:٤٥:٥٩'), findsOneWidget);
      await advance(tester, const Duration(hours: 1, minutes: 45, seconds: 58));
      expect(find.text('٠٠:٠٠:٠١'), findsOneWidget);
      await advance(tester, const Duration(seconds: 1));
      expect(find.text('صلاة المغرب'), findsOneWidget);
    });

    testWidgets('stops ticking in the background and catches up after', (
      tester,
    ) async {
      await launch(tester);
      final binding = tester.binding;
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        binding.handleAppLifecycleStateChanged(state);
      }
      now = now.add(const Duration(minutes: 10));
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      expect(find.text('٠١:٣٦:٠٠'), findsOneWidget);
    });

    testWidgets('the hero opens the prayer times', (tester) async {
      await launch(tester);
      await tester.tap(find.text('صلاة العصر'));
      await tester.pumpAndSettle();
      expect(screenTitle('المواقيت'), findsOneWidget);
    });

    testWidgets('continues reading from the last page', (tester) async {
      await launch(tester, preferences: {PreferenceKeys.mushafLastPage: 293});
      expect(find.text('صفحة ٢٩٣'), findsOneWidget);
      await tester.tap(find.text('أكمل وردك'));
      await tester.pumpAndSettle();
      expect(screenTitle('المصحف'), findsOneWidget);
    });

    testWidgets('has a dua for the day, and Surah al-Kahf on Fridays', (
      tester,
    ) async {
      await launch(tester);
      expect(find.text('سورة الكهف'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('دعاء اليوم'),
        200,
        scrollable: find.byType(Scrollable).hitTestable().first,
      );
      expect(find.byType(DuaCard), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      now = DateTime.utc(2027, 1, 1, 11);
      await launch(tester);
      expect(find.text('سورة الكهف'), findsOneWidget);
    });

    testWidgets('without a city it offers to choose one', (tester) async {
      final preferences = await launch(tester, cityId: null);
      await tester.tap(find.text('اختيار المدينة'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'قنا');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'قنا'));
      await tester.pumpAndSettle();
      expect(preferences.cityId, isNotNull);
      expect(find.text('قنا'), findsOneWidget);
      expect(find.text('صلاة العصر'), findsOneWidget);
    });

    testWidgets('fits a small phone with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await launch(tester, size: const Size(320, 560));
      await openPrayerTimes(tester);
      await tester.tap(find.byTooltip('إعدادات المواقيت'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  test('the first shortcut follows the time of day', () {
    HomeShortcut at(int hour) =>
        homeShortcutsAt(DateTime(2026, 12, 30, hour)).first;
    expect(at(3), HomeShortcut.adhkar);
    expect(at(4), HomeShortcut.morningAdhkar);
    expect(at(11), HomeShortcut.morningAdhkar);
    expect(at(12), HomeShortcut.adhkar);
    expect(at(15), HomeShortcut.eveningAdhkar);
    expect(at(23), HomeShortcut.eveningAdhkar);
    expect(homeShortcutsAt(DateTime(2026, 12, 30)), hasLength(4));
  });

  group('prayer times screen', () {
    testWidgets('lists the day and marks the current and next prayer', (
      tester,
    ) async {
      await launch(tester);
      await openPrayerTimes(tester);
      final timeline = find.byType(PrayerTimeline);
      await tester.ensureVisible(timeline);
      await tester.pumpAndSettle();
      Finder inTimeline(String text) =>
          find.descendant(of: timeline, matching: find.text(text));
      for (final slot in PrayerSlot.values) {
        expect(inTimeline(slot.labelAr), findsOneWidget);
      }
      expect(inTimeline('٥:١٨ ص'), findsOneWidget);
      expect(inTimeline('٦:٢٨ م'), findsOneWidget);

      Rect rowOf(String text) => tester.getRect(inTimeline(text));
      expect(
        rowOf('الآن').top,
        inInclusiveRange(rowOf('الظهر').top, rowOf('العصر').top),
      );
      expect(
        rowOf('التالية').top,
        inInclusiveRange(rowOf('العصر').top, rowOf('المغرب').top),
      );
    });

    testWidgets('mutes one adhan and remembers it', (tester) async {
      final preferences = await launch(tester);
      await openPrayerTimes(tester);
      await scrollAndTap(tester, find.byTooltip('كتم أذان الفجر'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('تفعيل أذان الفجر'), findsOneWidget);
      expect(preferences.adhanEnabled(PrayerSlot.fajr), isFalse);
      expect(preferences.adhanEnabled(PrayerSlot.dhuhr), isTrue);
      expect(find.byTooltip('كتم أذان الشروق'), findsNothing);
    });

    testWidgets('settings change both tabs at once and can be reset', (
      tester,
    ) async {
      final preferences = await launch(tester);
      await openPrayerTimes(tester);
      await tester.tap(find.byTooltip('إعدادات المواقيت'));
      await tester.pumpAndSettle();

      Future<void> tapInSheet(Finder target) async {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tapInSheet(find.byTooltip('زيادة العصر'));
      await tapInSheet(find.byTooltip('زيادة العصر'));
      await tapInSheet(find.byTooltip('إنقاص التاريخ الهجري'));
      expect(preferences.prayerAdjustment(PrayerSlot.asr), 2);
      expect(preferences.hijriOffsetDays, -1);

      await tapInSheet(find.byTooltip('إنقاص التاريخ الهجري'));
      final lower = find.ancestor(
        of: find.byTooltip('إنقاص التاريخ الهجري'),
        matching: find.byType(IconButton),
      );
      expect(tester.widget<IconButton>(lower.first).onPressed, isNull);

      await tester.tapAt(const Offset(180, 10));
      await tester.pumpAndSettle();
      await tester.tap(tabLabel('اليوم'));
      await tester.pumpAndSettle();
      expect(find.text('٢:٤٨ م'), findsOneWidget);
      expect(find.text('٠١:٤٨:٠٠'), findsOneWidget);
      expect(find.text('الأربعاء ١٩ رجب ١٤٤٨ هـ'), findsOneWidget);

      await openPrayerTimes(tester);
      await tester.tap(find.byTooltip('إعدادات المواقيت'));
      await tester.pumpAndSettle();
      await tapInSheet(find.text('إعادة ضبط التعديلات'));
      expect(preferences.prayerAdjustment(PrayerSlot.asr), 0);
      expect(preferences.hijriOffsetDays, 0);
    });

    testWidgets('changes the method and the madhab', (tester) async {
      final preferences = await launch(tester);
      await openPrayerTimes(tester);
      await tester.tap(find.byTooltip('إعدادات المواقيت'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('الحنفي'));
      await tester.pumpAndSettle();
      expect(preferences.madhab, AsrMadhab.hanafi);

      await tester.tap(find.byType(DropdownButtonFormField<CalcMethod>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('أم القرى').last);
      await tester.pumpAndSettle();
      expect(preferences.calcMethod, CalcMethod.ummAlQura);
    });
  });
}
