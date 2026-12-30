import 'dart:math';

import 'package:sakina/features/prayer_times/domain/city.dart';

/// Great-circle distance in kilometres.
double distanceKm(
  double latitudeA,
  double longitudeA,
  double latitudeB,
  double longitudeB,
) {
  const earthRadiusKm = 6371;
  double radians(double degrees) => degrees * pi / 180;
  double squared(double value) => value * value;
  final chord =
      squared(sin(radians(latitudeB - latitudeA) / 2)) +
      cos(radians(latitudeA)) *
          cos(radians(latitudeB)) *
          squared(sin(radians(longitudeB - longitudeA) / 2));
  return 2 * earthRadiusKm * asin(min(1, sqrt(chord)));
}

/// `null` only for an empty list.
({City city, double distanceKm})? nearestCity(
  Iterable<City> cities,
  double latitude,
  double longitude,
) {
  ({City city, double distanceKm})? nearest;
  for (final city in cities) {
    final distance = distanceKm(
      latitude,
      longitude,
      city.location.latitude,
      city.location.longitude,
    );
    if (nearest == null || distance < nearest.distanceKm) {
      nearest = (city: city, distanceKm: distance);
    }
  }
  return nearest;
}
