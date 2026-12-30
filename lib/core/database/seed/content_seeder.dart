import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_dataset.dart';
import 'package:sakina/core/database/seed/content_json_mappers.dart';

final contentSeederProvider = Provider<ContentSeeder>(
  (ref) => ContentSeeder(ref.watch(appDatabaseProvider), rootBundle),
);

/// Imports bundled JSON into SQLite once per dataset version. The JSON is
/// released afterwards; the app only ever reads content from the database.
///
/// Cities are imported when a prayer screen first needs them. [seedPending] is
/// for Phase 2B, which adds the other files and decides what the first launch
/// shows while they load.
class ContentSeeder {
  const ContentSeeder(this._database, this._bundle);

  final AppDatabase _database;
  final AssetBundle _bundle;

  /// Returns the datasets it imported. Files that are not bundled are skipped.
  Future<List<ContentDataset>> seedPending() async => [
    for (final dataset in ContentDataset.values)
      if (await seed(dataset)) dataset,
  ];

  /// Returns whether [dataset] was imported now. Cheap when it is up to date.
  Future<bool> seed(ContentDataset dataset) async {
    final current = await _database.contentVersion(dataset.name);
    if (current == dataset.version) return false;
    final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
    if (!manifest.listAssets().contains(dataset.assetPath)) return false;

    final source = await _bundle.loadString(dataset.assetPath, cache: false);
    final json = await compute(_decode, source);
    await _database.transaction(() async {
      await _import(dataset, json);
      await _database.setContentVersion(dataset.name, dataset.version);
    });
    return true;
  }

  Future<void> _import(ContentDataset dataset, Json json) async {
    switch (dataset) {
      case ContentDataset.quran:
        final quran = quranFromJson(json);
        await _database.quranDao.importQuran(quran.surahs, quran.ayahs);
      case ContentDataset.tafsirMuyassar:
        final tafsir = tafsirFromJson(json);
        await _database.quranDao.replaceTafsir(tafsir.sourceId, tafsir.entries);
      case ContentDataset.adhkar:
        final adhkar = adhkarFromJson(json);
        await _database.adhkarDao.importAdhkar(adhkar.categories, adhkar.items);
      case ContentDataset.duas:
        await _database.adhkarDao.importDuas(duasFromJson(json));
      case ContentDataset.fiqh:
        await _database.fiqhDao.importEntries(fiqhFromJson(json));
      case ContentDataset.cities:
        await _database.citiesDao.importCities(citiesFromJson(json));
    }
  }
}

Json _decode(String source) => jsonDecode(source) as Json;
