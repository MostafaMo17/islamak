import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/home/domain/home_shortcut.dart';
import 'package:sakina/features/prayer_times/prayer_times.dart';
import 'package:sakina/features/quran/quran.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/calm_link_card.dart';
import 'package:sakina/shared/widgets/section_header.dart';
import 'package:sakina/shared/widgets/ticking_builder.dart';

/// The "اليوم" tab: what matters right now.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lastPage = ref.watch(
      mushafSettingsControllerProvider.select((s) => s.lastPage),
    );
    return AppPage(
      title: 'اليوم',
      children: [
        NextPrayerHero(onTap: () => context.go(AppRoutes.prayerTimes)),
        if (AdhanPermissionNotice.isNeeded(ref))
          const AdhanPermissionNotice.compact(),
        CalmLinkCard(
          icon: Icons.menu_book_outlined,
          title: 'أكمل وردك',
          subtitle: 'صفحة $lastPage'.toArabicDigits(),
          onTap: () => context.go(AppRoutes.quran),
        ),
        const SectionHeader('وصول سريع'),
        TickingBuilder(
          every: const Duration(minutes: 1),
          builder: (context, now) => Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final shortcut in homeShortcutsAt(now))
                _ShortcutChip(shortcut),
            ],
          ),
        ),
        const _DedicationFooter(),
      ],
    );
  }
}

class _ShortcutChip extends StatelessWidget {
  const _ShortcutChip(this.shortcut);

  final HomeShortcut shortcut;

  @override
  Widget build(BuildContext context) {
    final (label, icon, route) = switch (shortcut) {
      HomeShortcut.morningAdhkar => (
        'أذكار الصباح',
        Icons.wb_sunny_outlined,
        AppRoutes.adhkarCategory('morning'),
      ),
      HomeShortcut.eveningAdhkar => (
        'أذكار المساء',
        Icons.nights_stay_outlined,
        AppRoutes.adhkarCategory('evening'),
      ),
      HomeShortcut.adhkar => (
        'الأذكار',
        Icons.wb_twilight_outlined,
        AppRoutes.adhkar,
      ),
      HomeShortcut.kahfReminder => (
        'تذكير سورة الكهف',
        Icons.auto_stories_outlined,
        AppRoutes.quranAyah(ayahIdOf(18, 1)),
      ),
      HomeShortcut.tasbih => (
        'المسبحة',
        Icons.touch_app_outlined,
        AppRoutes.tasbih,
      ),
    };
    return ActionChip(
      avatar: Icon(icon),
      label: Text(label),
      onPressed: () => context.go(route),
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
