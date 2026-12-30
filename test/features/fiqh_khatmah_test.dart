import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/mushaf_layout.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/features/fiqh/application/fiqh_providers.dart';
import 'package:sakina/features/khatmah/application/khatmah_controller.dart';
import 'package:sakina/features/khatmah/domain/khatmah_plan.dart';
import 'package:sakina/features/khatmah/domain/khatmah_progress.dart';
import 'package:sakina/shared/widgets/library_filter_bar.dart';

import '../helpers/launch_app.dart';
import '../helpers/test_environment.dart';

void main() {
  late AppDatabase database;
  late DateTime now;

  setUp(() async {
    now = DateTime(2027, 1, 1, 9);
    database = createTestDatabase();
    await seedBundledContent(database);
  });
  tearDown(() => database.close());

  ProviderContainer container() {
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('fiqh covers the topics and supports search and favourites', () async {
    final repository = container().read(fiqhRepositoryProvider);
    final all = await repository.watchEntries().first;
    expect(
      {for (final entry in all) entry.category},
      {
        'الطهارة والوضوء',
        'التيمم',
        'الصلاة',
        'سجود السهو',
        'صلاة المسافر',
        'الزكاة',
        'الصيام',
      },
    );
    expect(
      filterFiqh(
        all,
        const LibraryFilter(query: 'المَسْح على الخفين'),
      ).first.title,
      'المسح على الخفين',
    );
    await repository.setFavorite(all.last.id, isFavorite: true);
    final updated = await repository.watchEntries().first;
    expect(
      filterFiqh(updated, const LibraryFilter(favoritesOnly: true)).single.id,
      all.last.id,
    );
  });

  group('KhatmahProgress', () {
    KhatmahProgress on(int day, {int page = 1, int days = 30, int juz = 1}) =>
        KhatmahProgress(
          KhatmahPlan(
            id: 'p',
            title: '',
            startDate: DateTime(2027, 3, 1, 22),
            targetDays: days,
            startJuz: juz,
            currentPage: page,
          ),
          DateTime(2027, 3, day),
        );

    test('the juz table covers the Mushaf in order', () {
      const pages = MushafLayout.juzStartPages;
      expect(pages, hasLength(30));
      expect(pages.first, 1);
      expect(pages, [...pages]..sort());
      expect(pages.last, lessThan(MushafLayout.lastPage));
    });

    test('spreads 604 pages evenly over the days', () {
      expect(on(1).todayPages, (first: 1, last: 20));
      expect(on(2, page: 21).todayPages, (first: 21, last: 40));
      expect(on(30, page: 584).todayPages, (first: 584, last: 604));
      for (final days in [7, 15, 30, 60, 604]) {
        var page = 1;
        for (var day = 1; day <= days; day++) {
          final progress = KhatmahProgress(
            KhatmahPlan(
              id: 'p',
              title: '',
              startDate: DateTime(2027),
              targetDays: days,
              startJuz: 1,
              currentPage: page,
            ),
            DateTime(2027, 1, day),
          );
          expect(progress.status, KhatmahStatus.onTrack);
          final today = progress.todayPages!;
          expect(today.last - today.first + 1, closeTo(604 / days, 1));
          page = today.last + 1;
        }
        expect(page, 605, reason: '$days days');
      }
    });

    test('starts from the first page of the chosen juz', () {
      final progress = on(1, juz: 30, page: 582, days: 7);
      expect(progress.plan.totalPages, 23);
      expect(progress.fraction, 0);
      expect(progress.todayPages, (first: 582, last: 584));
    });

    test('knows behind, on track and ahead', () {
      expect(on(1).status, KhatmahStatus.onTrack);
      expect(on(1, page: 21).status, KhatmahStatus.onTrack);
      expect(on(1, page: 21).todayPages, isNull);
      expect(on(1, page: 22).status, KhatmahStatus.ahead);
      expect(on(3, page: 21).status, KhatmahStatus.behind);
      expect(on(3, page: 21).todayPages, (first: 21, last: 60));
    });

    test('after the last day everything left is due', () {
      final late = KhatmahProgress(on(1, page: 500).plan, DateTime(2027, 5));
      expect(late.dayNumber, 62);
      expect(late.status, KhatmahStatus.behind);
      expect(late.todayPages, (first: 500, last: 604));
    });
  });

  test('plans run one at a time and end in the history', () async {
    final scope = container();
    final repository = scope.read(khatmahRepositoryProvider);
    final controller = scope.read(khatmahControllerProvider.notifier);
    await controller.start(title: 'الأولى', targetDays: 30, startJuz: 1);
    await controller.start(title: 'الثانية', targetDays: 7, startJuz: 30);
    final plan = (await repository.watchActivePlan().first)!;
    expect((plan.title, plan.currentPage), ('الثانية', 582));

    await controller.readUpTo(plan, 590);
    expect((await repository.watchActivePlan().first)!.currentPage, 591);
    await controller.restorePage(plan);
    expect((await repository.watchActivePlan().first)!.currentPage, 582);

    await controller.readUpTo(plan, 604);
    expect(await repository.watchActivePlan().first, isNull);
    final past = await repository.watchPastPlans().first;
    expect(past, hasLength(2));
    expect(past.where((p) => p.completedAt != null).single.title, 'الثانية');
  });

  group('screens', () {
    Future<void> openZad(WidgetTester tester, String title) async {
      await launchApp(tester, database: database, clock: () => now);
      await skipDedication(tester);
      await tester.tap(tabLabel('الزاد'));
      await tester.pumpAndSettle();
      await scrollAndTap(tester, find.text(title));
      await tester.pumpAndSettle();
    }

    testWidgets('fiqh shows its disclaimer and opens an entry', (tester) async {
      await openZad(tester, 'الفقه المبسط');
      expect(find.textContaining('لا يغني عن سؤال أهل العلم'), findsOneWidget);
      await scrollAndTap(tester, find.text('فروض الوضوء'));
      await tester.pumpAndSettle();
      expect(find.textContaining('غسل الوجه'), findsOneWidget);
    });

    testWidgets('creates a khatmah, records today and can undo', (
      tester,
    ) async {
      await openZad(tester, 'خطة الختمة');
      await tester.tap(find.text('ابدأ ختمة جديدة'));
      await tester.pumpAndSettle();
      expect(find.text('نحو ٢١ صفحة كل يوم'), findsOneWidget);
      await tester.tap(find.text('مدة أخرى'));
      await tester.pumpAndSettle();
      final start = find.widgetWithText(FilledButton, 'ابدأ الختمة');
      expect(tester.widget<FilledButton>(start).onPressed, isNull);
      await tester.enterText(find.byType(TextField).last, '10');
      await tester.pumpAndSettle();
      await tester.ensureVisible(start);
      await tester.pumpAndSettle();
      await tester.tap(start);
      await tester.pumpAndSettle();

      final today = find.text('ورد اليوم: ص ١ – ص ٦٠');
      expect(today, findsOneWidget);
      expect(Directionality.of(tester.element(today)), TextDirection.rtl);
      await tester.tap(find.text('أتممت ورد اليوم'));
      await tester.pumpAndSettle();
      expect(today, findsNothing);
      await tester.tap(find.text('تراجع'));
      await tester.pumpAndSettle();
      expect(today, findsOneWidget);

      await tester.tap(find.text('افتح في المصحف'));
      await tester.pumpAndSettle();
      expect(screenTitle('المصحف'), findsOneWidget);
    });
  });
}
