import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/prayer_times/application/adhan_settings_controller.dart';

/// The reminder before the adhan, how many minutes ahead it comes, and what a silent
/// phone does.
class AdhanReminderForm extends ConsumerWidget {
  const AdhanReminderForm({super.key});

  static const List<int> _choices = [5, 10, 15, 20, 30];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(adhanSettingsControllerProvider);
    final controller = ref.read(adhanSettingsControllerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          title: const Text('تنبيه قبل الأذان'),
          value: settings.preAdhanEnabled,
          onChanged: controller.setPreAdhanEnabled,
        ),
        if (settings.preAdhanEnabled)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                // A restored backup may hold another number.
                for (final minutes in {..._choices, settings.preAdhanMinutes})
                  ChoiceChip(
                    label: Text('$minutes دقيقة'.toArabicDigits()),
                    showCheckmark: false,
                    selected: settings.preAdhanMinutes == minutes,
                    onSelected: (_) => controller.setPreAdhanMinutes(minutes),
                  ),
              ],
            ),
          ),
        const Divider(),
        SwitchListTile(
          title: const Text('احترام الوضع الصامت للهاتف'),
          subtitle: Text(
            settings.respectSilentMode
                ? 'يهتز الهاتف فقط إذا كان صامتًا.'
                : 'يرن الأذان مثل المنبه، حتى والهاتف صامت.',
          ),
          value: settings.respectSilentMode,
          onChanged: controller.setRespectSilentMode,
        ),
      ],
    );
  }
}
