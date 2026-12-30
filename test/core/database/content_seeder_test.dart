import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/constants/asset_paths.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_dataset.dart';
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
      AssetPaths.adhkarJson: sampleAdhkar,
      AssetPaths.duasJson: sampleDuas,
      AssetPaths.fiqhJson: sampleFiqh,
      AssetPaths.citiesJson: sampleCities,
    };

    const datasets = [
      ContentDataset.adhkar,
      ContentDataset.duas,
      ContentDataset.fiqh,
      ContentDataset.cities,
    ];

    test('does nothing while no file is bundled', () async {
      final seeder = ContentSeeder(database, _jsonBundle({}));
      for (final dataset in datasets) {
        expect(await seeder.seed(dataset), isFalse);
      }
    });

    test('imports every dataset once', () async {
      final seeder = ContentSeeder(database, _jsonBundle(allFiles));
      for (final dataset in datasets) {
        expect(await seeder.seed(dataset), isTrue);
        expect(await seeder.seed(dataset), isFalse);
      }
      final makkah = (await database.citiesDao.search('مكه')).single;
      expect(makkah.defaultCalcMethod, CalcMethod.ummAlQura);
    });

    test('extra adhkar join an existing category at its end', () async {
      final seeder = ContentSeeder(
        database,
        _jsonBundle({
          ...allFiles,
          AssetPaths.extraAdhkarJson: {
            'categories': [
              {
                'id': 1,
                'slug': 'morning',
                'titleAr': 'اسم آخر',
                'items': [
                  {'id': 10000, 'textAr': 'ذكر مضاف', 'repeat': 1},
                ],
              },
            ],
          },
        }),
      );
      await seeder.seed(ContentDataset.adhkar);
      await seeder.seed(ContentDataset.extraAdhkar);
      final categories = await database.adhkarDao.categories();
      expect(categories.single.titleAr, 'أذكار الصباح');
      final items = await database.adhkarDao.allItems();
      expect(items.map((item) => item.id), [1, 10000]);
    });

    test('a new version updates content and keeps favourites', () async {
      final seeder = ContentSeeder(database, _jsonBundle(allFiles));
      await seeder.seed(ContentDataset.duas);
      await seeder.seed(ContentDataset.fiqh);
      await database.adhkarDao.setDuaFavorite(1, isFavorite: true);
      await database.fiqhDao.setFavorite(1, isFavorite: true);

      await database.setContentVersion(ContentDataset.duas.name, 0);
      await database.setContentVersion(ContentDataset.fiqh.name, 0);
      expect(await seeder.seed(ContentDataset.duas), isTrue);
      expect(await seeder.seed(ContentDataset.fiqh), isTrue);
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
      await expectLater(seeder.seed(ContentDataset.cities), throwsA(anything));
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
