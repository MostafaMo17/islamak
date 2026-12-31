import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/core/utils/umm_al_qura_data.dart';

final class HijriDate {
  const HijriDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  @override
  bool operator ==(Object other) =>
      other is HijriDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => '$year-$month-$day';
}

/// Offline Hijri dates: Umm al-Qura where the table covers the date, otherwise
/// the arithmetic calendar. Local moon sighting can differ, which is what
/// `offsetDays` (the user's setting) corrects.
abstract final class HijriFormatter {
  static const List<String> monthNames = [
    'المحرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  static const List<String> _weekdays = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static String weekday(DateTime date) => _weekdays[date.weekday - 1];

  static HijriDate fromGregorian(DateTime date, {int offsetDays = 0}) {
    // UTC midnight avoids daylight-saving days that are not 24 hours long.
    final day = DateTime.utc(date.year, date.month, date.day + offsetDays);
    return _ummAlQura(day) ?? _arithmetic(day);
  }

  /// `الأربعاء ٢١ رجب ١٤٤٨ هـ`. The offset never changes the weekday.
  static String format(DateTime date, {int offsetDays = 0}) {
    final hijri = fromGregorian(date, offsetDays: offsetDays);
    final month = monthNames[hijri.month - 1];
    return '${weekday(date)} ${hijri.day} $month ${hijri.year} هـ'
        .toArabicDigits();
  }

  static HijriDate? _ummAlQura(DateTime day) {
    var remaining = day.difference(ummAlQuraEpoch).inDays;
    if (remaining < 0) return null;
    for (var y = 0; y < ummAlQuraMonthMasks.length; y++) {
      for (var month = 0; month < 12; month++) {
        final length = 29 + (ummAlQuraMonthMasks[y] >> month & 1);
        if (remaining < length) {
          return HijriDate(ummAlQuraFirstYear + y, month + 1, remaining + 1);
        }
        remaining -= length;
      }
    }
    return null;
  }

  /// Civil calendar with a 30-year cycle of 11 leap years (10,631 days).
  static HijriDate _arithmetic(DateTime day) {
    const unixEpochJulianDay = 2440588;
    const hijriEpochJulianDay = 1948440;
    final julianDay =
        day.difference(DateTime.utc(1970)).inDays + unixEpochJulianDay;
    final elapsed = julianDay - hijriEpochJulianDay;

    final year = (30 * elapsed + 10646) ~/ 10631;
    final dayOfYear = elapsed - ((year - 1) * 354 + (3 + 11 * year) ~/ 30);
    final month = ((dayOfYear + 0.5) / 29.5).floor().clamp(0, 11);
    final monthStart = (29.5 * month).ceil();
    return HijriDate(year, month + 1, dayOfYear - monthStart + 1);
  }
}
