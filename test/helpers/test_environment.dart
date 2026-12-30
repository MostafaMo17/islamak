import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:sakina/core/constants/asset_paths.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_seeder.dart';
import 'package:sakina/core/storage/preferences_service.dart';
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

AppDatabase createTestDatabase() => AppDatabase(
  // Otherwise closing a query leaves a timer behind, which widget tests reject.
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

/// The project's own city list, as the app would import it.
Map<String, Object?> readBundledCities() =>
    jsonDecode(File(AssetPaths.citiesJson).readAsStringSync())
        as Map<String, Object?>;

/// Imports every content file that ships with the app. Uses a real isolate, so
/// inside `testWidgets` wrap it in `tester.runAsync`.
Future<void> seedBundledContent(AppDatabase database) {
  final files = {
    for (final file in Directory('assets/data').listSync().whereType<File>())
      if (file.path.endsWith('.json'))
        file.path.replaceAll(r'\', '/'): file.readAsBytesSync(),
  };
  return ContentSeeder(database, FakeAssetBundle(files)).seedPending();
}
