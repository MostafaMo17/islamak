import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/core/database/fts_query.dart';
import 'package:sakina/core/utils/arabic_normalizer.dart';

void main() {
  group('ArabicNormalizer', () {
    const cases = <String, (String input, String expected)>{
      'strips harakat': ('الْحَمْدُ لِلَّهِ رَبِّ', 'الحمد لله رب'),
      'strips tanween': ('كِتَابًا كِتَابٌ كِتَابٍ', 'كتابا كتاب كتاب'),
      'strips tatweel': ('الرحـــمن', 'الرحمن'),
      'strips superscript alef': ('ٱلرَّحْمَـٰنِ', 'الرحمن'),
      'strips Quranic annotation signs': ('عَلَيۡهِمۡۖ ۝', 'عليهم'),
      'strips honorific signs': ('محمد\u0610', 'محمد'),
      'strips invisible characters': ('\u200Fسلام\u200C\uFEFF', 'سلام'),
      'unifies alef forms': ('أحمد إيمان آمن ٱسم', 'احمد ايمان امن اسم'),
      'folds teh marbuta': ('رحمة', 'رحمه'),
      'folds alef maksura': ('هدى موسى', 'هدي موسي'),
      'folds hamza carriers': ('مؤمن سئل', 'مومن سيل'),
      'folds Persian yeh and keheh': ('کریم', 'كريم'),
      'collapses whitespace': ('  قل \n\t هو  ', 'قل هو'),
      'leaves other text alone': ('Surah 2 ٢', 'Surah 2 ٢'),
      'accepts an empty string': ('', ''),
      'reduces diacritics alone to nothing': ('\u064E\u0651', ''),
    };
    cases.forEach((description, value) {
      test(description, () {
        expect(ArabicNormalizer.normalize(value.$1), value.$2);
      });
    });

    test('treats composed and decomposed hamza alike', () {
      expect(
        ArabicNormalizer.normalize('\u0627\u0654\u062D\u062F'),
        ArabicNormalizer.normalize('\u0623\u062D\u062F'),
      );
    });

    test('is idempotent', () {
      for (final (input, _) in cases.values) {
        final once = ArabicNormalizer.normalize(input);
        expect(ArabicNormalizer.normalize(once), once);
      }
    });
  });

  group('buildFtsPrefixQuery', () {
    test('quotes and prefixes every normalized word', () {
      expect(buildFtsPrefixQuery('رَبِّ العَالَ'), '"رب"* "العال"*');
    });

    test('returns null when nothing is searchable', () {
      for (final input in ['', '   ', '"', '*()-:', '\u064E']) {
        expect(buildFtsPrefixQuery(input), isNull, reason: input);
      }
    });
  });
}
