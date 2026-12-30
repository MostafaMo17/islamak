import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/storage/preferences_service.dart';

/// Whether onboarding is completed. The router redirects on every change.
final onboardingControllerProvider =
    NotifierProvider<OnboardingController, bool>(OnboardingController.new);

class OnboardingController extends Notifier<bool> {
  @override
  bool build() => ref.watch(preferencesServiceProvider).onboardingCompleted;

  Future<void> complete() => _set(true);

  /// Shows onboarding again.
  Future<void> restart() => _set(false);

  Future<void> _set(bool completed) async {
    await ref
        .read(preferencesServiceProvider)
        .setOnboardingCompleted(completed);
    if (ref.mounted) state = completed;
  }
}
