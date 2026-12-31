import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/audio/application/audio_providers.dart';
import 'package:sakina/features/audio/domain/recitation_backend.dart';
import 'package:sakina/features/audio/domain/reciter.dart';
import 'package:sakina/features/audio/domain/repeat_plan.dart';

enum RecitationStatus { loading, playing, paused, failed }

/// What is being recited now.
final class Recitation {
  const Recitation({
    required this.reciter,
    required this.surah,
    required this.status,
    required this.ayahRepeat,
    required this.afterSurah,
    this.ayah,
    this.position = 0,
    this.duration = 0,
  });

  final Reciter reciter;
  final SurahInfo surah;
  final RecitationStatus status;

  /// `null` when the recording does not say where its ayahs are.
  final int? ayah;
  final int ayahRepeat;
  final AfterSurah afterSurah;

  /// In milliseconds.
  final int position;
  final int duration;

  bool get isPlaying => status == RecitationStatus.playing;

  Recitation copyWith({
    RecitationStatus? status,
    int? ayah,
    int? ayahRepeat,
    AfterSurah? afterSurah,
    int? position,
    int? duration,
  }) => Recitation(
    reciter: reciter,
    surah: surah,
    status: status ?? this.status,
    ayah: ayah ?? this.ayah,
    ayahRepeat: ayahRepeat ?? this.ayahRepeat,
    afterSurah: afterSurah ?? this.afterSurah,
    position: position ?? this.position,
    duration: duration ?? this.duration,
  );
}

/// `null` while nothing is open.
final recitationControllerProvider =
    NotifierProvider<RecitationController, Recitation?>(
      RecitationController.new,
    );

/// The ayah to follow in the Mushaf, as in `ayahIdOf`.
final playingAyahIdProvider = Provider<int?>(
  (ref) => ref.watch(
    recitationControllerProvider.select(
      (recitation) => recitation?.ayah == null || !recitation!.isPlaying
          ? null
          : ayahIdOf(recitation.surah.id, recitation.ayah!),
    ),
  ),
);

/// Tells the player what to do and follows what it reports. The decisions about
/// ayahs are in [RepeatPlan].
class RecitationController extends Notifier<Recitation?> {
  RepeatPlan? _plan;
  int _ayahRepeat = 1;
  AfterSurah _afterSurah = AfterSurah.stop;

  /// Raised with every new surah, so that a slow answer for the previous one is
  /// ignored.
  int _generation = 0;

  /// The player reports its end a moment after [stop], when the next surah may
  /// already be loading.
  bool _expectsStop = false;

  RecitationBackend get _backend => ref.read(recitationBackendProvider);

  @override
  Recitation? build() {
    final subscription = ref
        .watch(recitationBackendProvider)
        .events
        .listen(_onEvent);
    ref.onDispose(subscription.cancel);
    return null;
  }

  // --- Commands ---

  /// From the phone when the surah has been downloaded, else from the internet.
  Future<void> play({required int surahId, int ayah = 1}) async {
    final generation = ++_generation;
    final reciter = await ref.read(reciterProvider.future);
    final surahs = await readSurahInfos(ref);
    final surah = surahs.where((surah) => surah.id == surahId).firstOrNull;
    if (surah == null || generation != _generation || !ref.mounted) return;
    _plan = null;
    state = Recitation(
      reciter: reciter,
      surah: surah,
      status: RecitationStatus.loading,
      ayah: ayah,
      ayahRepeat: _ayahRepeat,
      afterSurah: _afterSurah,
    );

    final store = await ref.read(recitationStoreProvider.future);
    final timings = await store.timingsOf(
      reciter,
      surahId,
      ayahCount: surah.ayahCount,
    );
    if (generation != _generation || !ref.mounted) return;
    final plan = _plan = timings.isEmpty
        ? null
        : RepeatPlan(timings, ayah: ayah, ayahRepeat: _ayahRepeat);
    state = Recitation(
      reciter: reciter,
      surah: surah,
      status: RecitationStatus.loading,
      ayah: plan?.ayah,
      ayahRepeat: _ayahRepeat,
      afterSurah: _afterSurah,
    );
    final result = await _backend.load(
      source:
          store.pathOf(reciter, surahId) ?? reciter.audioOf(surahId).toString(),
      title: 'سورة ${surah.nameAr}',
      subtitle: _subtitle(reciter, plan?.ayah),
      // The first ayah with the basmala before it.
      start: plan == null || ayah == 1 ? 0 : plan.startOfAyah,
    );
    if (!result.isOk && generation == _generation && ref.mounted) _fail();
  }

  Future<void> toggle() async {
    final current = state;
    switch (current?.status) {
      case RecitationStatus.playing:
        await _backend.pause();
      case RecitationStatus.paused:
        await _backend.play();
      case RecitationStatus.failed:
        await play(surahId: current!.surah.id, ayah: current.ayah ?? 1);
      case RecitationStatus.loading || null:
    }
  }

