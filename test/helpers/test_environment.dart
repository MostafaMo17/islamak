import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_dataset.dart';
import 'package:sakina/core/database/seed/content_json_mappers.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Starts from an empty store holding only [values].
Future<PreferencesService> createTestPreferences([
  Map<String, Object> values = const {},
]) {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.withData(Map.of(values));
  return PreferencesService.create();
}

AppDatabase createTestDatabase() => AppDatabase(NativeDatabase.memory());

/// The project's own city list, as the app would import it.
Map<String, Object?> readBundledCities() =>
    jsonDecode(File(ContentDataset.cities.assetPath).readAsStringSync())
        as Map<String, Object?>;

Future<void> importBundledCities(AppDatabase database) async {
  await database.citiesDao.importCities(citiesFromJson(readBundledCities()));
  await database.setContentVersion(
    ContentDataset.cities.name,
    ContentDataset.cities.version,
  );
}
