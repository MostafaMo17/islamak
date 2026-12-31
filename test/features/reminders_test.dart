import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/reminder_kind.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';
import 'package:sakina/core/services/native_channel.dart';
import 'package:sakina/core/storage/preference_keys.dart';
import 'package:sakina/features/prayer_times/application/reminders_controller.dart';
import 'package:sakina/features/quran/presentation/quran_screen.dart';

import '../helpers/fake_adhan_platform.dart';
import '../helpers/launch_app.dart';
import '../helpers/test_environment.dart';

void main() {
  Map<ReminderKind, ReminderSetting> settingsWith(Set<ReminderKind> enabled) =>
      {
        for (final kind in ReminderKind.values)
          kind: (
            isEnabled: enabled.contains(kind),
            minutesOfDay: kind.defaultMinutes,
          ),
      };

  group('payload', () {
    test('has only what is turned on', () {
      expect(buildReminders(settingsWith({}), khatmahPage: 5), isEmpty);
      final all = buildReminders(
        settingsWith(ReminderKind.values.toSet()),
        khatmahPage: 233,
      );
      expect(
        {for (final reminder in all) reminder.id: reminder.route},
        {
          'friday': '/quran?ayah=18001',
          'morning_adhkar': '/zad/adhkar/morning',
          'evening_adhkar': '/zad/adhkar/evening',
          'khatmah': '/quran?page=233',
          'sadaqah': '/zad/sadaqah',
        },
      );
      final friday = all.first.toMap();
      expect(friday['minutesOfDay'], 600);
      // Friday in `java.util.Calendar`.
      expect(friday['dayOfWeek'], 6);
      expect(all[1].toMap()['dayOfWeek'], 0);
      expect(all[3].text, contains('٢٣٣'));
      expect(all.last.text, contains(AppConstants.dedicationName));
      expect(all.last.weekday, DateTime.friday);
    });

    test('there is no wird to remind of without a khatmah', () {
      expect(
        buildReminders(settingsWith({ReminderKind.khatmah}), khatmahPage: null),
        isEmpty,
      );
    });

    test('weekdays are those of java.util.Calendar', () {
      int dayOfWeek(int weekday) =>
          QuietReminder(
                id: '',
                title: '',
                text: '',
                route: '',
                minutesOfDay: 0,
                weekday: weekday,
              ).toMap()['dayOfWeek']!
              as int;
      expect(dayOfWeek(DateTime.sunday), 1);
      expect(dayOfWeek(DateTime.monday), 2);
      expect(dayOfWeek(DateTime.saturday), 7);
    });
  });

  testWidgets('goes through the native channel in both directions', (
    tester,
  ) async {
    const channel = MethodChannel(AppConstants.nativeChannel);
    final messenger = tester.binding.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return call.method == 'takeLaunchRoute' ? '/zad/sadaqah' : null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final service = MethodChannelAdhanSchedulerService(NativeChannel());
    addTearDown(service.dispose);

    await service.scheduleReminders(
      buildReminders(settingsWith({ReminderKind.friday}), khatmahPage: null),
    );
    final arguments = calls.single.arguments as Map;
    expect(
      (arguments['reminders'] as List).single,
      containsPair('id', 'friday'),
    );
    expect((await service.takeLaunchRoute()).valueOrNull, '/zad/sadaqah');

    final opened = service.openedRoutes.first;
    await messenger.handlePlatformMessage(
      channel.name,
      channel.codec.encodeMethodCall(
        const MethodCall('onOpenRoute', '/quran?page=3'),
      ),
      (_) {},
    );
    expect(await opened, '/quran?page=3');
  });

  group('in the app', () {
    late AppDatabase database;

    setUp(() async {
      database = createTestDatabase();
      await seedBundledContent(database);
    });
    tearDown(() => database.close());

    testWidgets('all are off until the user turns one on', (tester) async {
      final adhan = FakeAdhanPlatform();
      final store = await launchApp(tester, database: database, adhan: adhan);
      await skipDedication(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(adhan.reminders.last, isEmpty);

      await tester.tap(tabLabel('الزاد'));
      await tester.pumpAndSettle();
      await scrollAndTap(tester, find.text('الإعدادات'));
      await tester.pumpAndSettle();
      await scrollAndTap(tester, find.text('التذكيرات الهادئة'));
      await tester.pumpAndSettle();
      expect(screenTitle('التذكيرات الهادئة'), findsOneWidget);
      for (final toggle in tester.widgetList<Switch>(find.byType(Switch))) {
        expect(toggle.value, isFalse);
      }

      await tester.tap(find.text('يوم الجمعة'));
      await tester.pumpAndSettle();
      expect(adhan.calls, contains('askNotificationPermission'));
      expect(adhan.reminders.last.single.minutesOfDay, 600);
      expect(find.text('١٠:٠٠ ص'), findsOneWidget);
      expect(store.reminderEnabled(ReminderKind.friday), isTrue);

      // The wird has nothing to say without a khatmah.
      await tester.tap(find.text('ورد الختمة'));
      await tester.pumpAndSettle();
      expect(adhan.reminders.last.map((r) => r.id), ['friday']);
      await runWhilePumping(
        tester,
        () => database.khatmahDao.startPlan(
          KhatmahPlansCompanion.insert(
            id: 'k1',
            title: 'ختمة',
            startDate: DateTime(2027),
            targetDays: 30,
            currentPage: const Value(21),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(adhan.reminders.last.map((r) => r.id), ['friday', 'khatmah']);
      expect(adhan.reminders.last.last.route, '/quran?page=21');

      await tester.tap(find.text('يوم الجمعة'));
      await tester.pumpAndSettle();
      expect(adhan.reminders.last.map((r) => r.id), ['khatmah']);
    });

    testWidgets('the time can be changed', (tester) async {
      final adhan = FakeAdhanPlatform();
      final store = await launchApp(
        tester,
        database: database,
        adhan: adhan,
        preferences: {
          PreferenceKeys.reminderEnabled(ReminderKind.morningAdhkar): true,
        },
      );
      await skipDedication(tester);
      await tester.tap(tabLabel('الزاد'));
      await tester.pumpAndSettle();
      await scrollAndTap(tester, find.text('الإعدادات'));
      await tester.pumpAndSettle();
      await scrollAndTap(tester, find.text('التذكيرات الهادئة'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('وقت أذكار الصباح'));
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsOneWidget);
      Navigator.of(tester.element(find.byType(TimePickerDialog)))
          .pop(const TimeOfDay(hour: 5, minute: 30));
      await tester.pumpAndSettle();
      expect(find.text('٥:٣٠ ص'), findsOneWidget);
      expect(store.reminderMinutes(ReminderKind.morningAdhkar), 330);
      // Changes are collected for half a second.
      await tester.pump(const Duration(seconds: 1));
      expect(adhan.reminders.last.single.minutesOfDay, 330);
    });

    testWidgets('a tap that starts the app skips the dedication', (
      tester,
    ) async {
      final adhan = FakeAdhanPlatform()..launchRoute = '/zad/adhkar/evening';
      await launchApp(tester, database: database, adhan: adhan);
      await tester.pumpAndSettle();
      expect(screenTitle('أذكار المساء'), findsOneWidget);
    });

    testWidgets('every reminder opens an existing screen while the app runs', (
      tester,
    ) async {
      await tester.runAsync(
        () => importSyntheticQuran(database, {1: 7, 18: 110, 21: 3}),
      );
      final adhan = FakeAdhanPlatform();
      await launchApp(tester, database: database, adhan: adhan);
      await skipDedication(tester);

      adhan.openRoute('/zad/sadaqah');
      await tester.pumpAndSettle();
      expect(find.text(AppConstants.dedicationName), findsWidgets);
      adhan.openRoute('/zad/adhkar/morning');
      await tester.pumpAndSettle();
      expect(screenTitle('أذكار الصباح'), findsOneWidget);
      adhan.openRoute('/quran?ayah=18001');
      await tester.pumpAndSettle();
      expect(find.byType(QuranScreen), findsOneWidget);
      expect(find.textContaining('تجربة 18'), findsWidgets);
      // Twice in a row works too.
      adhan.openRoute('/quran?page=21');
      await tester.pumpAndSettle();
      expect(find.textContaining('تجربة 21'), findsWidgets);
    });
  });
}
