import 'package:drift/drift.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/tables/library_tables.dart';
import 'package:sakina/core/utils/arabic_normalizer.dart';

part 'cities_dao.g.dart';

@DriftAccessor(tables: [Cities])
class CitiesDao extends DatabaseAccessor<AppDatabase> with _$CitiesDaoMixin {
  CitiesDao(super.attachedDatabase);

  Future<CityRow?> byId(int id) =>
      (select(cities)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Every city for an empty [input]. Keeps the order of the bundled file.
  Future<List<CityRow>> search(String input, {int limit = 200}) {
    final term = ArabicNormalizer.normalize(input);
    return (select(cities)
          ..where((t) => t.nameNormalized.contains(term))
          ..orderBy([(t) => OrderingTerm(expression: t.id)])
          ..limit(limit))
        .get();
  }

  Future<void> importCities(List<CitiesCompanion> rows) =>
      batch((batch) => batch.insertAllOnConflictUpdate(cities, rows));
}
