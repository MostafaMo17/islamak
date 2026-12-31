import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/adhkar/adhkar.dart';
import 'package:sakina/features/khatmah/khatmah.dart';
import 'package:sakina/features/tracker/tracker.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/calm_link_card.dart';
import 'package:sakina/shared/widgets/lapis_card.dart';
import 'package:sakina/shared/widgets/tile_grid.dart';

/// The dedication, then every other destination with how far along it is. Each
/// one belongs to its own feature.
class ZadScreen extends ConsumerWidget {
  const ZadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adhkar = ref.watch(adhkarProgressProvider);
    final tasbihTotal = ref.watch(tasbihTotalProvider);
    final khatmah = ref.watch(khatmahSummaryProvider);
    final prayers = ref.watch(trackedPrayersTodayProvider);
    return AppPage(
      title: 'الزاد',
      children: [
        const _DedicationCard(),
        TileGrid(
          children: [
            FeatureTile(
              icon: Icons.wb_twilight_outlined,
              title: 'الأذكار',
              subtitle: adhkar == null || adhkar.done == 0
                  ? 'الصباح والمساء وسائر اليوم'
                  : 'اليوم ${adhkar.done} / ${adhkar.total}'.toArabicDigits(),
              progress: adhkar == null || adhkar.done == 0
                  ? null
                  : adhkar.done / adhkar.total,
              onTap: () => context.go(AppRoutes.adhkar),
            ),
            FeatureTile(
              icon: Icons.event_note_outlined,
              title: 'خطة الختمة',
              subtitle: khatmahLabel(khatmah),
              progress: khatmah?.fraction,
              onTap: () => context.go(AppRoutes.khatmah),
            ),
            FeatureTile(
              icon: Icons.headphones_outlined,
              title: 'التلاوة',
              subtitle: 'استمع وكرّر للحفظ',
              onTap: () => context.go(AppRoutes.recitation),
            ),
            FeatureTile(
              icon: Icons.touch_app_outlined,
              title: 'المسبحة',
              subtitle: tasbihTotal == 0
                  ? 'تحفظ عدد كل ذكر'
                  : 'سبّحت $tasbihTotal مرة'.toArabicDigits(),
              onTap: () => context.go(AppRoutes.tasbih),
            ),
            FeatureTile(
              icon: Icons.checklist_outlined,
              title: 'متابعة العبادة',
              subtitle: prayers == null || prayers == 0
                  ? 'صلواتك وأذكارك ووردك'
                  : 'صلوات اليوم: $prayers / 5'.toArabicDigits(),
              progress: prayers == null || prayers == 0 ? null : prayers / 5,
              onTap: () => context.go(AppRoutes.tracker),
            ),
            FeatureTile(
              icon: Icons.volunteer_activism_outlined,
              title: 'الأدعية',
              subtitle: 'من القرآن والسنة',
              onTap: () => context.go(AppRoutes.duas),
            ),
            FeatureTile(
              icon: Icons.school_outlined,
              title: 'الفقه المبسط',
              subtitle: 'أحكام العبادات بعبارة سهلة',
              onTap: () => context.go(AppRoutes.fiqh),
            ),
            FeatureTile(
              icon: Icons.explore_outlined,
              title: 'القبلة',
              subtitle: 'اتجاهها من موقعك',
              onTap: () => context.go(AppRoutes.qibla),
            ),
          ],
        ),
        CalmLinkCard(
          icon: Icons.settings_outlined,
          title: 'الإعدادات',
          subtitle: 'المظهر والأذان والنسخ الاحتياطي',
          onTap: () => context.go(AppRoutes.settings),
        ),
      ],
    );
  }
}

class _DedicationCard extends StatelessWidget {
  const _DedicationCard();

  @override
  Widget build(BuildContext context) {
    return LapisCard(
      onTap: () => context.go(AppRoutes.sadaqah),
      padding: const EdgeInsets.all(AppSpacing.md + AppSpacing.xs),
      // The card brings its own theme, so the text has to ask below it.
      child: Builder(
        builder: (context) {
          final lapis = Theme.of(context);
          return Row(
            children: [
              Icon(
                Icons.nightlight_outlined,
                size: 32,
                color: lapis.colorScheme.secondary,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConstants.dedicationLabel,
                      style: lapis.textTheme.titleMedium!.copyWith(
                        color: lapis.colorScheme.secondary,
                      ),
                    ),
                    Text(
                      AppConstants.dedicationPersonLine,
                      style: lapis.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: lapis.colorScheme.onSurfaceVariant,
              ),
            ],
          );
        },
      ),
    );
  }
}
