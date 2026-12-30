import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';

/// Opens the app's standard sheet: drag handle, title, scrollable content.
Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    sheetAnimationStyle: const AnimationStyle(
      duration: AppMotion.standard,
      reverseDuration: AppMotion.standard,
      curve: AppMotion.curve,
    ),
    builder: (context) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            builder(context),
          ],
        ),
      ),
    ),
  );
}
