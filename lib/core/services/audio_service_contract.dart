import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';

/// `null` until Phase 2A provides an implementation (planned on `just_audio`
/// and `audio_service`). Screens disable their play buttons while it is `null`.
final audioServiceProvider = Provider<AudioServiceContract?>((ref) => null);

/// Quran recitation. Playback is always from files on the phone; downloads are
/// the one network use of the app, and only ever start when the user asks.
abstract interface class AudioServiceContract {
  /// Used until the user chooses a reciter.
  String get defaultReciterId;

  RecitationPlayer get player;
  RecitationDownloads get downloads;
}

enum RecitationStatus { idle, loading, playing, paused, completed }

/// What to play, and what the lock screen says about it.
final class RecitationRequest {
  const RecitationRequest({
    required this.reciterId,
    required this.passage,
    required this.title,
    this.repeatCount = 1,
  });

  final String reciterId;
  final QuranRef passage;

  /// Shown in the notification and on the lock screen.
  final String title;

  /// How often the passage is played, for memorising.
  final int repeatCount;
}

final class RecitationState {
  const RecitationState({
    required this.status,
    this.ayahId,
    this.position = Duration.zero,
    this.duration,
    this.failure,
  });

  final RecitationStatus status;

  /// The ayah being recited, see `ayahIdOf`, for highlighting in the Mushaf.
  final int? ayahId;
  final Duration position;
  final Duration? duration;
  final AppFailure? failure;
}

/// Keeps playing with the screen off, with controls on the lock screen.
abstract interface class RecitationPlayer {
  Stream<RecitationState> get state;

  /// Fails with `invalidData` when the surah has not been downloaded.
  Future<Result<void>> play(RecitationRequest request);
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<void> nextAyah();
  Future<void> previousAyah();
}

enum SurahDownloadStatus { queued, downloading, paused, completed, failed }

final class SurahDownload {
  const SurahDownload({
    required this.reciterId,
    required this.surahId,
    required this.status,
    required this.progress,
  });

  final String reciterId;
  final int surahId;
  final SurahDownloadStatus status;

  /// 0 to 1.
  final double progress;
}

/// A queue that survives restarts and downloads one surah at a time.
abstract interface class RecitationDownloads {
  /// Every download that is waiting, running, paused, failed or finished.
  Stream<List<SurahDownload>> watch();

  Future<bool> isDownloaded({required String reciterId, required int surahId});

  /// Does nothing when the surah is already queued or downloaded.
  Future<void> enqueue({required String reciterId, required int surahId});
  Future<void> pause({required String reciterId, required int surahId});
  Future<void> resume({required String reciterId, required int surahId});

  /// Also removes the file, if there is one.
  Future<void> delete({required String reciterId, required int surahId});
}
