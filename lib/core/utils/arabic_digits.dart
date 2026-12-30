extension ArabicDigits on String {
  static final RegExp _western = RegExp('[0-9]');

  /// Replaces 0-9 with ٠-٩.
  String toArabicDigits() => replaceAllMapped(
    _western,
    (match) => String.fromCharCode(0x0660 + int.parse(match[0]!)),
  );
}
