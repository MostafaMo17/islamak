/// Folds Arabic text to a bare form so that search ignores tashkeel and
/// spelling variants. Apply it to both the indexed text and the query.
///
/// It cannot turn Uthmani spelling into modern spelling (`ٱلْعَـٰلَمِينَ` has no
/// alef after the ayn, `العالمين` does), so index the imla'i text of an ayah,
/// not its Uthmani text.
abstract final class ArabicNormalizer {
  /// Honorifics, harakat, combining hamza/madda, superscript alef, Quranic
  /// annotation signs, tatweel and invisible direction/joiner characters.
  static final RegExp _removed = RegExp(
    '[\u0610-\u061A\u0640\u064B-\u065F\u0670\u06D6-\u06ED\u08D3-\u08FF'
    '\u200B-\u200F\u202A-\u202E\u2066-\u2069\uFEFF]',
  );

  static final RegExp _whitespace = RegExp(r'\s+');

  static const Map<String, String> _folded = {
    'أ': 'ا',
    'إ': 'ا',
    'آ': 'ا',
    'ٱ': 'ا',
    'ٲ': 'ا',
    'ٳ': 'ا',
    'ة': 'ه',
    'ى': 'ي',
    'ئ': 'ي',
    'ؤ': 'و',
    // Persian/Urdu keyboards type these instead of the Arabic letters.
    'ی': 'ي',
    'ک': 'ك',
  };

  static final RegExp _foldable = RegExp('[${_folded.keys.join()}]');

  static String normalize(String input) {
    return input
        .replaceAll(_removed, '')
        .replaceAllMapped(_foldable, (match) => _folded[match[0]]!)
        .replaceAll(_whitespace, ' ')
        .trim();
  }
}
