import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/core/utils/hijri_formatter.dart';
import 'package:sakina/features/prayer_times/prayer_times.dart';
import 'package:sakina/features/quran/quran.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/calm_link_card.dart';
import 'package:sakina/shared/widgets/section_header.dart';

/// Skeleton of the "اليوم" tab.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final hijriOffset = ref.watch(
      prayerSettingsControllerProvider.select((s) => s.hijriOffsetDays),
    );
    final lastPage = ref.watch(
      mushafSettingsControllerProvider.select((s) => s.lastPage),
    );
    return AppPage(
      title: 'اليوم',
      children: [
        Text(
          HijriFormatter.format(now, offsetDays: hijriOffset),
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
        const _NextPrayerCard(),
        CalmLinkCard(
          icon: Icons.menu_book_outlined,
          title: 'متابعة القراءة',
          subtitle: 'صفحة $lastPage'.toArabicDigits(),
          onTap: () => context.go(AppRoutes.quran),
        ),
        const SectionHeader('وصول سريع'),
        CalmLinkCard(
          icon: Icons.wb_twilight_outlined,
          title: 'الأذكار',
          onTap: () => context.go(AppRoutes.adhkar),
        ),
        CalmLinkCard(
          icon: Icons.touch_app_outlined,
          title: 'التسبيح',
          onTap: () => context.go(AppRoutes.tasbih),
        ),
        const _DedicationFooter(),
      ],
    );
  }
}

class _DedicationFooter extends StatelessWidget {
  const _DedicationFooter();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextButton(
      onPressed: () => context.go(AppRoutes.sadaqah),
      style: TextButton.styleFrom(
        foregroundColor: theme.colorScheme.onSurfaceVariant,
      ),
      // Shrinks on narrow phones: the name must never be cut off.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          AppConstants.dedicationFullLine,
          maxLines: 1,
          style: theme.textTheme.bodySmall,
        ),
      ),
    );
  }
}

/// Placeholder hero. Phase 2A shows the next prayer and a live countdown.
class _NextPrayerCard extends StatelessWidget {
  const _NextPrayerCard();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return CalmCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      onTap: () => context.go(AppRoutes.prayerTimes),
      child: Column(
        children: [
          Text('الصلاة القادمة', style: text.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          ExcludeSemantics(
            child: Text('--:--:--', style: AppTypography.countdown(context)),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('حدِّد موقعك لعرض المواقيت', style: text.bodySmall),
        ],
      ),
    );
  }
}
