import 'package:sakina/core/error/result.dart';

/// JSON backup of user data only: preferences, bookmarks, favourites, adhkar
/// progress, tasbih sessions and khatmah plans. Never bundled content.
abstract interface class BackupServiceContract {
  /// Written into every export; importers reject newer versions.
  static const int formatVersion = 1;

  Future<Result<String>> exportJson();

  /// All or nothing: an invalid file must leave existing data untouched.
  Future<Result<void>> importJson(String json);
}
