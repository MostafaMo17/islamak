import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/asset_paths.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_json_mappers.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/features/adhkar/application/adhkar_providers.dart';
import 'package:sakina/features/adhkar/application/duas_providers.dart';
import 'package:sakina/features/adhkar/domain/adhkar_models.dart';
import 'package:sakina/features/adhkar/presentation/widgets/dhikr_card.dart';
import 'package:sakina/shared/widgets/library_filter_bar.dart';

import '../helpers/launch_app.dart';
import '../helpers/test_environment.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase database;
  late RecordingHaptics haptics;
  late DateTime now;

  setUp(() async {
    now = DateTime(2027, 1, 1, 23, 50);
    haptics = RecordingHaptics();
    database = createTestDatabase();
    await seedBundledContent(database);
  });
  tearDown(() => database.close());

  Future<ProviderContainer> start() async {
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        clockProvider.overrideWithValue(() => now),
        hapticsServiceProvider.overrideWithValue(haptics),
        loadedPreferencesProvider.overrideWithValue(
          await createTestPreferences(),
        ),
      ],
    );
    await container.read(adhkarCountsProvider.future);
    return container;
  }

  group('bundled content', () {
    test('has the expected categories and valid entries', () async {
      final container = await start();
      final library = await container.read(adhkarLibraryProvider.future);
      expect(library.map((c) => c.slug), [
        'morning',
        'evening',
        'sleep',
        'after_prayer',
        'waking',
        'general',
      ]);
      for (final category in library) {
        expect(category.items, isNotEmpty, reason: category.slug);
        for (final dhikr in category.items) {
          expect(dhikr.repeatTarget, greaterThan(0));
        }
      }
      container.dispose();
    });

    test('names every Quran passage instead of quoting it', () {
      for (final path in [AssetPaths.adhkarJson, AssetPaths.duasJson]) {
        final json = jsonDecode(File(path).readAsStringSync()) as Json;
        final items = [
          for (final category in json['categories'] as List<Object?>? ?? [])
            ...(category! as Json)['items']! as List<Object?>,
          ...json['items'] as List<Object?>? ?? [],
        ].cast<Json>();
        final passages = items.where((item) => item.containsKey('quranRef'));
        expect(passages, isNotEmpty, reason: path);
        for (final item in passages) {
          expect(item['titleAr'], isNotNull, reason: '$path ${item['id']}');
          expect(item.containsKey('textAr'), isFalse);
        }
      }
    });

    test('an entry needs exactly one of text and passage', () {
      Json file(Json item) => {
        'items': [
          {'id': 1, 'category': 'عام', ...item},
        ],
      };
      expect(() => duasFromJson(file({})), throwsFormatException);
      expect(
        () => duasFromJson(
          file({
            'textAr': 'نص',
            'quranRef': {'surahId': 1, 'startAyah': 1, 'endAyah': 1},
          }),
        ),
        throwsFormatException,
      );
    });
  });

  group('daily progress', () {
    Future<AdhkarCategory> morning(ProviderContainer container) async =>
        (await container.read(adhkarLibraryProvider.future)).first;

    test('stops at the target and survives a restart', () async {
      var container = await start();
      final category = await morning(container);
      final dhikr = category.items.firstWhere((d) => d.repeatTarget == 3);
      final counts = container.read(adhkarCountsProvider.notifier);
      expect(counts.countOnce(dhikr), isFalse);
      expect(counts.countOnce(dhikr), isFalse);
      expect(counts.countOnce(dhikr), isTrue);
      expect(counts.countOnce(dhikr), isFalse);
      expect(haptics.events, ['selection', 'selection', 'success']);
      await pumpEventQueue();
      container.dispose();

      container = await start();
      final restored = await container.read(adhkarCountsProvider.future);
      expect(restored, {dhikr.id: 3});
      expect(category.completedIn(restored), 1);
      container.dispose();
    });

    test('starts empty the next day and keeps yesterday', () async {
      var container = await start();
      final dhikr = (await morning(container)).items.first;
      container.read(adhkarCountsProvider.notifier).countOnce(dhikr);
      await pumpEventQueue();
      container.dispose();

      final yesterday = now;
      now = DateTime(2027, 1, 2, 0, 1);
      container = await start();
      expect(await container.read(adhkarCountsProvider.future), isEmpty);
      final repository = container.read(adhkarRepositoryProvider);
      expect(await repository.countsOn(yesterday), {dhikr.id: 1});
      container.dispose();
    });

    test('resetting a category leaves the others alone', () async {
      final container = await start();
      final library = await container.read(adhkarLibraryProvider.future);
      final counts = container.read(adhkarCountsProvider.notifier)
        ..countOnce(library[0].items.first)
        ..countOnce(library[1].items.first);
      await counts.reset(library[0]);
      final stored = await container
          .read(adhkarRepositoryProvider)
          .countsOn(now);
      expect(stored, {library[1].items.first.id: 1});
      expect(container.read(adhkarCountsProvider).value, stored);
      container.dispose();
    });
  });

  test('duas are searchable by meaningful spelling and favourites', () async {
    final container = await start();
    final repository = container.read(duasRepositoryProvider);
    final all = await repository.watchDuas().first;

    List<Dua> find(LibraryFilter filter) => filterDuas(all, filter);
    expect(find(const LibraryFilter(query: 'سَفَرِنا')), hasLength(1));
    expect(
      find(const LibraryFilter(query: 'يونس عليه')).single.quranRef,
      isNotNull,
    );
    expect(
      find(const LibraryFilter(category: 'الاستغفار')).map((d) => d.category),
      everyElement('الاستغفار'),
    );
    expect(find(const LibraryFilter(favoritesOnly: true)), isEmpty);

    await repository.setFavorite(all.first.id, isFavorite: true);
    final updated = await repository.watchDuas().first;
    expect(
      filterDuas(updated, const LibraryFilter(favoritesOnly: true)).single.id,
      all.first.id,
    );
    container.dispose();
  });

  group('screens', () {
    Future<void> openZad(WidgetTester tester, String title) async {
      await launchApp(
        tester,
        database: database,
        clock: () => now,
        haptics: haptics,
      );
      await skipDedication(tester);
      await tester.tap(tabLabel('الزاد'));
      await tester.pumpAndSettle();
      await scrollAndTap(tester, find.text(title));
      await tester.pumpAndSettle();
    }

    testWidgets('counting a dhikr updates the card and the summary', (
      tester,
    ) async {
      await openZad(tester, 'الأذكار');
      expect(find.text('٣ أذكار'), findsOneWidget);
      await scrollAndTap(tester, find.text('أذكار الاستيقاظ'));
      await tester.pumpAndSettle();
      expect(find.text('٠ / ٣'), findsOneWidget);

      final card = find.byType(DhikrCard).first;
      expect(Directionality.of(tester.element(card)), TextDirection.rtl);
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(find.text('١ / ٣'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);

      await tester.tap(find.byTooltip('إعادة تصفير القسم'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تصفير'));
      await tester.pumpAndSettle();
      expect(find.text('٠ / ٣'), findsOneWidget);
    });

    testWidgets('a Quran passage shows its name and a calm note', (
      tester,
    ) async {
      await openZad(tester, 'الأذكار');
      await tester.tap(find.text('أذكار الصباح'));
      await tester.pumpAndSettle();
      expect(find.text('آية الكرسي (البقرة ٢٥٥)'), findsOneWidget);
      expect(
        find.text('يظهر النص هنا بعد إضافة المصحف الموثّق.'),
        findsNWidgets(4),
      );
    });

    testWidgets('passages fill in by themselves once the Quran is imported', (
      tester,
    ) async {
      final note = find.text('يظهر النص هنا بعد إضافة المصحف الموثّق.');
      await openZad(tester, 'الأذكار');
      await tester.tap(find.text('أذكار الصباح'));
      await tester.pumpAndSettle();
      expect(note, findsNWidgets(4));

      // The passages of these adhkar, with synthetic text.
      await runWhilePumping(
        tester,
        () => importSyntheticQuran(database, {2: 286, 112: 4, 113: 5, 114: 6}),
      );
      await tester.pumpAndSettle();
      expect(note, findsNothing);
      expect(find.text('آية الكرسي (البقرة ٢٥٥)'), findsOneWidget);
      expect(find.text('نص تجريبي 2:255\u00A0\u06DD٢٥٥'), findsOneWidget);
      expect(
        find.text(
          [
            for (final (index, number) in ['١', '٢', '٣', '٤'].indexed)
              'نص تجريبي 112:${index + 1}\u00A0\u06DD$number',
          ].join(' '),
        ),
        findsOneWidget,
      );
    });

    testWidgets('finishing a dhikr scrolls to the next one', (tester) async {
      await openZad(tester, 'الأذكار');
      await tester.tap(find.text('أذكار الصباح'));
      await tester.pumpAndSettle();
      final second = find.byType(DhikrCard).at(1);
      final before = tester.getTopLeft(second).dy;
      await tester.tap(find.byType(DhikrCard).first);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(second).dy, lessThan(before));
    });

    testWidgets('duas can be searched and marked as favourite', (tester) async {
      await openZad(tester, 'الأدعية');
      await tester.enterText(find.byType(TextField), 'علما نافعا');
      await tester.pumpAndSettle();
      expect(find.byTooltip('إضافة إلى المفضلة'), findsOneWidget);
      await tester.tap(find.byTooltip('إضافة إلى المفضلة'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('إزالة من المفضلة'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'xyz');
      await tester.pumpAndSettle();
      expect(find.text('لا توجد نتائج'), findsOneWidget);
    });

    testWidgets('the text size slider changes the cards', (tester) async {
      await openZad(tester, 'الأدعية');
      await tester.tap(find.byTooltip('حجم الخط'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Slider), const Offset(-200, 0));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(180, 10));
      await tester.pumpAndSettle();
      final text = tester.widget<Text>(find.textContaining('علمًا نافعًا'));
      expect(text.style!.fontSize, greaterThan(20));
    });
  });
}
