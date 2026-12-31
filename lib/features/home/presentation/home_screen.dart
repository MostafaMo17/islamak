import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/adhkar/adhkar.dart';
import 'package:sakina/features/home/domain/home_shortcut.dart';
import 'package:sakina/features/khatmah/khatmah.dart';
import 'package:sakina/features/prayer_times/prayer_times.dart';
import 'package:sakina/features/quran/quran.dart';
import 'package:sakina/features/tracker/tracker.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/calm_link_card.dart';
import 'package:sakina/shared/widgets/ticking_builder.dart';
import 'package:sakina/shared/widgets/tile_grid.dart';

/// The "اليوم" tab: what matters right now.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppPage(
      title: 'اليوم',
      children: [
        NextPrayerHero(onTap: () => context.go(AppRoutes.prayerTimes)),
        if (AdhanPermissionNotice.isNeeded(ref))
          const AdhanPermissionNotice.compact(),
        if (ref.watch(trackedPrayersTodayProvider) case final prayers?)
          Center(
            child: ActionChip(
              avatar: const Icon(Icons.checklist_outlined),
              label: Text('صلوات اليوم: $prayers / 5'.toArabicDigits()),
              onPressed: () => context.go(AppRoutes.tracker),
            ),
          ),
        const _ContinueReading(),
        TickingBuilder(
          every: const Duration(minutes: 1),
          builder: (context, now) => Column(
            spacing: AppSpacing.md,
            children: [
              if (now.weekday == DateTime.friday)
                CalmLinkCard(
                  icon: Icons.auto_stories_outlined,
                  title: 'سورة الكهف',
                  subtitle: 'اقرأها اليوم، يوم الجمعة',
                  onTap: () => context.go(AppRoutes.quranAyah(ayahIdOf(18, 1))),
                ),
              TileGrid(
                children: [
                  for (final shortcut in homeShortcutsAt(now))
                    _ShortcutTile(shortcut),
                ],
              ),
            ],
          ),
        ),
        if (NextOccasionCard.isNeeded(ref)) const NextOccasionCard(),
        const DailyDua(),
        const _DedicationFooter(),
      ],
    );
  }
}

class _ContinueReading extends ConsumerWidget {
  const _ContinueReading();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(
      mushafSettingsControllerProvider.select((s) => s.lastPage),
    );
    final surahName = ref.watch(lastReadProvider).value?.surahName;
    return CalmLinkCard(
      icon: Icons.menu_book_outlined,
      title: 'أكمل وردك',
      subtitle:
          '${surahName == null ? '' : 'سورة $surahName، '}'
                  'صفحة $page'
              .toArabicDigits(),
      progress: page / AppConstants.totalMushafPages,
      onTap: () => context.go(AppRoutes.quranPage(page)),
    );
  }
}

class _ShortcutTile extends ConsumerWidget {
  const _ShortcutTile(this.shortcut);

  final HomeShortcut shortcut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (title, subtitle, icon, route) = switch (shortcut) {
      HomeShortcut.morningAdhkar => (
        'أذكار الصباح',
        'حصّن يومك',
        Icons.wb_sunny_outlined,
        AppRoutes.adhkarCategory('morning'),
      ),
      HomeShortcut.eveningAdhkar => (
        'أذكار المساء',
        'اختم يومك بالذكر',
        Icons.nights_stay_outlined,
        AppRoutes.adhkarCategory('evening'),
      ),
      HomeShortcut.adhkar => (
        'الأذكار',
        'الصباح والمساء والنوم',
        Icons.wb_twilight_outlined,
        AppRoutes.adhkar,
      ),
      HomeShortcut.tasbih => (
        'المسبحة',
        'سبّح في أي وقت',
        Icons.touch_app_outlined,
        AppRoutes.tasbih,
      ),
      HomeShortcut.qibla => (
        'القبلة',
        'اتجاهها من موقعك',
        Icons.explore_outlined,
        AppRoutes.qibla,
      ),
      HomeShortcut.khatmah => (
        'خطة الختمة',
        khatmahLabel(ref.watch(khatmahSummaryProvider)),
        Icons.event_note_outlined,
        AppRoutes.khatmah,
      ),
    };
    return FeatureTile(
      icon: icon,
      title: title,
      subtitle: subtitle,
      onTap: () => context.go(route),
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
