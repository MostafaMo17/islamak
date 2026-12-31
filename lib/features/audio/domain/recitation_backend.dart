import 'package:sakina/core/error/result.dart';
import 'package:sakina/features/audio/domain/repeat_plan.dart';

/// What the player reports.
sealed class PlayerEvent {
  const PlayerEvent();
}

final class PlayerPrepared extends PlayerEvent {
  const PlayerPrepared(this.duration);

  final int duration;
}

final class PlayerPlaying extends PlayerEvent {
  const PlayerPlaying({required this.isPlaying});

  final bool isPlaying;
}

final class PlayerBuffering extends PlayerEvent {
  const PlayerBuffering({required this.isBuffering});

  final bool isBuffering;
}

final class PlayerPosition extends PlayerEvent {
  const PlayerPosition(this.position);

  final int position;
}

/// The marker at [position] was reached, and its jump has been done.
final class PlayerMarkerReached extends PlayerEvent {
  const PlayerMarkerReached(this.position);

  final int position;
}

final class PlayerCompleted extends PlayerEvent {
  const PlayerCompleted();
}

final class PlayerFailed extends PlayerEvent {
  const PlayerFailed(this.code);

  final String code;
}

/// Closed from the notification, by swiping the app away, or by [RecitationBackend.stop].
final class PlayerStopped extends PlayerEvent {
  const PlayerStopped();
}

/// Buttons of the lock screen or a headset.
final class PlayerNextPressed extends PlayerEvent {
  const PlayerNextPressed();
}

final class PlayerPreviousPressed extends PlayerEvent {
  const PlayerPreviousPressed();
}

final class PlayerSeeked extends PlayerEvent {
  const PlayerSeeked(this.position);

  final int position;
}

/// Plays one recording with the screen off, and shows it on the lock screen. All
/// positions are in milliseconds. Tests replace it with a fake.
abstract interface class RecitationBackend {
  Stream<PlayerEvent> get events;

  /// Stops whatever plays, and starts [source] as soon as it can.
  Future<Result<void>> load({
    required String source,
    required String title,
    required String subtitle,
    int start,
  });
  Future<void> play();
  Future<void> pause();
  Future<void> seek(int position);

  /// Replaces the previous marker. There is only ever one.
  Future<void> setMarker(PlayerMarker marker);
  Future<void> setSubtitle(String subtitle);
  Future<void> stop();
}
