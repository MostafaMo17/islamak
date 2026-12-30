import 'package:sakina/core/database/daos/fiqh_dao.dart';
import 'package:sakina/features/fiqh/domain/fiqh_entry.dart';

class DriftFiqhRepository implements FiqhRepository {
  const DriftFiqhRepository(this._dao);

  final FiqhDao _dao;

  @override
  Stream<List<FiqhEntry>> watchEntries() => _dao.watchEntries().map(
    (rows) => [
      for (final row in rows)
        FiqhEntry(
          id: row.id,
          category: row.category,
          title: row.title,
          content: row.content,
          isFavorite: row.isFavorite,
        ),
    ],
  );

  @override
  Future<void> setFavorite(int id, {required bool isFavorite}) =>
      _dao.setFavorite(id, isFavorite: isFavorite);
}
