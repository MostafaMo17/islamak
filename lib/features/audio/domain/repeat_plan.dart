import 'package:sakina/features/audio/domain/ayah_timing.dart';

/// What happens at the end of a surah.
enum AfterSurah {
  stop('توقف'),
  repeat('كرّر السورة'),
  next('السورة التالية');

  const AfterSurah(this.labelAr);

  final String labelAr;
}

/// When the player reaches [position], it jumps to [target], or simply goes on
/// when that is `null`. Either way it reports back.
typedef PlayerMarker = ({int position, int? target});

/// Which ayah is being recited and how often it still has to be repeated. Pure
/// logic: the player only executes the [marker].
class RepeatPlan {
  RepeatPlan(this.timings, {required int ayah, this.ayahRepeat = 1})
    : _index = ayah - 1,
      _left = _playsOf(ayahRepeat) {
    assert(ayah >= 1 && ayah <= timings.length, 'ayah $ayah');
  }

  /// Without an end, until the listener moves on.
  static const int endless = 0;

  /// The choices for memorising.
  static const List<int> choices = [1, 3, 5, endless];

  final List<AyahTiming> timings;

  /// How often each ayah is recited, or [endless].
  int ayahRepeat;

  int _index;

  /// Plays left, including the current one. `null` for endless.
  int? _left;

  static int? _playsOf(int repeat) => repeat == endless ? null : repeat;

  int get ayah => timings[_index].ayah;
  bool get isLastAyah => _index == timings.length - 1;
  int get startOfAyah => timings[_index].start;

  /// 1 for the first time.
  int get round => _left == null ? 1 : ayahRepeat - _left! + 1;

  bool get _repeatsAgain => _left == null || _left! > 1;

  PlayerMarker get marker => (
    position: timings[_index].end,
    target: _repeatsAgain ? timings[_index].start : null,
  );

  /// The current ayah has ended. Returns `false` when it was the last one for the
  /// last time.
  bool finishAyah() {
    if (_repeatsAgain) {
      if (_left != null) _left = _left! - 1;
      return true;
    }
    if (isLastAyah) return false;
    _moveTo(_index + 1);
    return true;
  }

  /// Goes to an ayah and returns where it starts.
  int jumpTo(int ayah) {
    _moveTo(ayah.clamp(1, timings.length) - 1);
    return startOfAyah;
  }

  /// The listener moved the slider.
  void syncTo(int position) {
    final next = timings.indexWhere((timing) => timing.start > position);
    _moveTo(
      next < 0
          ? timings.length - 1
          : next == 0
          ? 0
          : next - 1,
    );
  }

  void setAyahRepeat(int repeat) {
    ayahRepeat = repeat;
    _left = _playsOf(repeat);
  }

  void _moveTo(int index) {
    _index = index;
    _left = _playsOf(ayahRepeat);
  }
}
