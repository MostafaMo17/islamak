import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/download_service.dart';
import 'package:sakina/features/audio/application/audio_providers.dart';
import 'package:sakina/features/audio/domain/reciter.dart';

/// One surah of one reciter.
typedef SurahKey = ({String reciterId, int surahId});

final class SurahDownloads {
  const SurahDownloads({
    this.bytes = const {},
    this.queue = const [],
    this.progress,
    this.failures = const {},
  });

  /// What is on the phone.
  final Map<SurahKey, int> bytes;

  /// The first one is being downloaded, the others wait.
  final List<SurahKey> queue;

  /// Of the first in [queue], 0 to 1. `null` while its size is unknown.
  final double? progress;
  final Map<SurahKey, AppFailure> failures;

  int get usedBytes => bytes.values.fold(0, (sum, bytes) => sum + bytes);

  SurahDownloads copyWith({
    Map<SurahKey, int>? bytes,
    List<SurahKey>? queue,
    double? Function()? progress,
    Map<SurahKey, AppFailure>? failures,
  }) => SurahDownloads(
    bytes: bytes ?? this.bytes,
    queue: queue ?? this.queue,
    progress: progress == null ? this.progress : progress(),
    failures: failures ?? this.failures,
  );
}

final surahDownloadsProvider =
    AsyncNotifierProvider<SurahDownloadsController, SurahDownloads>(
      SurahDownloadsController.new,
    );

/// One surah at a time, in the order they were asked for. Goes on while the app is
/// open, whatever screen is shown.
class SurahDownloadsController extends AsyncNotifier<SurahDownloads> {
  DownloadCancellation? _running;

  @override
  Future<SurahDownloads> build() async {
    ref.onDispose(() => _running?.cancel());
    final store = await ref.watch(recitationStoreProvider.future);
    return SurahDownloads(
      bytes: {
        for (final reciter in await ref.watch(recitersProvider.future))
          for (final MapEntry(key: surahId, value: bytes)
              in store.downloadedSurahs(reciter).entries)
            (reciterId: reciter.id, surahId: surahId): bytes,
      },
    );
  }

  void _update(SurahDownloads Function(SurahDownloads current) change) {
    final current = state.value;
    if (current != null && ref.mounted) state = AsyncData(change(current));
  }

  void enqueue(Reciter reciter, int surahId) {
    final key = (reciterId: reciter.id, surahId: surahId);
    final current = state.value;
    if (current == null ||
        current.bytes.containsKey(key) ||
        current.queue.contains(key)) {
      return;
    }
    _update(
      (s) => s.copyWith(
        queue: [...s.queue, key],
        failures: {...s.failures}..remove(key),
      ),
    );
    if (_running == null) unawaited(_run());
  }

  void cancel(Reciter reciter, int surahId) {
    final key = (reciterId: reciter.id, surahId: surahId);
    if (state.value?.queue.firstOrNull == key) {
      _running?.cancel();
    } else {
      _update((s) => s.copyWith(queue: [...s.queue]..remove(key)));
    }
  }

  Future<void> _run() async {
    final store = await ref.read(recitationStoreProvider.future);
    final reciters = await ref.read(recitersProvider.future);
    final surahs = await readSurahInfos(ref);
    while (ref.mounted) {
      final key = state.value?.queue.firstOrNull;
      if (key == null) return;
      final cancellation = _running = DownloadCancellation();
      _update((s) => s.copyWith(progress: () => null));
      final reciter = reciters.firstWhere((r) => r.id == key.reciterId);
      var shown = -1;
      final result = await store.download(
        reciter,
        key.surahId,
        ayahCount: surahs.firstWhere((s) => s.id == key.surahId).ayahCount,
        cancellation: cancellation,
        onProgress: (received, total) {
          if (total == null || total == 0) return;
          final percent = received * 100 ~/ total;
          if (percent == shown) return;
          shown = percent;
          _update((s) => s.copyWith(progress: () => percent / 100));
        },
      );
      _running = null;
      if (!ref.mounted) return;
      final bytes = result.isOk
          ? store.downloadedSurahs(reciter)[key.surahId]
          : null;
      _update(
        (s) => s.copyWith(
          queue: [...s.queue]..remove(key),
          progress: () => null,
          bytes: {...s.bytes, key: ?bytes},
          failures: {
            ...s.failures,
            if (result case Err(:final failure)
                when failure.kind != AppFailureKind.cancelled)
              key: failure,
          },
        ),
      );
    }
  }

  Future<void> delete(Reciter reciter, int surahId) async {
    final store = await ref.read(recitationStoreProvider.future);
    store.delete(reciter, surahId);
    _update(
      (s) => s.copyWith(
        bytes: {...s.bytes}..remove((reciterId: reciter.id, surahId: surahId)),
      ),
    );
  }

  Future<void> deleteAll() async {
    _update((s) => s.copyWith(queue: [...s.queue.take(1)]));
    _running?.cancel();
    final store = await ref.read(recitationStoreProvider.future);
    store.deleteAll();
    _update((s) => s.copyWith(bytes: const {}, failures: const {}));
  }
}
