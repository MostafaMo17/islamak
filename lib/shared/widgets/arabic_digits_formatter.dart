import 'package:flutter/services.dart';
import 'package:sakina/core/utils/arabic_digits.dart';

/// Lets only digits into a field and shows them as ٠-٩, whatever was typed.
class ArabicDigitsFormatter extends TextInputFormatter {
  const ArabicDigitsFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = [
      for (final character in newValue.text.split(''))
        if (parseArabicInt(character) case final digit?)
          '$digit'.toArabicDigits(),
    ].join();
    // Every digit is one character, so the cursor stays where it was.
    return digits.length == newValue.text.length
        ? newValue.copyWith(text: digits)
        : TextEditingValue(
            text: digits,
            selection: TextSelection.collapsed(offset: digits.length),
          );
  }
}
