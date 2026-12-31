import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/ayah_counts.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_seeder.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/download_service.dart';
import 'package:sakina/core/services/text_file_service.dart';
import 'package:sakina/core/storage/preference_keys.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/features/quran/application/quran_library_controller.dart';
import 'package:sakina/features/quran/application/tafsir_providers.dart';
import 'package:sakina/features/quran/data/drift_quran_repository.dart';
import 'package:sakina/features/quran/data/quran_content_importer.dart';
import 'package:sakina/features/quran/data/tafsir_surah_file.dart';
import 'package:sakina/features/quran/domain/tafsir_source.dart';
import 'package:sakina/features/quran/presentation/reader/ayah_paragraph.dart';

import '../../helpers/fake_asset_bundle.dart';
import '../../helpers/fake_downloads.dart';
import '../../helpers/launch_app.dart';
import '../../helpers/test_environment.dart';

typedef _Json = Map<String, dynamic>;

/// Cancels itself when the third file is asked for.
class _CancelledDownloads extends FakeDownloads {
  void Function()? onThird;

  @override
  Future<Result<String>> fetchText(
    Uri url, {
    DownloadCancellation? cancellation,
    int attempts = 1,
  }) async {
    if (requested.length == 2) onThird?.call();
    if (cancellation!.isCancelled) {
      return const Err(AppFailure(AppFailureKind.cancelled));
    }
    return super.fetchText(url, cancellation: cancellation);
  }
}

class _FileService implements TextFileService {
  _FileService(this.json);

  final String json;

  @override
  Future<Result<String?>> openJson() async => Ok(json);
}

/// A complete synthetic tafsir. The first two ayahs of each surah share a text.
_Json _pack({String id = 'other', String? nameAr = 'تفسير تجريبي'}) => {
  'sourceId': id,
  'nameAr': ?nameAr,
  'entries': [
    for (final (index, count) in ayahCounts.indexed)
      for (var ayah = 1; ayah <= count; ayah++)
        {
          'surahId': index + 1,
          'ayahNumber': ayah,
          'textContent': 'كلام $id ${index + 1}:${ayah < 3 ? 1 : ayah}',
        },
  ],
};

