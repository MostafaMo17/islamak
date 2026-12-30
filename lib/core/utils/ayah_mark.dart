import 'package:sakina/core/utils/arabic_digits.dart';

/// The end-of-ayah sign with its number, as the Quran font draws it: a rosette
/// around the number. Other fonts show it badly, see [toPlainAyahMarks].
String ayahMark(int number) => '\u06DD${'$number'.toArabicDigits()}';

final RegExp _mark = RegExp('[ \u00A0]?\u06DD([٠-٩]+)');

extension PlainAyahMarks on String {
  /// For text that leaves the app: `﴿١﴾` looks right in every font.
  String toPlainAyahMarks() =>
      replaceAllMapped(_mark, (match) => ' \uFD3F${match[1]}\uFD3E');
}
