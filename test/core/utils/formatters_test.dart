import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/core/utils/date_key.dart';
import 'package:sakina/core/utils/hijri_formatter.dart';
import 'package:sakina/core/utils/time_formatter.dart';

void main() {
  group('TimeFormatter', () {
    test('formats 12-hour Arabic time', () {
      String at(int hour, int minute) =>
          TimeFormatter.time12h(DateTime(2026, 1, 1, hour, minute));
      expect(at(0, 5), '١٢:٠٥ ص');
      expect(at(5, 7), '٥:٠٧ ص');
      expect(at(11, 59), '١١:٥٩ ص');
      expect(at(12, 0), '١٢:٠٠ م');
      expect(at(18, 30), '٦:٣٠ م');
    });

    test('formats countdowns and never goes negative', () {
      const duration = Duration(hours: 1, minutes: 2, seconds: 3);
      expect(TimeFormatter.countdown(duration), '٠١:٠٢:٠٣');
      expect(TimeFormatter.countdown(const Duration(hours: 25)), '٢٥:٠٠:٠٠');
      expect(TimeFormatter.countdown(const Duration(seconds: -5)), '٠٠:٠٠:٠٠');
    });
  });

  test('signedArabic keeps the sign next to its number', () {
    expect(signedArabic(0), '٠');
    expect(signedArabic(12), '\u2066+١٢\u2069');
    expect(signedArabic(-3), '\u2066\u2212٣\u2069');
  });

  group('HijriFormatter', () {
    // Expected values come from the Unicode ICU calendars.
    test('follows Umm al-Qura inside the table', () {
      HijriDate on(int y, int m, int d) =>
          HijriFormatter.fromGregorian(DateTime(y, m, d));
      expect(on(1999, 12, 31), const HijriDate(1420, 9, 23));
      expect(on(2023, 7, 19), const HijriDate(1445, 1, 1));
      expect(on(2024, 3, 11), const HijriDate(1445, 9, 1));
      expect(on(2024, 7, 8), const HijriDate(1446, 1, 2));
      expect(on(2026, 12, 30), const HijriDate(1448, 7, 21));
      expect(on(2050, 6, 15), const HijriDate(1472, 9, 25));
    });

    test('falls back to the arithmetic calendar outside the table', () {
      expect(
        HijriFormatter.fromGregorian(DateTime(1970)),
        const HijriDate(1389, 10, 22),
      );
      expect(
        HijriFormatter.fromGregorian(DateTime(2078)),
        const HijriDate(1501, 2, 16),
      );
    });

    test('ignores the time of day', () {
      expect(
        HijriFormatter.fromGregorian(DateTime(2024, 3, 11, 23, 59)),
        const HijriDate(1445, 9, 1),
      );
    });

    test('every offset from -2 to +2 moves exactly that many days', () {
      final day = DateTime(2026, 12, 30);
      for (var offset = -2; offset <= 2; offset++) {
        expect(
          HijriFormatter.fromGregorian(day, offsetDays: offset),
          HijriDate(1448, 7, 21 + offset),
        );
      }
    });

    test('applies the user offset across a month boundary', () {
      final firstOfRamadan = DateTime(2024, 3, 11);
      expect(
        HijriFormatter.fromGregorian(firstOfRamadan, offsetDays: -1),
        const HijriDate(1445, 8, 29),
      );
      expect(
        HijriFormatter.fromGregorian(firstOfRamadan, offsetDays: 2),
        const HijriDate(1445, 9, 3),
      );
    });

    test('formats in Arabic and keeps the real weekday under an offset', () {
      final wednesday = DateTime(2026, 12, 30);
      expect(HijriFormatter.format(wednesday), 'الأربعاء ٢١ رجب ١٤٤٨ هـ');
      expect(
        HijriFormatter.format(wednesday, offsetDays: -1),
        'الأربعاء ٢٠ رجب ١٤٤٨ هـ',
      );
    });
  });

  test('dateKeyOf pads to YYYY-MM-DD', () {
    expect(dateKeyOf(DateTime(2027, 1, 5, 23, 59)), '2027-01-05');
  });
}
