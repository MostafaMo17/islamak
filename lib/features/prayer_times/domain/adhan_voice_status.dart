import 'package:sakina/core/error/app_failure.dart';

/// Whether a voice has its sound, and what can be done if not.
sealed class AdhanVoiceStatus {
  const AdhanVoiceStatus();

  bool get isReady => this is VoiceBundled || this is VoiceDownloaded;
}

final class VoiceBundled extends AdhanVoiceStatus {
  const VoiceBundled();
}

final class VoiceDownloaded extends AdhanVoiceStatus {
  const VoiceDownloaded(this.bytes);

  final int bytes;
}

final class VoiceDownloading extends AdhanVoiceStatus {
  const VoiceDownloading(this.progress);

  /// 0 to 1, or `null` while the size is unknown.
  final double? progress;
}

final class VoiceDownloadable extends AdhanVoiceStatus {
  const VoiceDownloadable({this.sizeKb, this.failure});

  final int? sizeKb;

  /// Why the last attempt did not work.
  final AppFailure? failure;
}

/// Nobody has given us a link to a recording that may be shared.
final class VoiceUnavailable extends AdhanVoiceStatus {
  const VoiceUnavailable();
}

/// A link the user typed, or `null` when it cannot be a direct https link.
Uri? parseVoiceLink(String input) {
  final uri = Uri.tryParse(input.trim());
  if (uri == null || !uri.isScheme('https') || !uri.host.contains('.')) {
    return null;
  }
  return uri;
}
