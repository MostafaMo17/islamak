import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/features/prayer_times/domain/prayer_settings.dart';

final class City {
  const City({
    required this.id,
    required this.countryNameAr,
    required this.location,
    required this.defaultCalcMethod,
  });

  final int id;
  final String countryNameAr;
  final PrayerLocation location;
  final CalcMethod defaultCalcMethod;
}

abstract interface class CitiesRepository {
  Future<City?> byId(int id);
  Future<List<City>> search(String query);
}
