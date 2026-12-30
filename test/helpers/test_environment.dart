import 'package:drift/native.dart';
import 'package:sakina/core/database/app_database.dart';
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
