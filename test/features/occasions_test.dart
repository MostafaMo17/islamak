import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/storage/preference_keys.dart';
import 'package:sakina/core/utils/hijri_formatter.dart';
import 'package:sakina/features/prayer_times/application/islamic_occasions.dart';

import '../helpers/launch_app.dart';
import '../helpers/test_environment.dart';

void main() {
  // 21 Rajab 1448.
  final today = DateTime(2026, 12, 30);

  test('lists every occasion once, the nearest first', () {
    final upcoming = upcomingOccasions(today, offsetDays: 0);
    expect(upcoming.map((u) => u.occasion), [
      IslamicOccasion.ramadan,
      IslamicOccasion.eidAlFitr,
      IslamicOccasion.arafah,
      IslamicOccasion.eidAlAdha,
      IslamicOccasion.newYear,
      IslamicOccasion.ashura,
      IslamicOccasion.mawlid,
    ]);
    // Umm al-Qura: 1 Ramadan 1448 is 8 February 2027.
    expect(upcoming.first.date, DateTime(2027, 2, 8));
    expect(upcoming.first.daysLeft, 40);
  });

  test("moves with the user's correction, from -2 to +2", () {
    for (var offset = -2; offset <= 2; offset++) {
      final upcoming = upcomingOccasions(today, offsetDays: offset);
      expect(upcoming, hasLength(IslamicOccasion.values.length));
      expect(upcoming.first.daysLeft, 40 - offset);
      for (final next in upcoming) {
        final hijri = HijriFormatter.fromGregorian(
          next.date,
          offsetDays: offset,
        );
        expect(hijri.month, next.occasion.month);
        expect(hijri.day, next.occasion.day);
        expect(
          DateTime.utc(
            next.date.year,
            next.date.month,
            next.date.day,
          ).difference(DateTime.utc(2026, 12, 30)).inDays,
          next.daysLeft,
        );
      }
    }
  });

  test('none is missing on any day of three years', () {
    for (var i = 0; i < 1100; i += 3) {
      final day = DateTime(2026, 12, 30 + i);
      for (final offset in [-2, 0, 2]) {
        final upcoming = upcomingOccasions(day, offsetDays: offset);
        expect(upcoming, hasLength(IslamicOccasion.values.length));
        expect(upcoming.first.daysLeft, inInclusiveRange(0, 170));
      }
    }
  });

  group('in the app', () {
    late AppDatabase database;

    setUp(() async {
      database = createTestDatabase();
      await seedBundledContent(database);
    });
    tearDown(() => database.close());

    Future<void> launchOn(
      WidgetTester tester,
      DateTime now, {
      int offsetDays = 0,
    }) async {
      await launchApp(
        tester,
        database: database,
        clock: () => now,
        preferences: {
          PreferenceKeys.cityId: 1,
          PreferenceKeys.hijriOffsetDays: offsetDays,
        },
      );
      await skipDedication(tester);
    }

    testWidgets('the home screen mentions it only during the last month', (
      tester,
    ) async {
      await launchOn(tester, DateTime.utc(2026, 12, 30, 11));
      expect(find.textContaining('رمضان المبارك'), findsNothing);
    });

    testWidgets('home shows the days left, with the correction', (
      tester,
    ) async {
      await launchOn(tester, DateTime.utc(2027, 2, 6, 11), offsetDays: 1);
      final card = find.text('رمضان المبارك غدًا');
      await tester.scrollUntilVisible(card, 200);
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      expect(card, findsOneWidget);
      expect(find.textContaining('وفق الرؤية الشرعية'), findsOneWidget);
    });

    testWidgets('prayer times list the next ones and the silent tip', (
      tester,
    ) async {
      await launchOn(tester, DateTime.utc(2026, 12, 30, 11));
      await tester.tap(tabLabel('المواقيت'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('يوم عرفة'), 200);
      expect(find.text('رمضان المبارك'), findsOneWidget);
      expect(find.text('الاثنين، ٨/٢/٢٠٢٧ م'), findsOneWidget);
      expect(find.text('بعد ٤٠ يومًا'), findsOneWidget);

      await scrollAndTap(tester, find.text('نصيحة: صامت وقت الصلاة'));
      await tester.pumpAndSettle();
      expect(find.textContaining('عدم الإزعاج'), findsWidgets);
    });
  });
}
