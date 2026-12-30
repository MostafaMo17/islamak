import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/features/onboarding/application/onboarding_controller.dart';
import 'package:sakina/features/prayer_times/prayer_times.dart';
import 'package:sakina/shared/widgets/calm_card.dart';

/// Two optional steps: city, then muadhin. The only permission offered here is
/// notifications, with its reason first, and it can be skipped.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  bool _isLastStep = false;

  void _finish() => ref.read(onboardingControllerProvider.notifier).complete();

  @override
  Widget build(BuildContext context) {
    final hasCity = ref.watch(prayerLocationProvider).value != null;
    return PopScope(
      canPop: !_isLastStep,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _isLastStep = false);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppConstants.appName),
          actions: [TextButton(onPressed: _finish, child: const Text('تخطي'))],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: AnimatedSwitcher(
                    duration: AppMotion.standard,
                    switchInCurve: AppMotion.curve,
                    child: _isLastStep
                        ? const _MuadhinStep()
                        : const _CityStep(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: _isLastStep
                      ? _finish
                      : hasCity
                      ? () => setState(() => _isLastStep = true)
                      : null,
                  child: Text(_isLastStep ? 'ابدأ' : 'التالي'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepTitle extends StatelessWidget {
  const _StepTitle(this.title, this.message);

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        children: [
          Text(title, style: text.headlineSmall, textAlign: TextAlign.center),
          Text(message, style: text.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _CityStep extends StatelessWidget {
  const _CityStep();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _StepTitle('أين تصلّي؟', 'تُحسب المواقيت على جهازك فقط.'),
        Expanded(child: CityPicker()),
      ],
    );
  }
}

class _MuadhinStep extends ConsumerWidget {
  const _MuadhinStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permissions = ref.watch(adhanPermissionsProvider).value;
    return SingleChildScrollView(
      child: Column(
        children: [
          const _StepTitle(
            'اختر صوت المؤذن',
            'يمكنك تغييره في أي وقت من شاشة الأذان.',
          ),
          if (permissions != null && !permissions.notifications)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.md),
              child: _NotificationRequest(),
            ),
          const CalmCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [MuadhinPicker(), Divider(), AdhanReminderForm()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Explains before Android asks. Can be ignored.
class _NotificationRequest extends ConsumerWidget {
  const _NotificationRequest();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(
            'نحتاج إذن الإشعارات عشان الأذان يرن في وقته، بدون إعلانات أو '
            'إزعاج.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          FilledButton.tonal(
            onPressed: () async {
              await ref
                  .read(adhanSchedulerServiceProvider)
                  .askNotificationPermission();
              ref.invalidate(adhanPermissionsProvider);
            },
            child: const Text('السماح بالإشعارات'),
          ),
        ],
      ),
    );
  }
}
