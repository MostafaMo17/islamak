import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/features/tracker/data/drift_tracker_repository.dart';
import 'package:sakina/features/tracker/domain/worship_log.dart';

import '../helpers/launch_app.dart';
import '../helpers/test_environment.dart';

void main() {
  const allPrayers = WorshipLog({
    WorshipMark.fajr,
    WorshipMark.dhuhr,
    WorshipMark.asr,
    WorshipMark.maghrib,
    WorshipMark.isha,
  });
  final today = DateTime(2027, 1, 3);
  DateTime ago(int days) => DateTime(2027, 1, 3 - days);

  group('streak', () {
    test('counts complete days back from today, across a new year', () {
      expect(streakOf(const {}, today), 0);
      expect(streakOf({today: allPrayers}, today), 1);
      expect(
        streakOf({for (var i = 0; i < 5; i++) ago(i): allPrayers}, today),
        5,
      );
    });

    test('a day that is not over yet does not break it', () {
      final logs = {
        today: const WorshipLog({WorshipMark.fajr}),
        ago(1): allPrayers,
        ago(2): allPrayers,
        ago(4): allPrayers,
      };
      expect(streakOf(logs, today), 2);
    });

    test('needs the five prayers, nothing more', () {
      const almost = WorshipLog({
        WorshipMark.fajr,
        WorshipMark.dhuhr,
        WorshipMark.asr,
        WorshipMark.maghrib,
        WorshipMark.wird,
        WorshipMark.adhkarMorning,
        WorshipMark.adhkarEvening,
      });
      expect(streakOf({today: almost}, today), 0);
    });
  });

  test('every mark has its own column and leaves the others alone', () async {
    final database = createTestDatabase();
    addTearDown(database.close);
    final repository = DriftTrackerRepository(
      database.trackerDao,
      () => DateTime(2027, 1, 3, 9),
    );
    final expected = <WorshipMark>{};
    for (final mark in WorshipMark.values) {
      await repository.setMark(today, mark, isDone: true);
      expected.add(mark);
      final logs = await repository.watchLogs().first;
      expect(logs.keys, [today]);
      expect(logs[today]!.marks, expected);
    }
    await repository.setMark(today, WorshipMark.asr, isDone: false);
    await repository.setMark(ago(3), WorshipMark.wird, isDone: true);
    final logs = await repository.watchLogs().first;
    expect(logs[today]!.marks, isNot(contains(WorshipMark.asr)));
    expect(logs[today]!.marks, hasLength(WorshipMark.values.length - 1));
    expect(logs[ago(3)]!.marks, {WorshipMark.wird});
  });

  group('screen', () {
    late AppDatabase database;

    setUp(() async {
      database = createTestDatabase();
      await seedBundledContent(database);
    });
    tearDown(() => database.close());

    Future<void> tapMark(WidgetTester tester, String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    testWidgets('ticks today, an earlier day, and shows up elsewhere', (
      tester,
    ) async {
      final haptics = RecordingHaptics();
      await launchApp(
        tester,
        database: database,
        haptics: haptics,
        clock: () => DateTime(2027, 1, 3, 13),
      );
      await skipDedication(tester);
      // Nothing about it for someone who does not use it.
      expect(find.textContaining('صلوات اليوم'), findsNothing);

      await tester.tap(tabLabel('الزاد'));
      await tester.pumpAndSettle();
      await scrollAndTap(tester, find.text('متابعة العبادة'));
      await tester.pumpAndSettle();
      expect(screenTitle('متابعة العبادة'), findsOneWidget);
      expect(find.text('ابدأ بما تيسّر، وكل صلاة خير.'), findsOneWidget);

      haptics.events.clear();
      for (final mark in WorshipMark.prayers) {
        await tapMark(tester, mark.labelAr);
      }
      expect(find.text('يوم كامل، تقبّل الله منك.'), findsOneWidget);
      expect(haptics.events, List.filled(5, 'light'));

      // Yesterday, which 3 January 2027 (a Sunday) makes a Saturday.
      await tester.tap(find.text('سبت'));
      await tester.pumpAndSettle();
      expect(find.text('صلوات السبت'), findsOneWidget);
      for (final mark in WorshipMark.prayers) {
        await tapMark(tester, mark.labelAr);
      }
      expect(find.text('يومان متتاليان، تقبّل الله منك.'), findsOneWidget);
      await tapMark(tester, 'العصر');
      expect(find.text('يوم كامل، تقبّل الله منك.'), findsOneWidget);

      await tester.tap(tabLabel('اليوم'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('صلوات اليوم: ٥ / ٥'));
      await tester.pumpAndSettle();
      expect(screenTitle('متابعة العبادة'), findsOneWidget);
    });
  });
}
