import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/appearance_controllers.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/onboarding/onboarding.dart';
import 'package:sakina/features/quran/quran.dart';
import 'package:sakina/features/settings/application/dedication_setting_controller.dart';
import 'package:sakina/features/settings/presentation/widgets/sources_sheet.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/calm_link_card.dart';
import 'package:sakina/shared/widgets/grouped_card.dart';
import 'package:sakina/shared/widgets/section_header.dart';
import 'package:sakina/shared/widgets/share_app_button.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppPage(
      title: 'الإعدادات',
      children: [
        const SectionHeader('المظهر'),
        _ChoiceCard<ThemeMode>(
          value: ref.watch(themeModeControllerProvider),
          options: const {
            ThemeMode.light: 'فاتح',
            ThemeMode.dark: 'داكن',
            ThemeMode.system: 'النظام',
          },
          onChanged: ref.read(themeModeControllerProvider.notifier).select,
        ),
        const _FontScaleCard(),
        const SectionHeader('المصحف'),
        _ChoiceCard<MushafReadingTheme>(
          value: ref.watch(
            mushafSettingsControllerProvider.select((s) => s.readingTheme),
          ),
          options: {
            for (final theme in MushafReadingTheme.values) theme: theme.labelAr,
          },
          onChanged: ref
              .read(mushafSettingsControllerProvider.notifier)
              .setReadingTheme,
        ),
        const QuranContentCard(),
        CalmLinkCard(
          icon: Icons.library_books_outlined,
          title: 'التفاسير الإضافية',
          subtitle: 'تنزيل تفسير السعدي، أو إضافة تفسير من ملف',
          onTap: () => context.go(AppRoutes.tafsirPacks),
        ),
        const SectionHeader('الصلاة والأذان'),
        GroupedCard(
          children: [
            GroupedLink(
              icon: Icons.schedule_outlined,
              title: 'المواقيت',
              subtitle: 'طريقة الحساب وتعديل الدقائق والتاريخ الهجري',
              onTap: () => context.go(AppRoutes.prayerTimes),
            ),
            GroupedLink(
              icon: Icons.notifications_active_outlined,
              title: 'الأذان والأصوات',
              subtitle: 'صوت المؤذن والتنبيه والصلاحيات',
              onTap: () => context.go(AppRoutes.adhan),
            ),
            GroupedLink(
              icon: Icons.notifications_none_outlined,
              title: 'التذكيرات الهادئة',
              subtitle: 'الجمعة والأذكار وورد الختمة',
              onTap: () => context.go(AppRoutes.reminders),
            ),
            GroupedLink(
              icon: Icons.battery_saver_outlined,
              title: 'إرشادات البطارية',
              subtitle: 'إن تأخر الأذان على هاتفك',
              onTap: () => context.go(AppRoutes.batteryGuide),
            ),
          ],
        ),
        const SectionHeader('عام'),
        GroupedCard(
          children: [
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
              ),
              title: Text(
                'شاشة الصدقة الجارية عند الفتح',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              value: ref.watch(dedicationSettingProvider),
              onChanged: ref.read(dedicationSettingProvider.notifier).set,
            ),
            GroupedLink(
              icon: Icons.save_outlined,
              title: 'النسخ الاحتياطي والاستعادة',
              subtitle: 'تبقى بياناتك على جهازك',
              onTap: () => context.go(AppRoutes.backup),
            ),
            GroupedLink(
              icon: Icons.replay_outlined,
              title: 'إعادة عرض شاشة البداية',
              onTap: () =>
                  ref.read(onboardingControllerProvider.notifier).restart(),
            ),
          ],
        ),
        const SectionHeader('حول التطبيق'),
        const _AboutCard(),
        const ShareAppButton(),
      ],
    );
  }
}

class _ChoiceCard<T> extends ConsumerWidget {
  const _ChoiceCard({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CalmCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: SegmentedButton<T>(
        showSelectedIcon: false,
        style: const ButtonStyle(side: WidgetStatePropertyAll(BorderSide.none)),
        segments: [
          for (final MapEntry(:key, :value) in options.entries)
            ButtonSegment(value: key, label: Text(value)),
        ],
        selected: {value},
        onSelectionChanged: (selection) {
          ref.read(hapticsServiceProvider).selection();
          onChanged(selection.single);
        },
      ),
    );
  }
}

class _FontScaleCard extends ConsumerWidget {
  const _FontScaleCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = ref.watch(fontScaleControllerProvider);
    return CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'حجم خط التطبيق: ${(scale * 100).round()}٪'.toArabicDigits(),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Slider(
            value: scale,
            min: 0.8,
            max: 1.6,
            divisions: 8,
            onChanged: ref.read(fontScaleControllerProvider.notifier).select,
          ),
        ],
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard();

  @override
  Widget build(BuildContext context) {
    return GroupedCard(
      children: [
        GroupedLink(
          icon: Icons.nightlight_outlined,
          title: AppConstants.appName,
          subtitle: AppConstants.dedicationFullLine,
          onTap: () => context.go(AppRoutes.sadaqah),
        ),
        GroupedLink(
          icon: Icons.lock_outline,
          title: 'الخصوصية',
          subtitle: 'لا حسابات ولا إعلانات ولا تتبّع',
          onTap: () => context.go(AppRoutes.privacy),
        ),
        GroupedLink(
          icon: Icons.verified_outlined,
          title: 'المصادر والتراخيص',
          subtitle: 'من أين جاء نص المصحف والتفسير والخطوط',
          onTap: () => showSources(context),
        ),
        const _VersionRow(),
      ],
    );
  }
}

class _VersionRow extends StatelessWidget {
  const _VersionRow();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('الإصدار ${AppConstants.appVersion}', style: text.bodyMedium),
          Text('بناء ${AppConstants.appBuild}', style: text.bodySmall),
        ],
      ),
    );
  }
}
