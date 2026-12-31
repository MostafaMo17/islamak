import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:sakina/core/constants/asset_paths.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_dataset.dart';
import 'package:sakina/core/database/seed/content_seeder.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/features/audio/domain/reciter.dart';
import 'package:sakina/features/quran/data/quran_content_importer.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'fake_asset_bundle.dart';

/// Starts from an empty store holding only [values].
Future<PreferencesService> createTestPreferences([
  Map<String, Object> values = const {},
]) {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.withData(Map.of(values));
  return PreferencesService.create();
}

AppDatabase createTestDatabase() {
  // Every test has its own in-memory database, so nothing is shared.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(
    // Otherwise closing a query leaves a timer behind, which widget tests
    // reject.
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
}

/// The project's own city list, as the app would import it.
Map<String, Object?> readBundledCities() =>
    jsonDecode(File(AssetPaths.citiesJson).readAsStringSync())
        as Map<String, Object?>;

/// Imports every small content file that ships with the app. Uses a real
/// isolate, so inside `testWidgets` wrap it in `tester.runAsync`.
Future<void> seedBundledContent(AppDatabase database) async {
  final seeder = ContentSeeder(
    database,
    FakeAssetBundle({
      for (final dataset in ContentDataset.values)
        if (File(dataset.assetPath) case final file when file.existsSync())
          dataset.assetPath: file.readAsBytesSync(),
    }),
  );
  for (final dataset in ContentDataset.values) {
    if (_largeDatasets.contains(dataset)) continue;
    await seeder.seed(dataset);
  }
}

const _largeDatasets = {ContentDataset.quran, ContentDataset.tafsirMuyassar};

/// Synthetic text in the real format. It is not Quran.
String readFixture(String name) =>
    File('test/fixtures/$name').readAsStringSync();

/// Fills the reader with the synthetic fixtures.
Future<void> importQuranFixture(AppDatabase database) async {
  final importer = QuranContentImporter(
    database,
    ContentSeeder(database, FakeAssetBundle(const {})),
  );
  await importer.importSource(readFixture('sample_quran_fixture.json'));
  await importer.importSource(readFixture('sample_tafsir_fixture.json'));
}

/// Imports surahs of the given lengths, for example `{112: 4}`, whose ayahs read
/// `نص تجريبي 112:1`. Also the way to test long surahs without real text.
Future<void> importSyntheticQuran(
  AppDatabase database,
  Map<int, int> ayahCounts,
) =>
    QuranContentImporter(
      database,
      ContentSeeder(database, FakeAssetBundle(const {})),
    ).importSource(
      jsonEncode({
        'surahs': [
          for (final MapEntry(key: surahId, value: ayahCount)
              in ayahCounts.entries)
            {
              'id': surahId,
              'nameAr': 'تجربة $surahId',
              'nameEn': 'Sample $surahId',
              'revelationType': 'meccan',
              'ayahCount': ayahCount,
              'startPage': surahId,
            },
        ],
        'ayahs': [
          for (final MapEntry(key: surahId, value: ayahCount)
              in ayahCounts.entries)
            for (var number = 1; number <= ayahCount; number++)
              {
                'surahId': surahId,
                'ayahNumber': number,
                'pageNumber': surahId,
                'juzNumber': 1,
                'hizbNumber': 1,
                'textUthmani': 'نص تجريبي $surahId:$number',
              },
        ],
      }),
    );

/// The real catalog.
List<Reciter> readBundledReciters() => [
  for (final item
      in (jsonDecode(File(AssetPaths.recitersJson).readAsStringSync())
              as Map<String, Object?>)['items']!
          as List<Object?>)
    Reciter.fromJson(item! as Map<String, Object?>),
];
