import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_json_mappers.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/features/prayer_times/application/prayer_times_providers.dart';
import 'package:sakina/features/prayer_times/prayer_times.dart';
import 'package:sakina/features/qibla/application/qibla_controller.dart';

import '../helpers/sample_content.dart';
import '../helpers/test_environment.dart';

void main() {
  late AppDatabase database;
  late ProviderContainer container;
  final day = DateTime(2027, 3, 1);
  const cairo = PrayerLocation(latitude: 30.0444, longitude: 31.2357);

  setUp(() async {
    database = createTestDatabase();
    await database.citiesDao.importCities(citiesFromJson(sampleCities));
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        preferencesServiceProvider.overrideWithValue(
          await createTestPreferences(),
        ),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await database.close();
  });

  Future<DailyPrayerTimes?> timesOf(DateTime day) async {
    final subscription = container.listen(
      dailyPrayerTimesProvider(day),
      (_, _) {},
    );
    final times = await container.read(dailyPrayerTimesProvider(day).future);
    subscription.close();
    return times;
  }

  test('there are no times and no qibla until a location is chosen', () async {
    expect(await timesOf(day), isNull);
    expect(
      (await container.read(qiblaControllerProvider.future)).bearing,
      isNull,
    );
  });

  test('settings change the calculated times', () async {
    final settings = container.read(prayerSettingsControllerProvider.notifier);
    await settings.useGpsLocation(cairo);
    final before = (await timesOf(day))!;
    final ordered = [for (final slot in PrayerSlot.values) before[slot]];
    expect(ordered, [...ordered]..sort());

    await settings.setAdjustment(PrayerSlot.fajr, 3);
    await settings.setAdjustment(PrayerSlot.isha, -2);
    await settings.setMadhab(AsrMadhab.hanafi);
    final after = (await timesOf(day))!;
    expect(
      after[PrayerSlot.fajr].difference(before[PrayerSlot.fajr]).inMinutes,
      3,
    );
    expect(
      after[PrayerSlot.isha].difference(before[PrayerSlot.isha]).inMinutes,
      -2,
    );
    expect(after[PrayerSlot.dhuhr], before[PrayerSlot.dhuhr]);
    expect(after[PrayerSlot.asr].isAfter(before[PrayerSlot.asr]), isTrue);
  });

  test('a chosen city wins over GPS and brings its method', () async {
    final settings = container.read(prayerSettingsControllerProvider.notifier);
    await settings.useGpsLocation(cairo);
    final makkah = (await container.read(citiesRepositoryProvider).byId(2))!;
    await settings.selectCity(makkah);

    final location = await container.read(prayerLocationProvider.future);
    expect(location!.label, 'مكة المكرمة');
    expect(
      container.read(prayerSettingsControllerProvider).calcMethod,
      CalcMethod.ummAlQura,
    );
  });

  test('the next prayer skips sunrise and ends after isha', () {
    DateTime at(int hour) => DateTime(2027, 3, 1, hour);
    final times = DailyPrayerTimes({
      PrayerSlot.fajr: at(5),
      PrayerSlot.sunrise: at(6),
      PrayerSlot.dhuhr: at(12),
      PrayerSlot.asr: at(15),
      PrayerSlot.maghrib: at(18),
      PrayerSlot.isha: at(19),
    });
    expect(times.nextPrayer(at(1)), PrayerSlot.fajr);
    expect(times.nextPrayer(at(5)), PrayerSlot.dhuhr);
    expect(times.nextPrayer(at(20)), isNull);
  });

  test('the qibla of Cairo points south-east', () async {
    await container
        .read(prayerSettingsControllerProvider.notifier)
        .useGpsLocation(cairo);
    final state = await container.read(qiblaControllerProvider.future);
    expect(state.bearing, closeTo(136, 1));
    expect(state.hasCompass, isFalse);
  });
}