  Future<void> stop() async {
    _generation++;
    _plan = null;
    state = null;
    _expectsStop = true;
    await _backend.stop();
  }

  /// The next ayah, or the next surah without ayahs.
  Future<void> next() async {
    final plan = _plan;
    if (plan == null || plan.isLastAyah) return _nextSurah();
    await _seekToAyah(plan.ayah + 1);
  }

  /// The beginning of this ayah, or the one before when it has just begun.
  Future<void> previous() async {
    final plan = _plan;
    if (plan == null) return seek(0);
    final hasJustBegun = (state?.position ?? 0) - plan.startOfAyah < 2000;
    await _seekToAyah(hasJustBegun ? plan.ayah - 1 : plan.ayah);
  }

  Future<void> seek(int position) async {
    await _backend.seek(position);
    _follow(position);
  }

  void setAyahRepeat(int repeat) {
    _ayahRepeat = repeat;
    _plan?.setAyahRepeat(repeat);
    state = state?.copyWith(ayahRepeat: repeat);
    _setMarker();
  }

  void setAfterSurah(AfterSurah value) {
    _afterSurah = value;
    state = state?.copyWith(afterSurah: value);
  }

  /// Goes on with another reciter at the same ayah.
  Future<void> changeReciter(Reciter reciter) async {
    await ref.read(reciterProvider.notifier).select(reciter);
    final current = state;
    if (current != null) {
      await play(surahId: current.surah.id, ayah: current.ayah ?? 1);
    }
  }

  // --- Reports from the player ---

  void _onEvent(PlayerEvent event) {
    if (event is PlayerStopped && _expectsStop) {
      _expectsStop = false;
      return;
    }
    if (state == null) return;
    switch (event) {
      case PlayerPrepared(:final duration):
        _expectsStop = false;
        state = state!.copyWith(duration: duration);
        _setMarker();
      case PlayerPlaying(:final isPlaying):
        state = state!.copyWith(
          status: isPlaying
              ? RecitationStatus.playing
              : RecitationStatus.paused,
        );
      case PlayerBuffering(:final isBuffering):
        state = state!.copyWith(
          status: isBuffering
              ? RecitationStatus.loading
              : RecitationStatus.playing,
        );
      case PlayerPosition(:final position):
        state = state!.copyWith(position: position);
      case PlayerMarkerReached():
        // After the last ayah the recording runs out by itself.
        if (_plan?.finishAyah() ?? false) _showAyah();
      case PlayerCompleted():
        unawaited(_onCompleted());
      case PlayerFailed():
        _fail();
      case PlayerStopped():
        // After a failure the message stays, with a way to try again.
        if (state!.status != RecitationStatus.failed) state = null;
      case PlayerNextPressed():
        unawaited(next());
      case PlayerPreviousPressed():
        unawaited(previous());
      case PlayerSeeked(:final position):
        _follow(position);
    }
  }

  Future<void> _onCompleted() async {
    final plan = _plan;
    // The recording can end before the last ayah does, by its own timings.
    if (plan != null && plan.isLastAyah && plan.marker.target != null) {
      plan.finishAyah();
      await _backend.seek(plan.startOfAyah);
      await _backend.play();
      _showAyah();
      return;
    }
    switch (_afterSurah) {
      case AfterSurah.stop:
        await stop();
      case AfterSurah.repeat:
        plan?.jumpTo(1);
        await _backend.seek(0);
        await _backend.play();
        _showAyah();
      case AfterSurah.next:
        await _nextSurah();
    }
  }

  Future<void> _nextSurah() async {
    final surahId = state?.surah.id;
    if (surahId == null) return;
    if (surahId >= AppConstants.totalSurahs) return stop();
    await play(surahId: surahId + 1);
  }

  Future<void> _seekToAyah(int ayah) async {
    final plan = _plan!;
    await _backend.seek(plan.jumpTo(ayah));
    state = state?.copyWith(position: plan.startOfAyah);
    _showAyah();
  }

  void _follow(int position) {
    _plan?.syncTo(position);
    state = state?.copyWith(position: position);
    _showAyah();
  }

  void _showAyah() {
    final plan = _plan;
    final current = state;
    if (plan == null || current == null) return;
    if (current.ayah != plan.ayah) {
      state = current.copyWith(ayah: plan.ayah);
      unawaited(_backend.setSubtitle(_subtitle(current.reciter, plan.ayah)));
    }
    _setMarker();
  }

  void _setMarker() {
    if (_plan case final plan?) unawaited(_backend.setMarker(plan.marker));
  }

  void _fail() => state = state?.copyWith(status: RecitationStatus.failed);

  static String _subtitle(Reciter reciter, int? ayah) => ayah == null
      ? reciter.nameAr
      : '${reciter.nameAr}، الآية $ayah'.toArabicDigits();
}
