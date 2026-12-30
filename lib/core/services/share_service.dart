import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/native_channel.dart';

final shareServiceProvider = Provider<ShareService>(
  (ref) => NativeShareService(ref.watch(nativeChannelProvider)),
);

/// Opens the Android share sheet, which can also save the file.
abstract interface class ShareService {
  Future<Result<void>> sharePng(
    Uint8List bytes, {
    required String fileName,
    String? text,
  });
  Future<Result<void>> shareJson(String json, {required String fileName});
  Future<Result<void>> shareText(String text);
}

class NativeShareService implements ShareService {
  const NativeShareService(this._native);

  final NativeChannel _native;

  @override
  Future<Result<void>> sharePng(
    Uint8List bytes, {
    required String fileName,
    String? text,
  }) => _native.run('shareImageBytes', {
    'bytes': bytes,
    'fileName': fileName,
    'text': text,
  });

  @override
  Future<Result<void>> shareJson(String json, {required String fileName}) =>
      _native.run('shareTextFile', {
        'bytes': utf8.encode(json),
        'fileName': fileName,
      });

  @override
  Future<Result<void>> shareText(String text) =>
      _native.run('shareText', {'text': text});
}
