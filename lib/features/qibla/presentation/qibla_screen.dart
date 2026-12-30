import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/qibla/application/qibla_controller.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/calm_card.dart';

/// The bearing as text. Phase 2A adds the compass.
class QiblaScreen extends ConsumerWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bearing = ref.watch(qiblaControllerProvider).value?.bearing;
    return AppPage(
      title: 'القبلة',
      children: [
        CalmCard(
          child: AppStateView(
            icon: Icons.explore_outlined,
            title: 'اتجاه القبلة',
            message: bearing == null
                ? 'اختر مدينتك من شاشة المواقيت لعرض الاتجاه.'
                : '${bearing.round()}° من الشمال باتجاه عقارب الساعة'
                      .toArabicDigits(),
          ),
        ),
      ],
    );
  }
}
