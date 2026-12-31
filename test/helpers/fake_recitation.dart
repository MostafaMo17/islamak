import 'dart:async';

import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/features/audio/domain/recitation_backend.dart';
import 'package:sakina/features/audio/domain/repeat_plan.dart';

/// Records what the controller asks for; the test plays the part of the player.
class FakeRecitationBackend implements RecitationBackend {
  final StreamController<PlayerEvent> _events = StreamController.broadcast(
    sync: true,
  );
  final List<({String source, String title, String subtitle, int start})>
  loads = [];
  final List<String> log = [];
  PlayerMarker? marker;
  String subtitle = '';
  bool isBroken = false;

  void report(PlayerEvent event) => _events.add(event);

  /// The current ayah has been recited.
  void reachMarker() => report(PlayerMarkerReached(marker!.position));

  @override
  Stream<PlayerEvent> get events => _events.stream;

  @override
  Future<Result<void>> load({
    required String source,
    required String title,
    required String subtitle,
    int start = 0,
  }) async {
    loads.add((source: source, title: title, subtitle: subtitle, start: start));
    log.add('load $start');
    this.subtitle = subtitle;
    return isBroken
        ? const Err(AppFailure(AppFailureKind.platform))
        : const Ok(null);
  }

  @override
  Future<void> play() async => log.add('play');

  @override
  Future<void> pause() async => log.add('pause');

  @override
  Future<void> seek(int position) async => log.add('seek $position');

  @override
  Future<void> setMarker(PlayerMarker marker) async => this.marker = marker;

  @override
  Future<void> setSubtitle(String subtitle) async => this.subtitle = subtitle;

  @override
  Future<void> stop() async => log.add('stop');
}
