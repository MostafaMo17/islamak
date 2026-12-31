import 'package:flutter/foundation.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_dataset.dart';
import 'package:sakina/core/database/seed/content_seeder.dart';
import 'package:sakina/features/quran/data/quran_file.dart';
import 'package:sakina/features/quran/domain/tafsir_source.dart';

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

  /// Imports an additional tafsir and returns its name. Throws a
  /// [FormatException] like [importSource], also for any other kind of file.
  Future<String> importTafsirPack(String source) async {
    final file = await compute(QuranFile.parse, source);
    if (file is! TafsirFile) {
      throw const FormatException('هذا ملف مصحف، وليس ملف تفسير');
    }
    if (file.sourceId == TafsirSource.muyassar.id) {
      throw const FormatException('التفسير الميسر موجود في التطبيق');
    }
    return _installPack(file, null);
  }

  /// Installs a downloaded tafsir: [texts] has the ayahs of every surah in order.
  Future<void> installTafsir({
    required String id,
    required String nameAr,
    required Map<int, List<String>> texts,
    void Function(double progress)? onProgress,
  }) async {
    final file = await compute(_buildPack, (
      id: id,
      nameAr: nameAr,
      texts: texts,
    ));
    await _installPack(file, onProgress);
  }

  static TafsirFile _buildPack(
    ({String id, String nameAr, Map<int, List<String>> texts}) pack,
  ) => TafsirFile.pack(
    sourceId: pack.id,
    nameAr: pack.nameAr,
    texts: {
      for (final MapEntry(key: surahId, value: ayahs) in pack.texts.entries)
        for (final (index, text) in ayahs.indexed)
          ayahIdOf(surahId, index + 1): text,
    },
  );

  Future<String> _installPack(
    TafsirFile file,
    void Function(double progress)? onProgress,
  ) async {
    final name =
        file.nameAr ??
        TafsirOffer.all
            .where((offer) => offer.id == file.sourceId)
            .firstOrNull
            ?.nameAr ??
        file.sourceId;
    await _database.quranDao.replaceTafsir(
      file.sourceId,
      file.entries,
      pack: TafsirPacksCompanion.insert(
        sourceId: file.sourceId,
        nameAr: name,
        storedBytes: file.storedBytes,
        installedAt: DateTime.now(),
      ),
      onProgress: onProgress,
    );
    return name;
  }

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
      case TafsirFile(:final sourceId)
          when sourceId != TafsirSource.muyassar.id:
        await _installPack(file, onProgress);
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
