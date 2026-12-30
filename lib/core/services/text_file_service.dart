import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';

final textFileServiceProvider = Provider<TextFileService>(
  (ref) => const SystemTextFileService(),
);

abstract interface class TextFileService {
  /// Lets the user choose a JSON file and reads it. `Ok(null)` when they close
  /// the picker without choosing.
  Future<Result<String?>> openJson();
}

class SystemTextFileService implements TextFileService {
  const SystemTextFileService();

  @override
  Future<Result<String?>> openJson() async {
    try {
      final file = await openFile(
        acceptedTypeGroups: const [
          // Some Android file managers label JSON as plain text or as binary.
          XTypeGroup(
            label: 'JSON',
            extensions: ['json'],
            mimeTypes: [
              'application/json',
              'text/plain',
              'application/octet-stream',
            ],
          ),
        ],
      );
      return Ok(file == null ? null : utf8.decode(await file.readAsBytes()));
    } on MissingPluginException {
      return const Err(AppFailure(AppFailureKind.unsupported, 'openJson'));
    } on PlatformException catch (error) {
      return Err(AppFailure(AppFailureKind.platform, error.message));
    } on FormatException catch (error) {
      return Err(AppFailure(AppFailureKind.invalidData, error.message));
    }
  }
}
