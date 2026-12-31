import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/app_storage.dart';
import 'package:sakina/core/services/download_service.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/core/utils/audio_file_check.dart';
import 'package:sakina/features/prayer_times/application/adhan_device_providers.dart';
import 'package:sakina/features/prayer_times/application/adhan_settings_controller.dart';
import 'package:sakina/features/prayer_times/domain/adhan_voice_status.dart';

/// Every voice but the user's own file, with the state of its sound. Lives as long
/// as the app, so a download goes on when its screen is closed.
final adhanVoiceLibraryProvider =
    AsyncNotifierProvider<AdhanVoiceLibrary, Map<Muadhin, AdhanVoiceStatus>>(
      AdhanVoiceLibrary.new,
    );

class AdhanVoiceLibrary extends AsyncNotifier<Map<Muadhin, AdhanVoiceStatus>> {
  final Map<Muadhin, DownloadCancellation> _running = {};
  late Directory _folder;

  @override
  Future<Map<Muadhin, AdhanVoiceStatus>> build() async {
    final storage = await ref.watch(appStorageProvider.future);
    // `AdhanVoices.kt` looks in the same place.
    _folder = Directory(p.join(storage.path, 'adhan_voices'));
    ref.onDispose(() {
      for (final cancellation in _running.values) {
        cancellation.cancel();
      }
    });
    return {
      for (final voice in Muadhin.values)
        if (voice != Muadhin.custom) voice: _statusOf(voice),
    };
  }

  /// Android recognises a sound by its contents, so the name fits every format.
  File _fileOf(Muadhin voice) => File(p.join(_folder.path, '${voice.key}.mp3'));

  Uri? _linkOf(Muadhin voice) {
    final link =
        ref.read(preferencesServiceProvider).adhanVoiceLinks[voice.key] ??
        voice.downloadUrl;
    return link == null ? null : parseVoiceLink(link);
  }

  AdhanVoiceStatus _statusOf(Muadhin voice, {AppFailure? failure}) {
    final file = _fileOf(voice);
    if (file.existsSync()) return VoiceDownloaded(file.lengthSync());
    if (voice.isBundled) return const VoiceBundled();
    if (_linkOf(voice) == null) return const VoiceUnavailable();
    final hasOwnLink = ref
        .read(preferencesServiceProvider)
        .adhanVoiceLinks
        .containsKey(voice.key);
    return VoiceDownloadable(
      sizeKb: hasOwnLink ? null : voice.estimatedSizeKb,
      failure: failure,
    );
  }

  void _set(Muadhin voice, AdhanVoiceStatus status) {
    final current = state.value;
    if (ref.mounted && current != null) {
      state = AsyncData({...current, voice: status});
    }
  }

  Future<void> download(Muadhin voice) async {
    final link = _linkOf(voice);
    if (link == null || _running.containsKey(voice)) return;
    final cancellation = _running[voice] = DownloadCancellation();
    _set(voice, const VoiceDownloading(null));
    var shown = -1;
    final result = await ref
        .read(downloadServiceProvider)
        .download(
          link,
          _fileOf(voice),
          cancellation: cancellation,
          validate: isPlayableAudioFile,
          onProgress: (received, total) {
            if (total == null || total == 0) return;
            // Whole percents are enough for a progress bar.
            final percent = received * 100 ~/ total;
            if (percent == shown) return;
            shown = percent;
            _set(voice, VoiceDownloading(percent / 100));
          },
        );
    _running.remove(voice);
    if (!ref.mounted) return;
    final failure = switch (result) {
      Err(:final failure) when failure.kind != AppFailureKind.cancelled =>
        failure,
      _ => null,
    };
    _set(voice, _statusOf(voice, failure: failure));
    ref.invalidate(adhanVoicesProvider);
  }

  void cancel(Muadhin voice) => _running[voice]?.cancel();

  /// Frees the space. A voice that is chosen gives way to the bundled one.
  Future<void> delete(Muadhin voice) async {
    if (ref.read(adhanPreviewProvider) == voice) {
      await ref.read(adhanPreviewProvider.notifier).toggle(voice);
    }
    final file = _fileOf(voice);
    if (file.existsSync()) file.deleteSync();
    if (!ref.mounted) return;
    _set(voice, _statusOf(voice));
    ref.invalidate(adhanVoicesProvider);
    if (ref.read(adhanSettingsControllerProvider).muadhin == voice) {
      await ref
          .read(adhanSettingsControllerProvider.notifier)
          .setMuadhin(Muadhin.aaqib);
    }
  }

  /// Uses [link] instead of the catalog's, or the catalog's again for `null`.
  Future<void> setLink(Muadhin voice, Uri? link) async {
    await ref
        .read(preferencesServiceProvider)
        .setAdhanVoiceLink(voice.key, link?.toString());
    if (ref.mounted) _set(voice, _statusOf(voice));
  }
}
