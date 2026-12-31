import 'package:sakina/core/utils/arabic_digits.dart';

/// `٨٥٠ ك.ب`, `٢٫٩ م.ب` or `١٫٢ ج.ب`.
String formatFileSize(int bytes) {
  const unit = 1024;
  String decimal(double value) =>
      value.toStringAsFixed(value < 10 ? 1 : 0).replaceAll('.', '٫');
  return switch (bytes) {
    < unit * unit => '${(bytes / unit).ceil()} ك.ب',
    < unit * unit * unit => '${decimal(bytes / unit / unit)} م.ب',
    _ => '${decimal(bytes / unit / unit / unit)} ج.ب',
  }.toArabicDigits();
}
