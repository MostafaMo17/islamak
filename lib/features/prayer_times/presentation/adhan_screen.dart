import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/features/prayer_times/application/adhan_device_providers.dart';
import 'package:sakina/features/prayer_times/application/adhan_settings_controller.dart';
import 'package:sakina/features/prayer_times/presentation/widgets/adhan_permission_checklist.dart';
import 'package:sakina/features/prayer_times/presentation/widgets/adhan_reminder_form.dart';
import 'package:sakina/features/prayer_times/presentation/widgets/muadhin_picker.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/section_header.dart';

/// Permissions, voice, reminder and a real test of the adhan.
class AdhanScreen extends ConsumerWidget {
  const AdhanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permissions = ref.watch(adhanPermissionsProvider).value;
    final settings = ref.watch(adhanSettingsControllerProvider);
    return AppPage(
      title: 'الأذان',
      children: [
        if (permissions != null) ...[
          const SectionHeader('صلاحيات الأذان'),
          CalmCard(child: AdhanPermissionChecklist(permissions: permissions)),
        ],
        const SectionHeader('صوت المؤذن'),
        const CalmCard(padding: EdgeInsets.zero, child: MuadhinPicker()),
        const SectionHeader('التنبيه والوضع الصامت'),
        CalmCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              const AdhanReminderForm(),
              const Divider(),
              SwitchListTile(
                title: const Text('احترام الوضع الصامت للهاتف'),
                subtitle: Text(
                  settings.respectSilentMode
                      ? 'يهتز الهاتف فقط إذا كان صامتًا.'
                      : 'يرن الأذان مثل المنبه، حتى والهاتف صامت.',
                ),
                value: settings.respectSilentMode,
                onChanged: ref
                    .read(adhanSettingsControllerProvider.notifier)
                    .setRespectSilentMode,
              ),
            ],
          ),
        ),
        if (permissions != null) ...[
          const SectionHeader('جرّب بنفسك'),
          _TestCard(isExact: permissions.exactAlarms),
        ],
      ],
    );
  }
}

class _TestCard extends ConsumerWidget {
  const _TestCard({required this.isExact});

  final bool isExact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.read(adhanSchedulerServiceProvider);
    return CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(
            isExact
                ? 'اضغط ثم أقفل الشاشة لترى الأذان كما يأتي في وقته.'
                : 'قد تتأخر التجربة دقائق حتى تفعّل المنبهات الدقيقة.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          FilledButton(
            onPressed: () => _run(
              context,
              service.scheduleSingleTest,
              'يرن الأذان بعد ١٠ ثوانٍ. أقفل الشاشة الآن.',
            ),
            child: const Text('جرّب الأذان بعد ١٠ ثواني'),
          ),
          OutlinedButton(
            onPressed: () => _run(
              context,
              service.scheduleTestPreAdhanReminder,
              'يصلك التنبيه بعد ٥ ثوانٍ.',
            ),
            child: const Text('جرّب تنبيه ما قبل الأذان'),
          ),
        ],
      ),
    );
  }

  static Future<void> _run(
    BuildContext context,
    Future<Result<void>> Function() test,
    String message,
  ) async {
    final result = await test();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(result.isOk ? message : 'تعذّر بدء التجربة.')),
      );
  }
}
