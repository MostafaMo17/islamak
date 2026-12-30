import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/features/onboarding/application/onboarding_controller.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/calm_card.dart';

/// Skeleton of the two-step first launch: location, then muadhin.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const List<Widget> _steps = [
    AppStateView(
      key: ValueKey('location'),
      icon: Icons.location_on_outlined,
      title: 'أين تصلّي؟',
      message: 'نستخدم موقعك لحساب المواقيت على جهازك فقط.',
    ),
    AppStateView(
      key: ValueKey('muadhin'),
      icon: Icons.volume_up_outlined,
      title: 'اختر صوت المؤذن',
      message: 'يمكنك تغييره في أي وقت من الإعدادات.',
    ),
  ];

  int _step = 0;

  void _next() {
    if (_step < _steps.length - 1) {
      setState(() => _step++);
    } else {
      _finish();
    }
  }

  void _finish() => ref.read(onboardingControllerProvider.notifier).complete();

  @override
  Widget build(BuildContext context) {
    final isLast = _step == _steps.length - 1;
    return Scaffold(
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
                child: Center(
                  child: SingleChildScrollView(
                    child: CalmCard(
                      child: AnimatedSwitcher(
                        duration: AppMotion.standard,
                        switchInCurve: AppMotion.curve,
                        child: _steps[_step],
                      ),
                    ),
                  ),
                ),
              ),
              FilledButton(
                onPressed: _next,
                child: Text(isLast ? 'ابدأ' : 'التالي'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
