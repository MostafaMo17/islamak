import 'package:sakina/core/error/result.dart';

enum RecitationStatus { idle, loading, playing, paused }

final class RecitationState {
  const RecitationState({required this.status, this.ayahId});

  final RecitationStatus status;

  /// Global ayah id (1-6236) being recited, for highlighting in the Mushaf.
  final int? ayahId;
}

/// Quran recitation. No implementation yet: downloads are the one user-started
/// network use the app will ever have, and playback is always from local files.
abstract interface class AudioServiceContract {
  Stream<RecitationState> get state;

  Future<bool> isSurahDownloaded({
    required String reciterId,
    required int surahId,
  });

  /// Emits progress from 0 to 1.
  Stream<double> downloadSurah({
    required String reciterId,
    required int surahId,
  });

  Future<Result<void>> play({required String reciterId, required int ayahId});
  Future<void> pause();
  Future<void> stop();
}
