import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/daos/cities_dao.dart';
import 'package:sakina/features/prayer_times/domain/city.dart';
import 'package:sakina/features/prayer_times/domain/prayer_settings.dart';

class DriftCitiesRepository implements CitiesRepository {
  const DriftCitiesRepository(this._dao);

  final CitiesDao _dao;

  @override
  Future<City?> byId(int id) async {
    final row = await _dao.byId(id);
    return row == null ? null : _toCity(row);
  }

  @override
  Future<List<City>> search(String query) async => [
    for (final row in await _dao.search(query)) _toCity(row),
  ];

  static City _toCity(CityRow row) => City(
    id: row.id,
    nameAr: row.nameAr,
    regionAr: row.regionAr,
    countryNameAr: row.countryNameAr,
    location: PrayerLocation(
      latitude: row.latitude,
      longitude: row.longitude,
      countryCode: row.countryCode,
      label: row.nameAr,
      timeZone: row.timeZone,
    ),
    defaultCalcMethod: row.defaultCalcMethod,
  );
}
