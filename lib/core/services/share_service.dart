import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:share_plus/share_plus.dart';

final shareServiceProvider = Provider<ShareService>(
  (ref) => const SystemShareService(),
);

/// Hands content to the system share sheet, which can also save it.
abstract interface class ShareService {
  Future<Result<void>> sharePng(Uint8List bytes, {required String fileName});
  Future<Result<void>> shareJson(String json, {required String fileName});
}

class SystemShareService implements ShareService {
  const SystemShareService();

  @override
  Future<Result<void>> sharePng(Uint8List bytes, {required String fileName}) =>
      _share(bytes, fileName, 'image/png');

  @override
  Future<Result<void>> shareJson(String json, {required String fileName}) =>
      _share(utf8.encode(json), fileName, 'application/json');

  Future<Result<void>> _share(
    Uint8List bytes,
    String fileName,
    String mimeType,
  ) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: mimeType)],
          fileNameOverrides: [fileName],
        ),
      );
      return const Ok(null);
    } on MissingPluginException {
      return const Err(AppFailure(AppFailureKind.unsupported, 'share'));
    } on PlatformException catch (error) {
      return Err(AppFailure(AppFailureKind.platform, error.message));
    }
  }
}