/// The same for one surah, as the download has it.
String _surahFile(int surahId) => jsonEncode([
  for (var ayah = 1; ayah <= ayahCounts[surahId - 1]; ayah++)
    {
      'surah': surahId,
      'ayah': ayah,
      'text': 'كلام $surahId:${ayah < 3 ? 1 : ayah}',
    },
]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final offer = TafsirOffer.all.single;
  late AppDatabase database;
  late QuranContentImporter importer;
  late DriftQuranRepository repository;

  setUp(() async {
    database = createTestDatabase();
    importer = QuranContentImporter(
      database,
      ContentSeeder(database, FakeAssetBundle(const {})),
    );
    repository = DriftQuranRepository(database.quranDao, DateTime.now);
    await importQuranFixture(database);
  });
  tearDown(() => database.close());

  Future<String?> muyassarText() async =>
      (await repository.tafsir(sourceId: 'muyassar', ayahId: 2002))?.text;

  group('one surah of a download', () {
    test('keeps every word and only changes the brackets', () {
      final file = jsonEncode([
        for (var ayah = 1; ayah <= 4; ayah++)
          {
            'surah': 112,
            'ayah': ayah,
            'text': 'مقدمة {1 ـ 2} شرح {كلمة}؛ و{3}{أخرى} تمام',
          },
      ]);
      final texts = parseTafsirSurah((surahId: 112, json: file));
      expect(texts, hasLength(4));
      expect(texts.first, 'مقدمة [1 ـ 2] شرح ﴿كلمة﴾؛ و[3]﴿أخرى﴾ تمام');
    });

    test('is refused when anything is missing or misplaced', () {
      final cases = <String, void Function(List<dynamic>)>{
        'too few': (ayahs) => ayahs.removeLast(),
        'other surah': (ayahs) => (ayahs[1] as Map)['surah'] = 113,
        'wrong order': (ayahs) => (ayahs[1] as Map)['ayah'] = 4,
        'empty': (ayahs) => (ayahs[1] as Map)['text'] = ' ',
        'no text': (ayahs) => (ayahs[1] as Map).remove('text'),
      };
      for (final MapEntry(key: name, value: damage) in cases.entries) {
        final json = jsonDecode(_surahFile(112)) as List<dynamic>;
        damage(json);
        expect(
          () => parseTafsirSurah((surahId: 112, json: jsonEncode(json))),
          throwsFormatException,
          reason: name,
        );
      }
      for (final other in ['<html>', '{"ayahs": []}', '[]']) {
        expect(
          () => parseTafsirSurah((surahId: 1, json: other)),
          throwsFormatException,
        );
      }
    });
  });

  group('a pack from a file', () {
    test('is stored next to Muyassar, each passage once', () async {
      final before = await muyassarText();
      expect(
        await importer.importTafsirPack(jsonEncode(_pack())),
        'تفسير تجريبي',
      );

      final rows = await (database.select(
        database.tafsirEntries,
      )..where((t) => t.sourceId.equals('other'))).get();
      expect(rows, hasLength(AppConstants.totalAyahs));
      expect(rows.where((row) => row.textContent.isEmpty), hasLength(114));

      for (final ayahId in [2001, 2002]) {
        final found = await repository.tafsir(
          sourceId: 'other',
          ayahId: ayahId,
        );
        expect(found, (text: 'كلام other 2:1', firstAyah: 1, lastAyah: 2));
      }
      final alone = await repository.tafsir(sourceId: 'other', ayahId: 2286);
      expect(alone, (text: 'كلام other 2:286', firstAyah: 286, lastAyah: 286));
      expect(await muyassarText(), before);

      final pack = (await repository.watchTafsirPacks().first).single;
      expect(pack.id, 'other');
      expect(pack.storedBytes, greaterThan(100000));
    });

    test(
      'imported again replaces itself, and deleting removes only it',
      () async {
        final before = await muyassarText();
        await importer.importTafsirPack(jsonEncode(_pack()));
        await importer.importTafsirPack(
          jsonEncode(_pack(nameAr: 'الاسم الجديد')),
        );
        await importer.importTafsirPack(
          jsonEncode(_pack(id: 'third', nameAr: null)),
        );
        final packs = await repository.watchTafsirPacks().first;
        expect(packs.map((p) => p.nameAr), ['الاسم الجديد', 'third']);

        await repository.deleteTafsirPack('other');
        expect(
          await repository.tafsir(sourceId: 'other', ayahId: 2002),
          isNull,
        );
        expect(
          await repository.tafsir(sourceId: 'third', ayahId: 2002),
          isNotNull,
        );
        expect(await muyassarText(), before);
        expect(await database.quranDao.countAyahs(), 35);
        // Search still works after the database was compacted.
        expect(await repository.search('تجريبي'), isNotEmpty);
      },
    );

    test('is refused when it is not a complete additional tafsir', () async {
      List<dynamic> entries(_Json json) => json['entries'] as List<dynamic>;
      final cases = <String, void Function(_Json)>{
        'one ayah missing': (j) => entries(j).removeAt(3000),
        'one ayah twice': (j) => entries(j).add(entries(j).first),
        'an ayah that does not exist': (j) =>
            entries(j)
                .add({'surahId': 1, 'ayahNumber': 8, 'textContent': 'نص'}),
        'an empty text': (j) => (entries(j)[5] as Map)['textContent'] = '',
        'a missing field': (j) => (entries(j)[5] as Map).remove('ayahNumber'),
        'a strange id': (j) => j['sourceId'] = 'Other Tafsir',
        'the bundled one': (j) => j['sourceId'] = 'muyassar',
      };
      final before = await muyassarText();
      for (final MapEntry(key: name, value: damage) in cases.entries) {
        final json = _pack();
        damage(json);
        await expectLater(
          importer.importTafsirPack(jsonEncode(json)),
          throwsFormatException,
          reason: name,
        );
      }
      await expectLater(
        importer.importTafsirPack(readFixture('sample_quran_fixture.json')),
        throwsFormatException,
      );
      expect(await repository.watchTafsirPacks().first, isEmpty);
      expect(await muyassarText(), before);
    });
  });

  group('a download', () {
    late FakeDownloads downloads;
    late PreferencesService preferences;

    Future<ProviderContainer> start([FakeDownloads? service]) async {
      downloads = service ?? FakeDownloads();
      preferences = await createTestPreferences();
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          loadedPreferencesProvider.overrideWithValue(preferences),
          downloadServiceProvider.overrideWithValue(downloads),
          quranContentImporterProvider.overrideWithValue(importer),
        ],
      );
      addTearDown(container.dispose);
      container.listen(tafsirSourcesProvider, (_, _) {});
      return container;
    }

    test(
      'goes on where it stopped, and is stored only when complete',
      () async {
        final container = await start();
        for (var id = 1; id <= 114; id++) {
          if (id != 60) downloads.texts['${offer.urlOf(id)}'] = _surahFile(id);
        }
        final controller = container.read(
          tafsirPacksControllerProvider.notifier,
        );
        TafsirPacksState state() =>
            container.read(tafsirPacksControllerProvider);

        await controller.download(offer);
        expect(state().failures[offer.id]!.kind, AppFailureKind.network);
        expect(state().runningId, isNull);
        expect(await repository.watchTafsirPacks().first, isEmpty);
        final before = downloads.requested.length;
        expect(before, inInclusiveRange(60, 70));

        downloads.texts['${offer.urlOf(60)}'] = _surahFile(60);
        final progress = <double>[];
        container.listen(
          tafsirPacksControllerProvider,
          (_, next) => progress.add(next.progress),
        );
        await controller.download(offer);
        expect(state().failures, isEmpty);
        expect(downloads.requested.toSet(), hasLength(114));
        expect(downloads.requested.length, lessThan(before + 60));
        expect(progress.any((p) => p > 0.5 && p < 0.95), isTrue);

        final pack = (await repository.watchTafsirPacks().first).single;
        expect(pack.nameAr, 'تفسير السعدي');
        expect(
          (await repository.tafsir(sourceId: 'saadi', ayahId: 60013))!.text,
          'كلام 60:13',
        );
      },
    );

    test('with a damaged file changes nothing', () async {
      final container = await start();
      for (var id = 1; id <= 114; id++) {
        downloads.texts['${offer.urlOf(id)}'] = _surahFile(id == 9 ? 10 : id);
      }
      await container
          .read(tafsirPacksControllerProvider.notifier)
          .download(offer);
      expect(
        container.read(tafsirPacksControllerProvider).failures[offer.id]!.kind,
        AppFailureKind.invalidData,
      );
      expect(await repository.watchTafsirPacks().first, isEmpty);
    });

    test('that is cancelled leaves nothing behind', () async {
      final service = _CancelledDownloads();
      final container = await start(service);
      final controller = container.read(tafsirPacksControllerProvider.notifier);
      service.onThird = controller.cancel;
      await controller.download(offer);
      final state = container.read(tafsirPacksControllerProvider);
      expect(state.runningId, isNull);
      expect(state.failures, isEmpty);
      expect(await repository.watchTafsirPacks().first, isEmpty);
    });

    test('the chosen tafsir falls back when it is gone', () async {
      final container = await start();
      await importer.importTafsirPack(jsonEncode(_pack()));
      await pumpEventQueue();
      final sources = container.read(tafsirSourcesProvider).value!;
      expect(sources.map((s) => s.id), ['muyassar', 'other']);
      final controller = container.read(tafsirPacksControllerProvider.notifier);
      container.listen(tafsirSourceProvider, (_, _) {});
      controller.choose(sources.last);
      await pumpEventQueue();
      expect(container.read(tafsirSourceProvider).id, 'other');
      expect(preferences.tafsirSourceId, 'other');
      await controller.delete(sources.last);
      await pumpEventQueue();
      expect(container.read(tafsirSourceProvider).id, 'muyassar');
    });
  });

  testWidgets('switches in the ayah sheet, and is managed in the settings', (
    tester,
  ) async {
    await tester.runAsync(() => importer.importTafsirPack(jsonEncode(_pack())));
    final store = await launchApp(
      tester,
      database: database,
      preferences: {PreferenceKeys.mushafLastPage: 2},
      overrides: [
        textFileServiceProvider.overrideWithValue(
          _FileService(jsonEncode(_pack(id: 'muyassar'))),
        ),
      ],
    );
    await skipDedication(tester);
    await tester.tap(tabLabel('المصحف'));
    await tester.pumpAndSettle();
    final paragraph = tester.getTopRight(find.byType(AyahParagraph).first);
    await tester.longPressAt(paragraph + const Offset(-20, 24));
    await tester.pumpAndSettle();
    expect(find.text('شرح تجريبي 2:1'), findsOneWidget);
    expect(find.textContaining('تفسير الآيات'), findsNothing);

    // The chips are called by the short name.
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'تجريبي'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'تجريبي'));
    await tester.pumpAndSettle();
    expect(find.text('كلام other 2:1'), findsOneWidget);
    expect(find.text('تفسير الآيات من ١ إلى ٢'), findsOneWidget);
    expect(store.tafsirSourceId, 'other');

    await tester.ensureVisible(find.text('تفاسير أخرى'));
    await tester.tap(find.text('تفاسير أخرى'));
    await tester.pumpAndSettle();
    expect(screenTitle('التفاسير الإضافية'), findsOneWidget);
    expect(find.text('مدمج مع التطبيق'), findsOneWidget);
    expect(find.byTooltip('حذف التفسير الميسر'), findsNothing);
    expect(find.textContaining('التنزيل نحو'), findsOneWidget);

    // The bundled one cannot be replaced from here.
    await scrollAndTap(tester, find.text('اختيار ملف'));
    await runWhilePumping(
      tester,
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('الملف غير صالح'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byTooltip('حذف تفسير تجريبي'),
      -100,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await tester.ensureVisible(find.byTooltip('حذف تفسير تجريبي'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('حذف تفسير تجريبي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    expect(find.text('تفسير تجريبي'), findsNothing);
    await tester.runAsync(() async {
      expect(await repository.tafsir(sourceId: 'other', ayahId: 2001), isNull);
    });
  });
}
