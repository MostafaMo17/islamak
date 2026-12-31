import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/constants/reminder_kind.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/khatmah/khatmah.dart';

typedef ReminderSetting = ({bool isEnabled, int minutesOfDay});

final remindersControllerProvider =
    NotifierProvider<RemindersController, Map<ReminderKind, ReminderSetting>>(
      RemindersController.new,
    );

class RemindersController extends Notifier<Map<ReminderKind, ReminderSetting>> {
  @override
  Map<ReminderKind, ReminderSetting> build() =>
      _read(ref.watch(preferencesServiceProvider));

  Future<void> setEnabled(ReminderKind kind, {required bool isEnabled}) =>
      _save((p) => p.setReminderEnabled(kind, isEnabled));

  Future<void> setTime(ReminderKind kind, int minutesOfDay) =>
      _save((p) => p.setReminderMinutes(kind, minutesOfDay));

  Future<void> _save(Future<void> Function(PreferencesService) write) async {
    final preferences = ref.read(preferencesServiceProvider);
    await write(preferences);
    if (ref.mounted) state = _read(preferences);
  }

  static Map<ReminderKind, ReminderSetting> _read(PreferencesService p) => {
    for (final kind in ReminderKind.values)
      kind: (
        isEnabled: p.reminderEnabled(kind),
        minutesOfDay: p.reminderMinutes(kind),
      ),
  };
}

/// What Android has to know. [khatmahPage] is where the running khatmah goes on,
/// or `null` without one, when there is nothing to be reminded of.
List<QuietReminder> buildReminders(
  Map<ReminderKind, ReminderSetting> settings, {
  required int? khatmahPage,
}) => [
  for (final MapEntry(key: kind, value: setting) in settings.entries)
    if (setting.isEnabled)
      if (_contentOf(kind, khatmahPage) case (:final text, :final route))
        QuietReminder(
          id: kind.key,
          title: kind.labelAr,
          text: text,
          route: route,
          minutesOfDay: setting.minutesOfDay,
          weekday: kind.weekday,
        ),
];

({String text, String route})? _contentOf(ReminderKind kind, int? page) =>
    switch (kind) {
      ReminderKind.friday => (
        text: 'جمعة مباركة. لا تنسَ سورة الكهف والإكثار من الصلاة على النبي ﷺ.',
        route: AppRoutes.quranAyah(ayahIdOf(18, 1)),
      ),
      ReminderKind.morningAdhkar => (
        text: 'ابدأ يومك بأذكار الصباح.',
        route: AppRoutes.adhkarCategory('morning'),
      ),
      ReminderKind.eveningAdhkar => (
        text: 'حان وقت أذكار المساء.',
        route: AppRoutes.adhkarCategory('evening'),
      ),
      ReminderKind.khatmah =>
        page == null
            ? null
            : (
                text: 'وِردك في انتظارك، تابع من صفحة $page.'.toArabicDigits(),
                route: AppRoutes.quranPage(page),
              ),
      ReminderKind.sadaqah => (
        text:
            'ادعُ بالرحمة والمغفرة لـ ${AppConstants.dedicationName}، ولجميع '
            'موتى المسلمين.',
        route: AppRoutes.sadaqah,
      ),
    };

/// Sends the reminders to Android whenever they or the khatmah change. `App` keeps
/// it alive.
final reminderSyncProvider = Provider<void>((ref) {
  final service = ref.watch(adhanSchedulerServiceProvider);
  final settings = ref.watch(remindersControllerProvider);
  final khatmahPage = ref.watch(
    khatmahSummaryProvider.select((summary) => summary?.currentPage),
  );
  final timer = Timer(
    const Duration(milliseconds: 500),
    () => unawaited(
      service.scheduleReminders(
        buildReminders(settings, khatmahPage: khatmahPage),
      ),
    ),
  );
  ref.onDispose(timer.cancel);
});
