import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/qibla/application/qibla_controller.dart';
import 'package:sakina/features/qibla/presentation/widgets/qibla_dial.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/calm_card.dart';

class QiblaScreen extends ConsumerWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final qibla = ref.watch(qiblaProvider);
    final state = qibla.value;
    return AppPage(
      title: 'القبلة',
      children: [
        if (state != null)
          _QiblaCompass(state)
        else if (qibla.hasValue)
          CalmCard(
            child: Center(
              child: AppStateView(
                icon: Icons.explore_outlined,
                title: 'اختر مدينتك أولًا',
                message: 'يُحسب اتجاه القبلة من موقعها.',
                actionLabel: 'المواقيت',
                onAction: () => context.go(AppRoutes.prayerTimes),
              ),
            ),
          ),
      ],
    );
  }
}

class _QiblaCompass extends ConsumerWidget {
  const _QiblaCompass(this.state);

  /// How close counts as facing the qibla, in degrees.
  static const double _tolerance = 4;

  final QiblaState state;

  /// Difference between two directions, from 0 to 180.
  static double _angleBetween(double a, double b) {
    final difference = (a - b).abs() % 360;
    return difference > 180 ? 360 - difference : difference;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final reading = state.hasCompass
        ? ref.watch(compassReadingProvider).value
        : null;
    final isFacing =
        reading != null &&
        _angleBetween(reading.heading, state.bearing) <= _tolerance;
    final degrees = '${state.bearing.round()}°'.toArabicDigits();
    final placeName = state.placeName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        CalmCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            spacing: AppSpacing.md,
            children: [
              if (placeName != null)
                Text('القبلة من $placeName', style: text.titleMedium),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 300),
                child: Semantics(
                  image: true,
                  label: 'سهم القبلة عند $degrees من الشمال',
                  child: QiblaDial(
                    bearing: state.bearing,
                    heading: reading?.heading,
                  ),
                ),
              ),
              Text(degrees, style: AppTypography.countdown(context)),
              Text(
                isFacing
                    ? 'أنت الآن باتجاه القبلة'
                    : 'من الشمال باتجاه عقارب الساعة',
                style: text.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        if (!state.hasCompass)
          const _Tip(
            icon: Icons.explore_off_outlined,
            text:
                'البوصلة الحية غير متاحة الآن. اجعل أعلى الهاتف نحو الشمال، ثم '
                'اتبع السهم الذهبي.',
          )
        else
          _Tip(
            icon: Icons.all_inclusive,
            text: reading?.needsCalibration ?? false
                ? 'البوصلة تحتاج إلى معايرة: حرّك الهاتف في الهواء على شكل '
                      'الرقم 8 عدة مرات.'
                : 'إن بدا الاتجاه غير دقيق، فابتعد عن المعادن وحرّك الهاتف على '
                      'شكل الرقم 8.',
          ),
      ],
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CalmCard(
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.tertiary),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(text, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}
