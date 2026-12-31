import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';

final downloadServiceProvider = Provider<DownloadService>(
  (ref) => HttpDownloadService(),
);

/// Lets the user stop a download.
class DownloadCancellation {
  final Completer<void> _completer = Completer<void>();

  bool get isCancelled => _completer.isCompleted;
  Future<void> get whenCancelled => _completer.future;

  void cancel() {
    if (!isCancelled) _completer.complete();
  }
}

/// [total] is `null` when the server does not say.
typedef DownloadProgress = void Function(int received, int? total);

/// The only code in the app that uses the internet, apart from the player when
/// it streams. Nothing here runs unless the user asked for a download.
abstract interface class DownloadService {
  /// Writes [url] to [target].
  ///
  /// The data goes to `<target>.part` first and gets its name only when it is
  /// complete and [validate] accepts it, so [target] is either the whole file or
  /// whatever was there before.
  Future<Result<void>> download(
    Uri url,
    File target, {
    DownloadProgress? onProgress,
    DownloadCancellation? cancellation,
    Future<bool> Function(File file)? validate,
  });

  /// For small files. [attempts] is how often a broken connection is retried.
  Future<Result<String>> fetchText(
    Uri url, {
    DownloadCancellation? cancellation,
    int attempts,
  });
}

class HttpDownloadService implements DownloadService {
  HttpDownloadService({
    this._createClient = HttpClient.new,
    this._allowsPlainHttp = false,
    this._retryDelay = const Duration(seconds: 2),
  });

  static const Duration _timeout = Duration(seconds: 30);

  /// Mobile connections break. Each attempt continues where the last one ended.
  static const int _attempts = 4;

  final HttpClient Function() _createClient;

  /// Only for the local server of a test.
  final bool _allowsPlainHttp;
  final Duration _retryDelay;

  bool _isAllowed(Uri url) =>
      url.isScheme('https') || (_allowsPlainHttp && url.isScheme('http'));

  @override
  Future<Result<void>> download(
    Uri url,
    File target, {
    DownloadProgress? onProgress,
    DownloadCancellation? cancellation,
    Future<bool> Function(File file)? validate,
  }) async {
    final part = File('${target.path}.part');
    try {
      await target.parent.create(recursive: true);
      if (part.existsSync()) await part.delete();
      final failure = await _withRetries(
        cancellation,
        (client) => _receive(client, url, part, onProgress, cancellation),
      );
      if (failure != null) return Err(failure);
      if (validate != null && !await validate(part)) {
        return const Err(AppFailure(AppFailureKind.invalidData, 'validation'));
      }
      await part.rename(target.path);
      return const Ok(null);
    } on FileSystemException catch (error) {
      return Err(AppFailure(AppFailureKind.platform, '$error'));
    } finally {
      try {
        if (part.existsSync()) await part.delete();
      } on FileSystemException {
        // Overwritten by the next attempt.
      }
    }
  }

  @override
  Future<Result<String>> fetchText(
    Uri url, {
    DownloadCancellation? cancellation,
    int attempts = _attempts,
  }) async {
    var text = '';
    final failure = await _withRetries(cancellation, attempts: attempts, (
      client,
    ) async {
      final response = await _open(client, url, isCompressed: true);
      if (response.statusCode != HttpStatus.ok) {
        return _failureOf(response.statusCode);
      }
      text = await response.timeout(_timeout).transform(utf8.decoder).join();
      return null;
    });
    return failure == null ? Ok(text) : Err(failure);
  }

