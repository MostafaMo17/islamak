import 'dart:async';

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/download_service.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/features/quran/application/quran_library_controller.dart';
import 'package:sakina/features/quran/application/quran_providers.dart';
import 'package:sakina/features/quran/data/tafsir_surah_file.dart';
import 'package:sakina/features/quran/domain/tafsir_source.dart';

/// Every tafsir on the phone, the bundled one first.
final tafsirSourcesProvider = StreamProvider<List<TafsirSource>>(
  (ref) => ref
      .watch(quranRepositoryProvider)
      .watchTafsirPacks()
      .map((packs) => [TafsirSource.muyassar, ...packs]),
);

final _chosenTafsirIdProvider = NotifierProvider<_ChosenTafsirId, String>(
  _ChosenTafsirId.new,
);

class _ChosenTafsirId extends Notifier<String> {
  @override
  String build() => ref.watch(preferencesServiceProvider).tafsirSourceId;

  Future<void> choose(String id) async {
    state = id;
    await ref.read(preferencesServiceProvider).setTafsirSourceId(id);
  }
}

/// The tafsir to show. Falls back to the bundled one when the chosen one was
/// deleted, or came with a backup from another phone.
final tafsirSourceProvider = Provider<TafsirSource>((ref) {
  final id = ref.watch(_chosenTafsirIdProvider);
  return ref
          .watch(tafsirSourcesProvider)
          .value
          ?.where((source) => source.id == id)
          .firstOrNull ??
      TafsirSource.muyassar;
});

/// Of [tafsirSourceProvider]. `null` when it says nothing about this ayah.
final tafsirProvider = FutureProvider.autoDispose.family<TafsirText?, int>((
  ref,
  ayahId,
) {
  ref.watch(quranRevisionProvider);
  return ref
      .watch(quranRepositoryProvider)
      .tafsir(
        sourceId: ref.watch(tafsirSourceProvider.select((s) => s.id)),
        ayahId: ayahId,
      );
});

/// What happens to the additional tafsirs right now.
final class TafsirPacksState {
  const TafsirPacksState({
    this.runningId,
    this.progress = 0,
    this.failures = const {},
  });

  /// The offer that is being downloaded.
  final String? runningId;
  final double progress;

  /// By the id of the offer.
  final Map<String, AppFailure> failures;
}

final tafsirPacksControllerProvider =
    NotifierProvider<TafsirPacksController, TafsirPacksState>(
      TafsirPacksController.new,
    );

/// Downloads, imports and deletes additional tafsirs. A download goes on while the
/// app is open, whatever screen is shown.
class TafsirPacksController extends Notifier<TafsirPacksState> {
  /// Files at the same time. They are small, so waiting for the server takes most
  /// of the time.
  static const int _connections = 4;

  DownloadCancellation? _running;

  /// Surahs that arrived, by offer. A second attempt continues with the others.
  final Map<String, Map<int, List<String>>> _received = {};

  @override
  TafsirPacksState build() {
    ref.onDispose(() => _running?.cancel());
    return const TafsirPacksState();
  }

  void choose(TafsirSource source) =>
      ref.read(_chosenTafsirIdProvider.notifier).choose(source.id);

  void cancel() => _running?.cancel();

  Future<void> download(TafsirOffer offer) async {
    if (_running != null) return;
    final cancellation = _running = DownloadCancellation();
    final others = {...state.failures}..remove(offer.id);
    state = TafsirPacksState(runningId: offer.id, failures: others);
    final failure = await _download(offer, cancellation);
    _running = null;
    if (!ref.mounted) return;
    state = TafsirPacksState(
      failures: {
        ...others,
        if (failure != null && failure.kind != AppFailureKind.cancelled)
          offer.id: failure,
      },
    );
  }

  Future<AppFailure?> _download(
    TafsirOffer offer,
    DownloadCancellation cancellation,
  ) async {
    final service = ref.read(downloadServiceProvider);
    final received = _received.putIfAbsent(offer.id, () => {});
    final waiting = [
      for (var id = 1; id <= AppConstants.totalSurahs; id++)
        if (!received.containsKey(id)) id,
    ];
    AppFailure? failure;

    Future<void> fetch() async {
      while (failure == null && waiting.isNotEmpty) {
        final surahId = waiting.removeAt(0);
        final result = await service.fetchText(
          offer.urlOf(surahId),
          cancellation: cancellation,
        );
        switch (result) {
          case Err(failure: final problem):
            failure ??= problem;
          case Ok(value: final json):
            try {
              received[surahId] = await compute(parseTafsirSurah, (
                surahId: surahId,
                json: json,
              ));
            } on FormatException catch (error) {
              failure ??= AppFailure(AppFailureKind.invalidData, error.message);
            }
        }
        _report(offer, received.length / AppConstants.totalSurahs * 0.9);
      }
    }

    await Future.wait([for (var i = 0; i < _connections; i++) fetch()]);
    if (cancellation.isCancelled) {
      return const AppFailure(AppFailureKind.cancelled);
    }
    if (failure != null) return failure;
    if (!ref.mounted) return null;
    try {
      await ref
          .read(quranContentImporterProvider)
          .installTafsir(
            id: offer.id,
            nameAr: offer.nameAr,
            texts: received,
            onProgress: (progress) => _report(offer, 0.9 + progress * 0.1),
          );
      _received.remove(offer.id);
      return null;
    } on FormatException catch (error) {
      _received.remove(offer.id);
      return AppFailure(AppFailureKind.invalidData, error.message);
    } on Exception catch (error) {
      // Usually a full phone. Nothing was changed.
      return AppFailure(AppFailureKind.platform, '$error');
    }
  }

  void _report(TafsirOffer offer, double progress) {
    if (!ref.mounted || state.runningId != offer.id) return;
    state = TafsirPacksState(
      runningId: offer.id,
      progress: progress,
      failures: state.failures,
    );
  }

  /// Imports a file in the format of `assets/DATA_SCHEMA.md`. Returns its name.
  Future<Result<String>> importFile(String json) async {
    try {
      return Ok(
        await ref.read(quranContentImporterProvider).importTafsirPack(json),
      );
    } on FormatException catch (error) {
      return Err(AppFailure(AppFailureKind.invalidData, error.message));
    } on Exception catch (error) {
      return Err(AppFailure(AppFailureKind.platform, '$error'));
    }
  }

  Future<void> delete(TafsirSource source) =>
      ref.read(quranRepositoryProvider).deleteTafsirPack(source.id);
}
