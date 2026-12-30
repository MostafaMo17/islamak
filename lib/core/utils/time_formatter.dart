import 'package:sakina/core/utils/arabic_digits.dart';

abstract final class TimeFormatter {
  /// `٥:٠٧ ص`
  static String time12h(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final period = time.hour < 12 ? 'ص' : 'م';
    return '$hour:${_twoDigits(time.minute)} $period'.toArabicDigits();
  }

  /// `٠١:٠٢:٠٣`. Pair with `AppTypography.countdown`. Never goes below zero.
  static String countdown(Duration remaining) {
    final seconds = remaining.isNegative ? 0 : remaining.inSeconds;
    return [
      seconds ~/ 3600,
      seconds ~/ 60 % 60,
      seconds % 60,
    ].map(_twoDigits).join(':').toArabicDigits();
  }

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
