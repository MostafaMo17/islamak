import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/appearance_controllers.dart';
import 'package:sakina/features/onboarding/onboarding.dart';
import 'package:sakina/shared/widgets/app_bottom_sheet.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/calm_link_card.dart';
import 'package:sakina/shared/widgets/section_header.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppPage(
      title: 'الإعدادات',
      children: [
        const SectionHeader('المظهر'),
        const _ThemeModeCard(),
        const SectionHeader('الأذان'),
        CalmLinkCard(
          icon: Icons.battery_saver_outlined,
          title: 'إرشادات البطارية',
          subtitle: 'ليصلك الأذان في وقته',
          onTap: () => _showBatteryGuidance(context),
        ),
        const SectionHeader('عام'),
        CalmLinkCard(
          icon: Icons.replay_outlined,
          title: 'إعادة عرض شاشة البداية',
          onTap: () =>
              ref.read(onboardingControllerProvider.notifier).restart(),
        ),
      ],
    );
  }

  static Future<void> _showBatteryGuidance(BuildContext context) {
    return showAppBottomSheet<void>(
      context,
      title: 'إرشادات البطارية',
      builder: (context) => const Text(
        'توقف بعض الهواتف التطبيقات في الخلفية لتوفير البطارية، فيتأخر الأذان. '
        'استثنِ التطبيق من تحسين البطارية في إعدادات هاتفك.',
      ),
    );
  }
}

class _ThemeModeCard extends ConsumerWidget {
  const _ThemeModeCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CalmCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: SegmentedButton<ThemeMode>(
        showSelectedIcon: false,
        style: const ButtonStyle(side: WidgetStatePropertyAll(BorderSide.none)),
        segments: const [
          ButtonSegment(
            value: ThemeMode.light,
            icon: Icon(Icons.light_mode_outlined),
            label: Text('فاتح'),
          ),
          ButtonSegment(
            value: ThemeMode.dark,
            icon: Icon(Icons.dark_mode_outlined),
            label: Text('داكن'),
          ),
          ButtonSegment(
            value: ThemeMode.system,
            icon: Icon(Icons.brightness_auto_outlined),
            label: Text('تلقائي'),
          ),
        ],
        selected: {ref.watch(themeModeControllerProvider)},
        onSelectionChanged: (selection) {
          ref.read(hapticsServiceProvider).selection();
          ref
              .read(themeModeControllerProvider.notifier)
              .select(selection.single);
        },
      ),
    );
  }
}
