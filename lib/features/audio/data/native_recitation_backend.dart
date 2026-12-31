import 'dart:async';

import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/native_channel.dart';
import 'package:sakina/features/audio/domain/recitation_backend.dart';
import 'package:sakina/features/audio/domain/repeat_plan.dart';

/// The Dart end of `RecitationChannel.kt`.
class NativeRecitationBackend implements RecitationBackend {
  NativeRecitationBackend(this._native) {
    _native.listen((method, arguments) async {
      if (method != 'onEvent') return;
      final event = eventFromMap(
        (arguments! as Map<Object?, Object?>).cast<String, Object?>(),
      );
      if (event != null) _events.add(event);
    });
  }

  final NativeChannel _native;
  final StreamController<PlayerEvent> _events = StreamController.broadcast();

  void dispose() {
    _native.listen(null);
    _events.close();
  }

  /// `null` for an event this version does not know.
  static PlayerEvent? eventFromMap(Map<String, Object?> map) {
    int position() => map['position']! as int;
    return switch (map['event']) {
      'prepared' => PlayerPrepared(map['duration']! as int),
      'playing' => PlayerPlaying(isPlaying: map['value']! as bool),
      'buffering' => PlayerBuffering(isBuffering: map['value']! as bool),
      'position' => PlayerPosition(position()),
      'marker' => PlayerMarkerReached(position()),
      'completed' => const PlayerCompleted(),
      'error' => PlayerFailed('${map['code']}'),
      'stopped' => const PlayerStopped(),
      'command' => switch (map['name']) {
        'next' => const PlayerNextPressed(),
        'previous' => const PlayerPreviousPressed(),
        'seeked' => PlayerSeeked(position()),
        _ => null,
      },
      _ => null,
    };
  }

  @override
  Stream<PlayerEvent> get events => _events.stream;

  @override
  Future<Result<void>> load({
    required String source,
    required String title,
    required String subtitle,
    int start = 0,
  }) => _native.run('load', {
    'source': source,
    'title': title,
    'subtitle': subtitle,
    'start': start,
  });

  @override
  Future<void> play() => _native.run('play');

  @override
  Future<void> pause() => _native.run('pause');

  @override
  Future<void> seek(int position) =>
      _native.run('seek', {'position': position});

  @override
  Future<void> setMarker(PlayerMarker marker) => _native.run('setMarker', {
    'position': marker.position,
    'target': marker.target ?? -1,
  });

  @override
  Future<void> setSubtitle(String subtitle) =>
      _native.run('setSubtitle', {'subtitle': subtitle});

  @override
  Future<void> stop() => _native.run('stop');
}
