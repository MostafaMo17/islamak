import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/download_service.dart';
import 'package:sakina/core/utils/audio_file_check.dart';
import 'package:sakina/core/utils/file_size.dart';

import '../../helpers/fake_downloads.dart';

void main() {
  late HttpServer server;
  late Directory folder;
  late File target;
  late Future<void> Function(HttpRequest request) answer;
  final ranges = <String?>[];
  final service = HttpDownloadService(
    allowsPlainHttp: true,
    retryDelay: Duration.zero,
  );

  Uri url([String path = 'a.mp3']) =>
      Uri.parse('http://${server.address.host}:${server.port}/$path');

  AppFailureKind? failureOf(Result<Object?> result) => switch (result) {
    Err(:final failure) => failure.kind,
    Ok() => null,
  };

  Future<void> send(HttpRequest request, List<int> bytes) async {
    request.response.contentLength = bytes.length;
    request.response.add(bytes);
    await request.response.close();
  }

  setUp(() async {
    folder = createTestStorage();
    target = File('${folder.path}/voices/a.mp3');
    ranges.clear();
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) {
      ranges.add(request.headers.value('range'));
      answer(request).ignore();
    });
  });
  tearDown(() => server.close(force: true));

  test('saves the whole file and reports progress', () async {
    final bytes = fakeMp3();
    answer = (request) => send(request, bytes);
    final progress = <(int, int?)>[];
    final result = await service.download(
      url(),
      target,
      onProgress: (received, total) => progress.add((received, total)),
      validate: isPlayableAudioFile,
    );
    expect(failureOf(result), isNull);
    expect(target.readAsBytesSync(), bytes);
    expect(progress.first, (0, bytes.length));
    expect(progress.last, (bytes.length, bytes.length));
    expect(folder.listSync(recursive: true).whereType<File>(), hasLength(1));
  });

  test('continues where a broken connection stopped', () async {
    final bytes = fakeMp3();
    final half = bytes.length ~/ 2;
    answer = (request) async {
      final range = request.headers.value('range');
      if (range == null) {
        // Promises everything, sends half and hangs up.
        final socket = await request.response.detachSocket(writeHeaders: false);
        socket.write(
          'HTTP/1.1 200 OK\r\ncontent-length: ${bytes.length}\r\n\r\n',
        );
        socket.add(bytes.sublist(0, half));
        await socket.flush();
        socket.destroy();
        return;
      }
      final start = int.parse(range.replaceAll(RegExp(r'\D'), ''));
      request.response.statusCode = HttpStatus.partialContent;
      await send(request, bytes.sublist(start));
    };
    expect(failureOf(await service.download(url(), target)), isNull);
    expect(target.readAsBytesSync(), bytes);
    expect(ranges, hasLength(2));
    expect(ranges.last, startsWith('bytes='));
  });

  test('an invalid file never replaces a good one', () async {
    target.parent.createSync();
    target.writeAsStringSync('the old one');
    final page = Uint8List.fromList(
      List.filled(40000, 0x20)..setAll(0, '<!DOCTYPE html>'.codeUnits),
    );
    answer = (request) => send(request, page);
    final result = await service.download(
      url(),
      target,
      validate: isPlayableAudioFile,
    );
    expect(failureOf(result), AppFailureKind.invalidData);
    expect(target.readAsStringSync(), 'the old one');
    expect(File('${target.path}.part').existsSync(), isFalse);
  });

  test('stops at once when cancelled, even on a dead connection', () async {
    final cancellation = DownloadCancellation();
    answer = (request) async {
      request.response
        ..contentLength = 100000
        ..bufferOutput = false
        ..add(List.filled(1000, 0));
      // Never sends the rest.
      await cancellation.whenCancelled;
    };
    Timer(const Duration(milliseconds: 200), cancellation.cancel);
    final watch = Stopwatch()..start();
    final result = await service.download(
      url(),
      target,
      cancellation: cancellation,
    );
    expect(failureOf(result), AppFailureKind.cancelled);
    expect(watch.elapsed, lessThan(const Duration(seconds: 3)));
    expect(folder.listSync(recursive: true).whereType<File>(), isEmpty);
  });

  test('says what is wrong', () async {
    answer = (request) async {
      request.response.statusCode = 404;
      await request.response.close();
    };
    expect(
      failureOf(await service.download(url(), target)),
      AppFailureKind.notFound,
    );
    expect(ranges, hasLength(1));

    answer = (request) async {
      request.response.statusCode = 503;
      await request.response.close();
    };
    expect(
      failureOf(await service.download(url(), target)),
      AppFailureKind.network,
    );
    // The first one, and then every attempt.
    expect(ranges, hasLength(5));
  });

  test('never leaves https, not even through a redirect', () async {
    final strict = HttpDownloadService(retryDelay: Duration.zero);
    expect(
      failureOf(await strict.download(url(), target)),
      AppFailureKind.invalidData,
    );
    expect(ranges, isEmpty);

    answer = (request) async {
      await request.response.redirect(Uri.parse('ftp://example.org/a.mp3'));
    };
    expect(
      failureOf(await service.download(url(), target)),
      AppFailureKind.invalidData,
    );
  });

  test('recognises sounds by their contents', () async {
    Future<bool> check(List<int> bytes) {
      final file = File('${folder.path}/x')..writeAsBytesSync(bytes);
      return isPlayableAudioFile(file);
    }

    final mp3 = fakeMp3();
    expect(await check(mp3), isTrue);
    expect(
      await check([
        ...'ID3'.codeUnits,
        4,
        0,
        0,
        0,
        0,
        1,
        0,
        ...List.filled(128, 0),
        ...mp3,
      ]),
      isTrue,
    );
    expect(
      await check([0x1A, 0x45, 0xDF, 0xA3, ...List.filled(30000, 1)]),
      isTrue,
    );
    expect(
      await check([...'OggS'.codeUnits, ...List.filled(30000, 1)]),
      isTrue,
    );
    expect(await check(mp3.sublist(0, 5000)), isFalse, reason: 'too short');
    expect(await check(List.filled(30000, 0xFF)), isFalse);
    expect(await check(List.generate(30000, (i) => i * 7 % 256)), isFalse);
  });

  test('sizes read naturally', () {
    expect(formatFileSize(850 * 1024), '٨٥٠ ك.ب');
    expect(formatFileSize(2953783), '٢٫٨ م.ب');
    expect(formatFileSize(104 * 1024 * 1024), '١٠٤ م.ب');
    expect(formatFileSize(1300 * 1024 * 1024), '١٫٣ ج.ب');
  });
}
