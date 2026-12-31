import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/download_service.dart';
import 'package:sakina/core/utils/audio_file_check.dart';
import 'package:sakina/features/audio/domain/ayah_timing.dart';
import 'package:sakina/features/audio/domain/reciter.dart';

/// Downloaded surahs, `recitations/<reciter>/<surah>.mp3`, each with its ayah
/// timings next to it.
class RecitationStore {
  RecitationStore(Directory storage, this._downloads)
    : _root = Directory(p.join(storage.path, 'recitations'));

  final Directory _root;
  final DownloadService _downloads;

  File _audio(Reciter reciter, int surahId) =>
      File(p.join(_root.path, reciter.id, '$surahId.mp3'));

  File _timings(Reciter reciter, int surahId) =>
      File(p.join(_root.path, reciter.id, '$surahId.json'));

  /// The path of a downloaded surah, or `null`.
  String? pathOf(Reciter reciter, int surahId) {
    final file = _audio(reciter, surahId);
    return file.existsSync() ? file.path : null;
  }

  /// Bytes by surah.
  Map<int, int> downloadedSurahs(Reciter reciter) {
    final folder = Directory(p.join(_root.path, reciter.id));
    if (!folder.existsSync()) return const {};
    return {
      for (final entry in folder.listSync())
        if (entry is File && p.extension(entry.path) == '.mp3')
          ?int.tryParse(p.basenameWithoutExtension(entry.path)): entry
              .lengthSync(),
    };
  }

  Future<Result<void>> download(
    Reciter reciter,
    int surahId, {
    required int ayahCount,
    DownloadProgress? onProgress,
    DownloadCancellation? cancellation,
  }) async {
    // First, because it is small. Without it the surah still plays.
    await timingsOf(
      reciter,
      surahId,
      ayahCount: ayahCount,
      cancellation: cancellation,
    );
    return _downloads.download(
      reciter.audioOf(surahId),
      _audio(reciter, surahId),
      onProgress: onProgress,
      cancellation: cancellation,
      validate: isPlayableAudioFile,
    );
  }

  /// From the phone, or from the internet and then kept. Empty when there are
  /// none: then ayahs cannot be followed or repeated.
  Future<List<AyahTiming>> timingsOf(
    Reciter reciter,
    int surahId, {
    required int ayahCount,
    DownloadCancellation? cancellation,
  }) async {
    final file = _timings(reciter, surahId);
    try {
      if (file.existsSync()) {
        final timings = parseAyahTimings(
          file.readAsStringSync(),
          ayahCount: ayahCount,
        );
        if (timings.isNotEmpty) return timings;
      }
      final url = reciter.timingsOf(surahId);
      if (url == null) return const [];
      final source = (await _downloads.fetchText(
        url,
        cancellation: cancellation,
        attempts: 2,
      )).valueOrNull;
      if (source == null) return const [];
      final timings = parseAyahTimings(source, ayahCount: ayahCount);
      if (timings.isNotEmpty) {
        file.parent.createSync(recursive: true);
        file.writeAsStringSync(source, flush: true);
      }
      return timings;
    } on FileSystemException {
      return const [];
    }
  }

  void delete(Reciter reciter, int surahId) {
    for (final file in [_audio(reciter, surahId), _timings(reciter, surahId)]) {
      if (file.existsSync()) file.deleteSync();
    }
  }

  /// Of every reciter.
  void deleteAll() {
    if (_root.existsSync()) _root.deleteSync(recursive: true);
  }
}
