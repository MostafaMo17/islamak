import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_json_mappers.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/features/prayer_times/application/prayer_settings_controller.dart';
import 'package:sakina/features/prayer_times/application/prayer_times_providers.dart';
import 'package:sakina/features/prayer_times/data/adhan_prayer_times_calculator.dart';
import 'package:sakina/features/prayer_times/domain/daily_prayer_times.dart';
import 'package:sakina/features/prayer_times/domain/prayer_calendar.dart';
import 'package:sakina/features/prayer_times/domain/prayer_settings.dart';
import 'package:sakina/features/qibla/application/qibla_controller.dart';

import '../helpers/test_environment.dart';

const _calculator = AdhanPrayerTimesCalculator();
const _cairo = PrayerLocation(
  latitude: 30.0444,
  longitude: 31.2357,
  timeZone: 'Africa/Cairo',
);

PrayerSettings _settings({
  CalcMethod method = CalcMethod.egyptian,
  AsrMadhab madhab = AsrMadhab.standard,
  Map<PrayerSlot, int> adjustments = const {},
}) => PrayerSettings(
  calcMethod: method,
  madhab: madhab,
  hijriOffsetDays: 0,
  adjustments: adjustments,
);

void main() {
  group('calculation', () {
    // From the public Aladhan API: Fajr, sunrise, Dhuhr, Asr, Maghrib, Isha.
    // Winter and summer, so that daylight saving is covered.
    const reference = [
      (
        30.0444,
        31.2357,
        'Africa/Cairo',
        CalcMethod.egyptian,
        [
          '05:18 06:50 11:58 14:46 17:05 18:28',
          '04:21 06:04 13:01 16:38 19:58 21:29',
        ],
      ),
      (
        21.4225,
        39.8262,
        'Asia/Riyadh',
        CalcMethod.ummAlQura,
        [
          '05:36 06:58 12:23 15:27 17:49 19:19',
          '04:21 05:47 12:27 15:41 19:06 20:36',
        ],
      ),
      (
        25.2854,
        51.5310,
        'Asia/Qatar',
        CalcMethod.qatar,
        [
          '04:57 06:19 11:36 14:34 16:54 18:24',
          '03:25 04:53 11:40 15:05 18:27 19:57',
        ],
      ),
      (
        29.3759,
        47.9774,
        'Asia/Kuwait',
        CalcMethod.kuwait,
        [
          '05:17 06:42 11:51 14:40 16:59 18:22',
          '03:25 04:58 11:54 15:29 18:50 20:19',
        ],
      ),
      (
        36.7538,
        3.0588,
        'Africa/Algiers',
        CalcMethod.muslimWorldLeague,
        [
          '06:27 08:00 12:50 15:22 17:41 19:08',
          '03:53 05:40 12:54 16:45 20:07 21:47',
        ],
      ),
      (
        36.8065,
        10.1815,
        'Africa/Tunis',
        CalcMethod.karachi,
        [
          '05:59 07:32 12:22 14:54 17:12 18:45',
          '03:24 05:12 12:25 16:16 19:38 21:26',
        ],
      ),
      (
        33.5731,
        -7.5898,
        'Africa/Casablanca',
        CalcMethod.egyptian,
        [
          '05:58 07:34 12:33 15:13 17:32 18:58',
          '03:41 05:31 12:36 16:21 19:41 21:18',
        ],
      ),
    ];

    for (final (latitude, longitude, zone, method, days) in reference) {
      test('$zone matches an independent source to the minute or so', () {
        final dates = [DateTime(2026, 12, 30), DateTime(2027, 7, 15)];
        for (final (index, date) in dates.indexed) {
          final times = _calculator.calculate(
            date: date,
            location: PrayerLocation(
              latitude: latitude,
              longitude: longitude,
              timeZone: zone,
            ),
            settings: _settings(method: method),
          );
          for (final (i, expected) in days[index].split(' ').indexed) {
            final slot = PrayerSlot.values[i];
            final [hour, minute] = expected.split(':').map(int.parse).toList();
            final time = times[slot];
            expect(
              time.hour * 60 + time.minute,
              closeTo(hour * 60 + minute, 1),
              reason: '$zone $date ${slot.key}',
            );
            expect(time.day, date.day);
          }
        }
      });
    }

    test('manual minutes move exactly their own prayer', () {
      final date = DateTime(2027, 3, 1);
      DailyPrayerTimes times(Map<PrayerSlot, int> adjustments) =>
          _calculator.calculate(
            date: date,
            location: _cairo,
            settings: _settings(adjustments: adjustments),
          );
      final plain = times(const {});
      for (final slot in PrayerSlot.values) {
        for (final minutes in [-30, -1, 1, 30]) {
          final shifted = times({slot: minutes});
          for (final other in PrayerSlot.values) {
            expect(
              shifted[other].difference(plain[other]),
              Duration(minutes: other == slot ? minutes : 0),
              reason: '${slot.key} $minutes -> ${other.key}',
            );
          }
        }
      }
    });

    test('the Hanafi Asr is later and changes nothing else', () {
      DailyPrayerTimes times(AsrMadhab madhab) => _calculator.calculate(
        date: DateTime(2027, 3, 1),
        location: _cairo,
        settings: _settings(madhab: madhab),
      );
      final standard = times(AsrMadhab.standard);
      final hanafi = times(AsrMadhab.hanafi);
      for (final slot in PrayerSlot.values) {
        slot == PrayerSlot.asr
            ? expect(hanafi[slot].isAfter(standard[slot]), isTrue)
            : expect(hanafi[slot], standard[slot]);
      }
    });
  });

  group('PrayerCalendar', () {
    final calendar = PrayerCalendar(
      location: _cairo,
      settings: _settings(),
      calculator: _calculator,
    );
    // Cairo is at UTC+2 in winter. Fajr is at 5:18 and Isha at 18:28.
    DateTime cairo(int hour, int minute, {int day = 30}) =>
        DateTime.utc(2026, 12, day, hour - 2, minute);

    test('reads the clock of the city, not of the phone', () {
      final moment = calendar.momentAt(DateTime.utc(2026, 12, 30, 22, 30));
      expect((moment.localNow.day, moment.localNow.hour), (31, 0));
      expect(moment.next, PrayerSlot.fajr);
      expect(moment.isNextToday, isTrue);
      expect(moment.nextTime.day, 31);
    });

    test('moves to the next prayer at the exact minute', () {
      final before = calendar.momentAt(cairo(5, 17));
      expect(before.next, PrayerSlot.fajr);
      expect(before.current, isNull);
      expect(before.remaining, const Duration(minutes: 1));

      final at = calendar.momentAt(cairo(5, 18));
      expect(at.next, PrayerSlot.dhuhr);
      expect(at.current, PrayerSlot.fajr);
    });

    test('no prayer is current between sunrise and Dhuhr', () {
      expect(calendar.momentAt(cairo(9, 0)).current, isNull);
    });

    test("after Isha it counts down to tomorrow's Fajr", () {
      final moment = calendar.momentAt(cairo(20, 0));
      expect(moment.current, PrayerSlot.isha);
      expect(moment.next, PrayerSlot.fajr);
      expect(moment.isNextToday, isFalse);
      expect(moment.nextTime.day, 31);
      expect(moment.remaining.inHours, 9);
    });
  });

  group('bundled cities', () {
    final cities = citiesFromJson(readBundledCities());

    test('have unique ids and names', () {
      expect({for (final c in cities) c.id.value}, hasLength(cities.length));
      expect({
        for (final c in cities) c.nameAr.value,
      }, hasLength(cities.length));
    });

    test('have a known time zone and plausible coordinates', () {
      for (final city in cities) {
        final times = _calculator.calculate(
          date: DateTime(2027, 3, 21),
          location: PrayerLocation(
            latitude: city.latitude.value,
            longitude: city.longitude.value,
            timeZone: city.timeZone.value,
          ),
          settings: _settings(method: city.defaultCalcMethod.value),
        );
        // Swapped or mistyped coordinates would move solar noon away from
        // midday on the city's clock.
        final noon = times[PrayerSlot.dhuhr];
        expect(
          noon.hour * 60 + noon.minute,
          inInclusiveRange(11 * 60 + 15, 13 * 60 + 15),
          reason: city.nameAr.value,
        );
      }
    });
  });

  group('providers', () {
    late AppDatabase database;
    late ProviderContainer container;

    setUp(() async {
      database = createTestDatabase();
      await importBundledCities(database);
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

    PrayerSettingsController settings() =>
        container.read(prayerSettingsControllerProvider.notifier);

    test('there is nothing to show until a place is chosen', () async {
      expect(await container.read(prayerCalendarProvider.future), isNull);
      final qibla = await container.read(qiblaControllerProvider.future);
      expect(qibla.bearing, isNull);
    });

    test('search ignores spelling and finds governorates', () async {
      Future<List<String>> search(String query) async {
        final subscription = container.listen(
          citySearchProvider(query),
          (_, _) {},
        );
        final cities = await container.read(citySearchProvider(query).future);
        subscription.close();
        return [for (final city in cities) city.nameAr];
      }

      expect(await search('الاسكندريه'), ['الإسكندرية']);
      expect(await search('أسوان'), ['أسوان']);
      expect(await search('الدقهلية'), ['المنصورة']);
      expect((await search('')).first, 'القاهرة');
      expect((await search('')).length, greaterThan(60));
      expect(await search('لندن'), isEmpty);
    });

    test('a chosen city wins over GPS and brings its method', () async {
      await settings().useGpsLocation(_cairo);
      final cities = container.read(citiesRepositoryProvider);
      await settings().selectCity((await cities.search('مكة')).single);

      final location = await container.read(prayerLocationProvider.future);
      expect(location!.label, 'مكة المكرمة');
      expect(location.timeZone, 'Asia/Riyadh');
      expect(
        container.read(prayerSettingsControllerProvider).calcMethod,
        CalcMethod.ummAlQura,
      );
    });

    test('resetting offsets keeps the place and the method', () async {
      final cities = container.read(citiesRepositoryProvider);
      await settings().selectCity((await cities.search('دبي')).single);
      await settings().setAdjustment(PrayerSlot.asr, 7);
      await settings().setHijriOffsetDays(-1);
      await settings().resetOffsets();

      final state = container.read(prayerSettingsControllerProvider);
      expect(state.adjustments.values, everyElement(0));
      expect(state.hijriOffsetDays, 0);
      expect(state.calcMethod, CalcMethod.dubai);
      expect(state.cityId, isNotNull);
    });

    test('the qibla of Cairo points south-east', () async {
      await settings().useGpsLocation(_cairo);
      final state = await container.read(qiblaControllerProvider.future);
      expect(state.bearing, closeTo(136, 1));
      expect(state.hasCompass, isFalse);
    });
  });
}
