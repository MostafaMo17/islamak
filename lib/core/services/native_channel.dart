import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';

final nativeChannelProvider = Provider<NativeChannel>((ref) => NativeChannel());

/// Calls into `MainActivity.kt`. Never throws: a missing native side, a refused
/// permission or a strange reply all come back as an [Err].
class NativeChannel {
  NativeChannel({
    this._channel = const MethodChannel(AppConstants.nativeChannel),
  });

  final MethodChannel _channel;

  /// Codes the Kotlin side sends. Any other code is a plain platform failure.
  static const Map<String, AppFailureKind> _kinds = {
    'PERMISSION_DENIED': AppFailureKind.permissionDenied,
    'LOCATION_DISABLED': AppFailureKind.serviceDisabled,
    'LOCATION_UNAVAILABLE': AppFailureKind.notFound,
    'VOICE_MISSING': AppFailureKind.notFound,
    'NOT_PLAYABLE': AppFailureKind.invalidData,
    'FILE_TOO_LARGE': AppFailureKind.invalidData,
    'UNREADABLE_FILE': AppFailureKind.invalidData,
  };

  Future<Result<void>> run(String method, [Map<String, Object?>? arguments]) =>
      call<void>(method, (_) {}, arguments);

  Future<Result<T>> call<T>(
    String method,
    T Function(Object? reply) parse, [
    Map<String, Object?>? arguments,
  ]) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return Err(AppFailure(AppFailureKind.unsupported, method));
    }
    try {
      return Ok(parse(await _channel.invokeMethod<Object?>(method, arguments)));
    } on MissingPluginException {
      return Err(AppFailure(AppFailureKind.unsupported, method));
    } on PlatformException catch (error) {
      return Err(
        AppFailure(
          _kinds[error.code] ?? AppFailureKind.platform,
          '$method: ${error.code} ${error.message}',
        ),
      );
    } on TypeError catch (error) {
      return Err(AppFailure(AppFailureKind.invalidData, '$method: $error'));
    }
  }

  /// Receives calls from Kotlin. Only one listener at a time.
  void listen(
    Future<void> Function(String method, Object? arguments)? handler,
  ) => _channel.setMethodCallHandler(
    handler == null ? null : (call) => handler(call.method, call.arguments),
  );

  /// The reply as a map with string keys.
  static Map<String, Object?> asMap(Object? reply) =>
      (reply! as Map<Object?, Object?>).cast<String, Object?>();
}
