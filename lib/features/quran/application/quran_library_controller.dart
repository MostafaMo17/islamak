import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_seeder.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/features/quran/data/quran_content_importer.dart';
import 'package:sakina/features/quran/data/quran_file.dart';

final quranContentImporterProvider = Provider<QuranContentImporter>(
  (ref) => QuranContentImporter(
    ref.watch(appDatabaseProvider),
    ref.watch(contentSeederProvider),
  ),
);

/// Whether there is a Quran to read.
sealed class QuranLibrary {
  const QuranLibrary();
}

final class QuranChecking extends QuranLibrary {
  const QuranChecking();
}

final class QuranImporting extends QuranLibrary {
  const QuranImporting(this.progress);

  final double progress;
}

final class QuranMissing extends QuranLibrary {
  const QuranMissing({this.problem});

  /// What was wrong with the bundled file, if there was one.
  final String? problem;
}

final class QuranReady extends QuranLibrary {
  const QuranReady({
    required this.surahs,
    required this.ayahs,
    required this.revision,
  });

  final int surahs;
  final int ayahs;

  /// Changes with every import, so that pages are read again.
  final int revision;

  bool get isComplete =>
      surahs == AppConstants.totalSurahs && ayahs == AppConstants.totalAyahs;
}

final quranLibraryProvider =
    NotifierProvider<QuranLibraryController, QuranLibrary>(
      QuranLibraryController.new,
    );

/// `null` until the Quran can be read. Watch it to reload after an import.
final quranRevisionProvider = Provider<int?>(
  (ref) => switch (ref.watch(quranLibraryProvider)) {
    QuranReady(:final revision) => revision,
    _ => null,
  },
);

class QuranLibraryController extends Notifier<QuranLibrary> {
  int _revision = 0;

  @override
  QuranLibrary build() {
    Future(_importBundled);
    return const QuranChecking();
  }

  Future<void> _importBundled() async {
    String? problem;
    try {
      await ref
          .read(quranContentImporterProvider)
          .importBundled(onProgress: _report);
    } on FormatException catch (error) {
      problem = error.message;
    }
    await _refresh(problem: problem);
  }

  /// Imports a Quran or tafsir file the user provided. On failure the previous
  /// content stays. Returns how many ayahs or entries it had.
  Future<Result<({int count, bool isTafsir})>> importSource(String json) async {
    try {
      final file = await ref
          .read(quranContentImporterProvider)
          .importSource(json, onProgress: _report);
      return Ok(switch (file) {
        QuranTextFile(:final ayahs) => (count: ayahs.length, isTafsir: false),
        TafsirFile(:final entries) => (count: entries.length, isTafsir: true),
      });
    } on FormatException catch (error) {
      return Err(AppFailure(AppFailureKind.invalidData, error.message));
    } finally {
      await _refresh();
    }
  }

  void _report(double progress) {
    if (ref.mounted) state = QuranImporting(progress);
  }

  Future<void> _refresh({String? problem}) async {
    if (!ref.mounted) return;
    final dao = ref.read(appDatabaseProvider).quranDao;
    final ayahs = await dao.countAyahs();
    final surahs = await dao.countSurahs();
    if (!ref.mounted) return;
    state = ayahs == 0
        ? QuranMissing(problem: problem)
        : QuranReady(surahs: surahs, ayahs: ayahs, revision: ++_revision);
  }
}
