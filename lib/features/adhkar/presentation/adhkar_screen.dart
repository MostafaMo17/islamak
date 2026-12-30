import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/adhkar/application/adhkar_providers.dart';
import 'package:sakina/features/adhkar/domain/adhkar_models.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/calm_link_card.dart';

/// The categories, each with how much of it is done today.
class AdhkarScreen extends ConsumerWidget {
  const AdhkarScreen({super.key});

  static const Map<String, IconData> _icons = {
    'morning': Icons.wb_sunny_outlined,
    'evening': Icons.nights_stay_outlined,
    'sleep': Icons.bedtime_outlined,
    'after_prayer': Icons.mosque_outlined,
    'waking': Icons.alarm_outlined,
  };

  /// Without the zero, which looks like a dot in Arabic digits.
  static String _status(int done, int total) =>
      (done == 0
              ? total > 10
                    ? '$total ذكرًا'
                    : '$total أذكار'
              : done == total
              ? 'اكتملت اليوم'
              : 'أتممت $done من $total')
          .toArabicDigits();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(adhkarLibraryProvider);
    final counts = ref.watch(adhkarCountsProvider).value ?? const {};
    return AppPage(
      title: 'الأذكار',
      children: [
        if (library.hasError)
          AppStateView(
            icon: Icons.error_outline,
            title: 'تعذّر تحميل الأذكار',
            actionLabel: 'إعادة المحاولة',
            onAction: () => ref.invalidate(adhkarLibraryProvider),
          ),
        for (final category in library.value ?? const <AdhkarCategory>[])
          CalmLinkCard(
            icon: _icons[category.slug] ?? Icons.auto_awesome_outlined,
            title: category.titleAr,
            subtitle: _status(
              category.completedIn(counts),
              category.items.length,
            ),
            progress: category.completedIn(counts) == 0
                ? null
                : category.completedIn(counts) / category.items.length,
            onTap: () => context.go(AppRoutes.adhkarCategory(category.slug)),
          ),
      ],
    );
  }
}
