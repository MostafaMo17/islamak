import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/prayer_times/application/adhan_settings_controller.dart';

/// Muadhin and the reminder before the adhan. Used by onboarding and settings.
class AdhanPreferencesForm extends ConsumerWidget {
  const AdhanPreferencesForm({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(adhanSettingsControllerProvider);
    final controller = ref.read(adhanSettingsControllerProvider.notifier);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final muadhin in Muadhin.values)
          ListTile(
            title: Text(muadhin.labelAr),
            selected: settings.muadhin == muadhin,
            trailing: settings.muadhin == muadhin
                ? Icon(Icons.check, color: scheme.primary)
                : null,
            onTap: () {
              ref.read(hapticsServiceProvider).selection();
              controller.setMuadhin(muadhin);
            },
          ),
        const Divider(),
        SwitchListTile(
          title: const Text('تذكير قبل الأذان'),
          subtitle: Text(
            'قبل الصلاة بـ ${settings.preAdhanMinutes} دقائق'.toArabicDigits(),
          ),
          value: settings.preAdhanEnabled,
          onChanged: controller.setPreAdhanEnabled,
        ),
      ],
    );
  }
}
