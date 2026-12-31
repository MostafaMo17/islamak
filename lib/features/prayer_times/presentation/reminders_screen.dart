import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/reminder_kind.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/time_formatter.dart';
import 'package:sakina/features/prayer_times/application/adhan_device_providers.dart';
import 'package:sakina/features/prayer_times/application/reminders_controller.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/grouped_card.dart';

/// Every optional reminder with its time.
class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(remindersControllerProvider);
    return AppPage(
      title: 'التذكيرات الهادئة',
      children: [
        Text(
          'كلها اختيارية وبلا صوت. تظهر بين إشعارات هاتفك، والضغط على التذكير '
          'يفتح صفحته مباشرة. قد تتأخر دقائق قليلة لتوفير البطارية.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        GroupedCard(
          children: [
            for (final MapEntry(key: kind, value: setting) in settings.entries)
              _ReminderRow(kind: kind, setting: setting),
          ],
        ),
      ],
    );
  }
}

class _ReminderRow extends ConsumerWidget {
  const _ReminderRow({required this.kind, required this.setting});

  final ReminderKind kind;
  final ReminderSetting setting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final controller = ref.read(remindersControllerProvider.notifier);
    final minutes = setting.minutesOfDay;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            title: Text(kind.labelAr, style: text.titleSmall),
            subtitle: Text(kind.detailAr, style: text.bodySmall),
            value: setting.isEnabled,
            onChanged: (isEnabled) async {
              await controller.setEnabled(kind, isEnabled: isEnabled);
              // Asked for only now, when it is needed.
              if (isEnabled) {
                await ref
                    .read(adhanSchedulerServiceProvider)
                    .askNotificationPermission();
                ref.invalidate(adhanPermissionsProvider);
              }
            },
          ),
          if (setting.isEnabled)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: ActionChip(
                avatar: const Icon(Icons.schedule_outlined),
                label: Text(
                  TimeFormatter.time12h(DateTime(2000, 1, 1, 0, minutes)),
                ),
                tooltip: 'وقت ${kind.labelAr}',
                onPressed: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(
                      hour: minutes ~/ 60,
                      minute: minutes % 60,
                    ),
                  );
                  if (time != null) {
                    await controller.setTime(
                      kind,
                      time.hour * 60 + time.minute,
                    );
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}
