import 'package:flutter/foundation.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_dataset.dart';
import 'package:sakina/core/database/seed/content_seeder.dart';
import 'package:sakina/features/quran/data/quran_file.dart';

/// Brings the Quran text and tafsir into SQLite, from the files bundled with
/// the app or from one the user provides. Importing the same file again changes
/// nothing; bookmarks are kept either way.
class QuranContentImporter {
  const QuranContentImporter(this._database, this._seeder);

  /// Marks content the user imported, so that a later app version that bundles
  /// the file replaces it.
  static const int _manualVersion = 0;

  final AppDatabase _database;
  final ContentSeeder _seeder;

  /// Imports whatever is bundled and new. Quick when there is nothing to do.
  Future<void> importBundled({
    void Function(double progress)? onProgress,
  }) async {
    const datasets = [ContentDataset.quran, ContentDataset.tafsirMuyassar];
    // The stored version says that a file is done. An incomplete Quran, from an
    // older version of the app or a test file, never counts as done.
    final isIncomplete =
        await _database.quranDao.countAyahs() < AppConstants.totalAyahs;
    for (final (index, dataset) in datasets.indexed) {
      final source = await _seeder.readPending(
        dataset,
        again: isIncomplete && dataset == ContentDataset.quran,
      );
      if (source == null) continue;
      await _import(
        source,
        dataset.version,
        (progress) => onProgress?.call((index + progress) / datasets.length),
      );
    }
  }

  /// Imports one file of either kind. Throws a [FormatException] that says what
  /// is wrong when the file is not valid.
  Future<QuranFile> importSource(
    String source, {
    void Function(double progress)? onProgress,
  }) => _import(source, _manualVersion, onProgress);

  Future<QuranFile> _import(
    String source,
    int version,
    void Function(double progress)? onProgress,
  ) async {
    onProgress?.call(0);
    final file = await compute(QuranFile.parse, source);
    switch (file) {
      case QuranTextFile(:final surahs, :final ayahs):
        await _database.quranDao.replaceQuran(
          surahs,
          ayahs,
          onProgress: onProgress,
        );
        await _database.setContentVersion(ContentDataset.quran.name, version);
      case TafsirFile(:final sourceId, :final entries):
        await _database.quranDao.replaceTafsir(
          sourceId,
          entries,
          onProgress: onProgress,
        );
        await _database.setContentVersion(
          ContentDataset.tafsirMuyassar.name,
          version,
        );
    }
    return file;
  }
}
