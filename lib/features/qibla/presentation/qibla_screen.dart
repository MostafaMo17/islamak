import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/qibla/application/qibla_controller.dart';
import 'package:sakina/features/qibla/presentation/widgets/qibla_dial.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/lapis_card.dart';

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

  final QiblaState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reading = state.hasCompass
        ? ref.watch(compassReadingProvider).value
        : null;
    final isFacing = state.hasCompass && ref.watch(isFacingQiblaProvider);
    if (state.hasCompass) {
      ref.listen(isFacingQiblaProvider, (wasFacing, isFacing) {
        if (isFacing) ref.read(hapticsServiceProvider).success();
      });
    }
    final degrees = '${state.bearing.round()}°'.toArabicDigits();
    final placeName = state.placeName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        LapisCard(
          // Its own theme applies below it.
          child: Builder(
            builder: (context) {
              final lapis = Theme.of(context);
              return Column(
                spacing: AppSpacing.md,
                children: [
                  if (placeName != null)
                    Text(
                      'القبلة من $placeName',
                      style: lapis.textTheme.titleMedium,
                    ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 300),
                    child: Semantics(
                      image: true,
                      label: 'سهم القبلة عند $degrees من الشمال',
                      child: QiblaDial(
                        bearing: state.bearing,
                        heading: reading?.heading,
                        isFacing: isFacing,
                      ),
                    ),
                  ),
                  Text(
                    degrees,
                    style: AppTypography.countdown(context)
                        .copyWith(color: lapis.colorScheme.secondary),
                  ),
                  Text(
                    isFacing
                        ? 'أنت الآن باتجاه القبلة'
                        : 'من الشمال باتجاه عقارب الساعة',
                    style: isFacing
                        ? lapis.textTheme.titleSmall!.copyWith(
                            color: lapis.colorScheme.secondary,
                          )
                        : lapis.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              );
            },
          ),
        ),
        if (!state.hasCompass)
          const _Tip(
            icon: Icons.explore_off_outlined,
            text:
                'هاتفك بلا بوصلة. اجعل أعلى الهاتف نحو الشمال، ثم '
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
