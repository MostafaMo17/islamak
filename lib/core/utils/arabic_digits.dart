extension ArabicDigits on String {
  static final RegExp _western = RegExp('[0-9]');

  /// Replaces 0-9 with ٠-٩. Never put a middle dot next to the result: it looks
  /// like a zero. Use an Arabic comma.
  String toArabicDigits() => replaceAllMapped(
    _western,
    (match) => String.fromCharCode(0x0660 + int.parse(match[0]!)),
  );
}

/// `+٣`, `−٣` or `٠`. Isolated left to right, or Arabic text around it would
/// move the sign to the other side of the number.
String signedArabic(int value) {
  if (value == 0) return '٠';
  final sign = value > 0 ? '+' : '\u2212';
  return '\u2066$sign${value.abs()}\u2069'.toArabicDigits();
}
