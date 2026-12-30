final class FiqhEntry {
  const FiqhEntry({
    required this.id,
    required this.category,
    required this.title,
    required this.content,
    required this.isFavorite,
  });

  final int id;
  final String category;
  final String title;
  final String content;
  final bool isFavorite;
}

abstract interface class FiqhRepository {
  Stream<List<FiqhEntry>> watchEntries();
  Future<void> setFavorite(int id, {required bool isFavorite});
}
