import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/constants/asset_paths.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_seeder.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/features/quran/application/quran_library_controller.dart';
import 'package:sakina/features/quran/application/quran_providers.dart';
import 'package:sakina/features/quran/data/quran_content_importer.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';

import '../../helpers/fake_asset_bundle.dart';
import '../../helpers/test_environment.dart';

typedef _Json = Map<String, dynamic>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase database;
  late String quran;
  late String tafsir;

  setUp(() {
    database = createTestDatabase();
    quran = readFixture('sample_quran_fixture.json');
    tafsir = readFixture('sample_tafsir_fixture.json');
  });
  tearDown(() => database.close());

  QuranContentImporter importer([Map<String, String> files = const {}]) =>
      QuranContentImporter(
        database,
        ContentSeeder(
          database,
          FakeAssetBundle({
            for (final MapEntry(:key, :value) in files.entries)
              key: utf8.encode(value),
          }),
        ),
      );

  ProviderContainer container([Map<String, String> files = const {}]) {
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        quranContentImporterProvider.overrideWithValue(importer(files)),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<List<int>> search(String input) async => [
    for (final hit in await database.quranDao.search(input)) hit.ayahs.id,
  ];

  /// The fixture with one thing changed.
  String changed(void Function(_Json json) change) {
    final json = jsonDecode(quran) as _Json;
    change(json);
    return jsonEncode(json);
  }

  _Json ayahAt(_Json json, int index) =>
      (json['ayahs'] as List<dynamic>)[index] as _Json;
  _Json surahAt(_Json json, int index) =>
      (json['surahs'] as List<dynamic>)[index] as _Json;

  group('import', () {
    test('stores every surah and ayah and reports progress', () async {
      final progress = <double>[];
      await importer().importSource(quran, onProgress: progress.add);
      expect(await database.quranDao.countSurahs(), 3);
      expect(await database.quranDao.countAyahs(), 35);
      expect(progress.first, 0);
      expect(progress.last, 1);
      expect(progress, [...progress]..sort());
    });

    test('importing again changes nothing and keeps bookmarks', () async {
      await importer().importSource(quran);
      final scope = container();
      final repository = scope.read(quranRepositoryProvider);
      final ayah = (await repository.ayah(ayahIdOf(2, 5)))!;
      await repository.saveBookmark(ayah, tag: BookmarkTag.rose);
      await importer().importSource(quran);

      expect(await database.quranDao.countAyahs(), 35);
      expect(await search('تجريبية خامسة'), hasLength(3));
      final bookmark = (await repository.watchBookmarks().first).single;
      expect(bookmark.ayahId, 2005);
    });

    test('another file replaces the text completely', () async {
      await importer().importSource(quran);
      final shorter = changed((json) {
        (json['surahs'] as List<dynamic>).removeAt(2);
        (json['ayahs'] as List<dynamic>).removeRange(33, 35);
      });
      await importer().importSource(shorter);
      expect(await database.quranDao.countAyahs(), 33);
      expect(await search('ختام'), isEmpty);
    });

    test('an incomplete Quran is imported again, the tafsir is not', () async {
      final bundled = importer({
        AssetPaths.quranJson: quran,
        AssetPaths.tafsirMuyassarJson: tafsir,
      });
      final steps = <double>[];
      await bundled.importBundled(onProgress: steps.add);
      expect(steps.last, 1);
      expect(await database.quranDao.countAyahs(), 35);
      steps.clear();
      await bundled.importBundled(onProgress: steps.add);
      // The Quran is the first half. See bundled_content_test.dart for the real
      // one, which is never imported twice.
      expect(steps.last, 0.5);
    });

    test('rejects damaged files and keeps what was there', () async {
      await importer().importSource(quran);
      final files = {
        'not JSON': 'نص',
        'another kind of file': '{"items": []}',
        'a missing ayah': changed(
          (j) => (j['ayahs'] as List<dynamic>).removeAt(10),
        ),
        'a skipped number': changed((j) => ayahAt(j, 1)['ayahNumber'] = 7),
        'a page going back': changed((j) => ayahAt(j, 20)['pageNumber'] = 1),
        'a page beyond 604': changed((j) => ayahAt(j, 34)['pageNumber'] = 605),
        'a hizb quarter': changed((j) => ayahAt(j, 34)['hizbNumber'] = 240),
        'an empty text': changed((j) => ayahAt(j, 3)['textUthmani'] = ' '),
        'a missing text': changed((j) => ayahAt(j, 3).remove('textUthmani')),
        'a wrong start page': changed((j) => surahAt(j, 1)['startPage'] = 9),
        'an unknown revelation': changed(
          (j) => surahAt(j, 1)['revelationType'] = 'x',
        ),
        'an unknown surah': changed((j) => ayahAt(j, 34)['surahId'] = 99),
      };
      for (final MapEntry(key: name, value: file) in files.entries) {
        await expectLater(
          importer().importSource(file),
          throwsFormatException,
          reason: name,
        );
      }
      expect(await database.quranDao.countAyahs(), 35);
      expect(await search('ختام'), hasLength(2));
    });
  });

  group('search', () {
    setUp(() => importer().importSource(quran));

    test('ignores tashkeel and hamza spelling', () async {
      expect(await search('أُولَى'), await search('اولي'));
      expect(await search('السماء'), hasLength(10));
      expect(await search('السَّمَاءِ رابعة'), [2014]);
    });

    test('matches an unfinished word in any order', () async {
      expect(await search('سابعة البح'), [2027]);
      expect(await search('خت'), [114001, 114002]);
    });

    test('ranks ayah text above the surah name', () async {
      final hits = await search('أولى');
      expect(hits.first, isNot(1002));
      expect(hits, contains(1002));
    });

    test('uses the modern spelling when the file has it', () async {
      await importer().importSource(
        changed((j) => ayahAt(j, 0)['textImlaei'] = 'كلمة بحث حديثة'),
      );
      expect(await search('حديثه'), [1001]);
      final hit = (await database.quranDao.search('حديثه')).single;
      expect(hit.ayahs.textUthmani, isNot(contains('حديثة')));
    });

    test('treats FTS syntax as plain text', () async {
      for (final input in ['"', 'نص OR', 'NEAR(', 'text_normalized:نص', '*']) {
        await expectLater(search(input), completes, reason: input);
      }
      expect(await search(''), isEmpty);
    });
  });

  group('library state', () {
    test('is missing, then ready but incomplete after an import', () async {
      final scope = container()..listen(quranLibraryProvider, (_, _) {});
      await pumpEventQueue();
      expect(scope.read(quranLibraryProvider), isA<QuranMissing>());

      final result = await scope
          .read(quranLibraryProvider.notifier)
          .importSource(quran);
      expect(result.valueOrNull, (count: 35, isTafsir: false));
      final library = scope.read(quranLibraryProvider) as QuranReady;
      expect(library.isComplete, isFalse);
      expect((await scope.read(surahsProvider.future)).keys, [1, 2, 114]);

      final failed = await scope
          .read(quranLibraryProvider.notifier)
          .importSource('{}');
      expect((failed as Err).failure.kind, AppFailureKind.invalidData);
      expect(scope.read(quranLibraryProvider), isA<QuranReady>());
    });

    test('explains a damaged bundled file', () async {
      final scope = container({AssetPaths.quranJson: '{"ayahs": 1}'})
        ..listen(quranLibraryProvider, (_, _) {});
      while (scope.read(quranLibraryProvider) is! QuranMissing) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      final library = scope.read(quranLibraryProvider) as QuranMissing;
      expect(library.problem, isNotNull);
    });
  });

  test('bookmarks: add, change, remove, one per ayah', () async {
    await importer().importSource(quran);
    final repository = container().read(quranRepositoryProvider);
    final ayah = (await repository.ayah(2003))!;
    await repository.saveBookmark(ayah, tag: BookmarkTag.gold);
    await repository.saveBookmark(ayah, tag: BookmarkTag.green, note: 'ملاحظة');
    final bookmark = (await repository.watchBookmarks().first).single;
    expect(bookmark.tag, BookmarkTag.green);
    expect(bookmark.note, 'ملاحظة');
    expect(bookmark.page, 2);
    await repository.removeBookmark(bookmark.id);
    expect(await repository.watchBookmarks().first, isEmpty);
  });

  test('a passage appears once all its ayahs are imported', () async {
    final scope = container();
    Future<String?> passage(QuranRef ref) async {
      final subscription = scope.listen(quranPassageProvider(ref), (_, _) {});
      final text = await scope.read(quranPassageProvider(ref).future);
      subscription.close();
      return text;
    }

    const ref = QuranRef(surahId: 114, startAyah: 1, endAyah: 2);
    expect(await passage(ref), isNull);
    await importer().importSource(quran);
    scope.invalidate(quranPassageProvider);
    expect(await passage(ref), contains('\u06DD٢'));
    expect(
      await passage(const QuranRef(surahId: 114, startAyah: 1, endAyah: 6)),
      isNull,
    );
  });

  test('the basmala is added only where the file leaves it out', () {
    Ayah first(int surahId, String text) => Ayah(
      id: ayahIdOf(surahId, 1),
      surahId: surahId,
      number: 1,
      page: 1,
      juz: 1,
      hizb: 1,
      textUthmani: text,
    );
    const opening = 'افتتاح تجريبي';
    expect(needsBasmala(first(2, 'نص'), opening), isTrue);
    expect(needsBasmala(first(2, 'اِفْتِتَاح تجريبي نص'), opening), isFalse);
    expect(needsBasmala(first(1, 'نص'), opening), isFalse);
    expect(needsBasmala(first(9, 'نص'), opening), isFalse);
  });
}
