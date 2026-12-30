/// Folds Arabic text to a bare form so that search ignores tashkeel and
/// spelling variants. Apply it to both the indexed text and the query.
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

  /// Search text for a word in Uthmani spelling, used when a file has no modern
  /// (imla'i) spelling. Uthmani writes some alefs as a small sign that people
  /// type as a letter in one word (`العالمين`) and leave out in another
  /// (`الرحمن`), so this returns both forms. Rarer differences remain, which is
  /// why the imla'i text gives better results.
  static String normalizeUthmani(String input) {
    final plain = normalize(input);
    final withAlefs = normalize(
      input
          .replaceAll('\u0649\u0670', '\u0649')
          .replaceAll(RegExp('[\u0648\u0640]?\u0670'), '\u0627')
          .replaceAll(RegExp('\u0621[\u064B-\u0652]*\u0627'), '\u0627'),
    );
    return plain == withAlefs ? plain : '$plain $withAlefs';
  }
}
