import 'package:sakina/core/error/result.dart';

/// What a backup contains, to show before restoring it.
final class BackupSummary {
  const BackupSummary({
    required this.createdAt,
    required this.bookmarks,
    required this.adhkarDays,
    required this.tasbihPhrases,
    required this.favorites,
    required this.khatmahs,
  });

  final DateTime createdAt;
  final int bookmarks;
  final int adhkarDays;
  final int tasbihPhrases;
  final int favorites;
  final int khatmahs;
}

/// JSON backup of user data only: settings, bookmarks, favourites, adhkar
/// progress, tasbih phrases and khatmah plans. Never bundled content.
abstract interface class BackupServiceContract {
  /// Written into every export; files of another version are rejected.
  static const int schemaVersion = 1;

  Future<String> exportJson();

  /// Fully validates [json] without changing anything.
  Result<BackupSummary> inspect(String json);

  /// Replaces all user data. All or nothing: after an error the existing data
  /// is untouched.
  Future<Result<void>> restore(String json);
}
