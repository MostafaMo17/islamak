import 'package:sakina/core/utils/arabic_normalizer.dart';

final RegExp _separators = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// Turns what the user typed into a safe FTS5 expression: every word must
/// match and may be incomplete. Returns `null` when nothing is searchable.
///
/// Words are quoted, so FTS5 operators typed by the user are plain text.
String? buildFtsPrefixQuery(String input) {
  final words = ArabicNormalizer.normalize(input)
      .split(_separators)
      .where((word) => word.isNotEmpty);
  if (words.isEmpty) return null;
  return words.map((word) => '"$word"*').join(' ');
}
