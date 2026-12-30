import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/constants/asset_paths.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_dataset.dart';
import 'package:sakina/core/database/seed/content_json_mappers.dart';
import 'package:sakina/core/database/seed/content_seeder.dart';

import '../../helpers/fake_asset_bundle.dart';
import '../../helpers/sample_content.dart';
import '../../helpers/test_environment.dart';

FakeAssetBundle _jsonBundle(Map<String, Map<String, Object?>> files) =>
    FakeAssetBundle({
      for (final MapEntry(:key, :value) in files.entries)
        key: utf8.encode(jsonEncode(value)),
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase database;

  setUp(() => database = createTestDatabase());
  tearDown(() => database.close());

  Future<void> importSample() {
    final quran = quranFromJson(sampleQuran);
    return database.quranDao.importQuran(quran.surahs, quran.ayahs);
  }

  Future<List<int>> search(String input) async => [
    for (final hit in await database.quranDao.search(input)) hit.ayahs.id,
  ];

  group('FTS5 search', () {
    setUp(importSample);

    test('ignores tashkeel and hamza spelling', () async {
      expect(await search('احد'), [6222]);
      expect(await search('أَحَدٌ'), [6222]);
    });

    test('matches the modern spelling of a Uthmani word', () async {
      expect(await search('العالمين'), [2]);
    });

    test('matches an unfinished last word and any word order', () async {
      expect(await search('الرح'), [1]);
      expect(await search('العالمين رب'), [2]);
    });

    test('ranks ayah text above the surah name', () async {
      expect(await search('الفاتحة'), [1, 2]);
      expect(await search('الاخلاص'), [6222]);
    });

    test('returns the Uthmani text and the surah name', () async {
      final hit = (await database.quranDao.search('قل هو')).single;
      expect(hit.ayahs.textUthmani, 'قُلْ هُوَ ٱللَّهُ أَحَدٌ');
      expect(hit.surahNameAr, 'الإخلاص');
    });

    test('treats FTS syntax as plain text', () async {
      for (final input in [
        '"',
        'رب OR',
        'NEAR(',
        'text_normalized:رب',
        '*',
        '-',
      ]) {
        await expectLater(search(input), completes, reason: input);
      }
      expect(await search(''), isEmpty);
    });
  });

  test('importing again keeps bookmarks and does not duplicate hits', () async {
    await importSample();
    await database.quranDao.saveBookmark(
      AyahBookmarksCompanion.insert(
        id: 'b1',
        ayahId: 2,
        surahId: 1,
        pageNumber: 1,
        createdAt: DateTime(2027),
      ),
    );
    await importSample();

    expect(await search('الحمد'), [2]);
    final bookmarks = await database.quranDao.watchBookmarks().first;
    expect(bookmarks.single.ayahId, 2);
  });

  test('foreign keys are enforced between content tables', () async {
    final orphan = AdhkarItemsCompanion.insert(
      categoryId: 999,
      textAr: const Value('نص تجريبي'),
      sortOrder: 0,
    );
    await expectLater(
      database.adhkarDao.importAdhkar(const [], [orphan]),
      throwsException,
    );
  });

  group('ContentSeeder', () {
    final allFiles = {
      AssetPaths.quranJson: sampleQuran,
      AssetPaths.tafsirMuyassarJson: sampleTafsir,
      AssetPaths.adhkarJson: sampleAdhkar,
      AssetPaths.duasJson: sampleDuas,
      AssetPaths.fiqhJson: sampleFiqh,
      AssetPaths.citiesJson: sampleCities,
    };

    test('does nothing while no file is bundled', () async {
      expect(
        await ContentSeeder(database, _jsonBundle({})).seedPending(),
        isEmpty,
      );
    });

    test('imports every dataset once', () async {
      final seeder = ContentSeeder(database, _jsonBundle(allFiles));
      // The optional extra files are not part of this bundle.
      expect(
        await seeder.seedPending(),
        ContentDataset.values.where((d) => !d.name.startsWith('extra')),
      );
      expect(await seeder.seedPending(), isEmpty);

      final surahs = await database.quranDao.allSurahs();
      expect(surahs.map((s) => s.id), [1, 112]);
      expect(surahs.first.revelationType, RevelationType.meccan);
      expect(
        await database.quranDao.tafsir(sourceId: 'muyassar', ayahId: 1),
        isNotNull,
      );
      final makkah = (await database.citiesDao.search('مكه')).single;
      expect(makkah.defaultCalcMethod, CalcMethod.ummAlQura);
    });

    test('a new version updates content and keeps favourites', () async {
      final seeder = ContentSeeder(database, _jsonBundle(allFiles));
      await seeder.seedPending();
      await database.adhkarDao.setDuaFavorite(1, isFavorite: true);
      await database.fiqhDao.setFavorite(1, isFavorite: true);

      await database.setContentVersion(ContentDataset.duas.name, 0);
      await database.setContentVersion(ContentDataset.fiqh.name, 0);
      expect(await seeder.seedPending(), [
        ContentDataset.duas,
        ContentDataset.fiqh,
      ]);
      expect(
        (await database.adhkarDao.watchDuas().first).single.isFavorite,
        isTrue,
      );
      expect(
        (await database.fiqhDao.watchEntries().first).single.isFavorite,
        isTrue,
      );
    });

    test('a broken file leaves nothing behind', () async {
      final seeder = ContentSeeder(
        database,
        _jsonBundle({
          AssetPaths.citiesJson: {
            'items': [
              {'id': 1, 'nameAr': 'مدينة', 'calcMethod': 'unknown'},
            ],
          },
        }),
      );
      await expectLater(seeder.seedPending(), throwsA(anything));
      expect(await database.citiesDao.search(''), isEmpty);
      expect(await database.contentVersion(ContentDataset.cities.name), isNull);
    });
  });

  test('enums are stored by key', () async {
    await database.citiesDao.importCities([
      CitiesCompanion.insert(
        id: const Value(1),
        nameAr: 'جدة',
        nameNormalized: 'جده',
        countryCode: 'SA',
        countryNameAr: 'السعودية',
        latitude: 21.5,
        longitude: 39.2,
        timeZone: 'Asia/Riyadh',
        defaultCalcMethod: CalcMethod.ummAlQura,
      ),
    ]);
    final row = await database
        .customSelect('SELECT default_calc_method AS method FROM cities')
        .getSingle();
    expect(row.read<String>('method'), 'umm_al_qura');
  });
}
