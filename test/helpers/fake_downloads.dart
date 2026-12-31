import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/download_service.dart';

/// Silence as a valid MP3: [frames] frames of 417 bytes, 128 kbps at 44.1 kHz.
Uint8List fakeMp3({int frames = 60}) {
  const length = 144000 * 128 ~/ 44100;
  final bytes = Uint8List(frames * length);
  for (var i = 0; i < frames; i++) {
    bytes.setAll(i * length, const [0xFF, 0xFB, 0x90, 0x00]);
  }
  return bytes;
}

/// A folder that is deleted after the test.
Directory createTestStorage() {
  final directory = Directory.systemTemp.createTempSync('islamak-test');
  addTearDown(() {
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });
  return directory;
}

/// Answers without a network. A download waits until the test finishes it.
class FakeDownloads implements DownloadService {
  final List<Uri> requested = [];
  final Map<String, String> texts = {};

  DownloadProgress? _progress;
  Completer<Result<void>>? _pending;
  File? _target;

  bool get isBusy => _pending != null;

  void report(int received, int total) => _progress?.call(received, total);

  void succeed({Uint8List? bytes}) {
    _target!.parent.createSync(recursive: true);
    _target!.writeAsBytesSync(bytes ?? fakeMp3());
    _finish(const Ok(null));
  }

  void fail(AppFailureKind kind) => _finish(Err(AppFailure(kind)));

  void _finish(Result<void> result) {
    final pending = _pending;
    _pending = null;
    pending?.complete(result);
  }

  @override
  Future<Result<void>> download(
    Uri url,
    File target, {
    DownloadProgress? onProgress,
    DownloadCancellation? cancellation,
    Future<bool> Function(File file)? validate,
  }) {
    requested.add(url);
    _progress = onProgress;
    _target = target;
    final pending = _pending = Completer<Result<void>>();
    cancellation?.whenCancelled.then((_) {
      if (_pending == pending) fail(AppFailureKind.cancelled);
    });
    return pending.future;
  }

  @override
  Future<Result<String>> fetchText(
    Uri url, {
    DownloadCancellation? cancellation,
    int attempts = 1,
  }) async {
    requested.add(url);
    final text = texts['$url'];
    return text == null
        ? const Err(AppFailure(AppFailureKind.network))
        : Ok(text);
  }
}