  /// Runs [attempt] until it succeeds, fails for good, or was tried too often.
  /// Returns `null` on success.
  Future<AppFailure?> _withRetries(
    DownloadCancellation? cancellation,
    Future<AppFailure?> Function(HttpClient client) attempt, {
    int attempts = _attempts,
  }) async {
    const cancelled = AppFailure(AppFailureKind.cancelled);
    AppFailure? last;
    for (var i = 0; i < attempts; i++) {
      if (cancellation?.isCancelled ?? false) return cancelled;
      if (i > 0) {
        await Future.any([
          Future<void>.delayed(_retryDelay * i),
          ?cancellation?.whenCancelled,
        ]);
      }
      final client = _createClient()..connectionTimeout = _timeout;
      // Closing the client is what ends a transfer that is under way.
      unawaited(
        cancellation?.whenCancelled.then((_) => client.close(force: true)),
      );
      try {
        last = await attempt(client);
        if (last == null || last.kind != AppFailureKind.network) return last;
      } on _Interrupted {
        last = const AppFailure(AppFailureKind.network, 'interrupted');
      } on IOException catch (error) {
        if (error is FileSystemException) rethrow;
        last = AppFailure(AppFailureKind.network, '$error');
      } on TimeoutException {
        last = const AppFailure(AppFailureKind.network, 'timeout');
      } on FormatException catch (error) {
        return AppFailure(AppFailureKind.invalidData, '$error');
      } finally {
        client.close(force: true);
      }
      if (cancellation?.isCancelled ?? false) return cancelled;
    }
    return last;
  }

  /// Follows redirects itself, so that none can leave https.
  Future<HttpClientResponse> _open(
    HttpClient client,
    Uri url, {
    int offset = 0,
    bool isCompressed = false,
  }) async {
    var current = url;
    for (var hop = 0; hop < 6; hop++) {
      if (!_isAllowed(current)) {
        throw FormatException('not https', '$current');
      }
      final request = await client.getUrl(current).timeout(_timeout);
      request
        ..followRedirects = false
        // Says what it is, and nothing about the user.
        ..headers.set(HttpHeaders.userAgentHeader, 'Islamak');
      // Text shrinks a lot. A file has to arrive as it is, to count its bytes.
      if (!isCompressed) {
        request.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
      }
      if (offset > 0) {
        request.headers.set(HttpHeaders.rangeHeader, 'bytes=$offset-');
      }
      final response = await request.close().timeout(_timeout);
      if (!response.isRedirect) return response;
      final location = response.headers.value(HttpHeaders.locationHeader);
      await response.drain<void>();
      if (location == null) throw const FormatException('empty redirect');
      current = current.resolve(location);
    }
    throw const FormatException('too many redirects');
  }

  Future<AppFailure?> _receive(
    HttpClient client,
    Uri url,
    File part,
    DownloadProgress? onProgress,
    DownloadCancellation? cancellation,
  ) async {
    var received = part.existsSync() ? await part.length() : 0;
    final response = await _open(client, url, offset: received);
    final isContinued = response.statusCode == HttpStatus.partialContent;
    if (!isContinued && response.statusCode != HttpStatus.ok) {
      return _failureOf(response.statusCode);
    }
    // A server that ignores the range sends everything again.
    if (!isContinued) received = 0;
    final length = response.contentLength;
    final total = length < 0 ? null : received + length;

    // Written piece by piece as it arrives, so a large file never fills the memory.
    final output = part.openSync(
      mode: isContinued ? FileMode.append : FileMode.write,
    );
    final done = Completer<void>();
    void finish([Object? error]) {
      if (done.isCompleted) return;
      error == null ? done.complete() : done.completeError(error);
    }

    onProgress?.call(received, total);
    final subscription = response
        .timeout(_timeout)
        .listen(
          (chunk) {
            if (done.isCompleted) return;
            try {
              output.writeFromSync(chunk);
            } on FileSystemException catch (error) {
              return finish(error);
            }
            received += chunk.length;
            onProgress?.call(received, total);
          },
          onDone: finish,
          onError: finish,
          cancelOnError: true,
        );
    // Closing the connection does not always end the stream.
    unawaited(
      cancellation?.whenCancelled.then((_) => finish(const _Interrupted())),
    );
    try {
      await done.future;
    } finally {
      unawaited(subscription.cancel());
      output.closeSync();
    }
    if (total != null && received < total) throw const _Interrupted();
    return null;
  }

  static AppFailure _failureOf(int status) => AppFailure(
    status == HttpStatus.notFound || status == HttpStatus.gone
        ? AppFailureKind.notFound
        // A server that is busy may answer the next attempt.
        : AppFailureKind.network,
    'HTTP $status',
  );
}

class _Interrupted implements Exception {
  const _Interrupted();
}
