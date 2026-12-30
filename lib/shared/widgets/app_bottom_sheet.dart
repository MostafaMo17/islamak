import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';

/// Opens the app's standard sheet: drag handle, title, content.
///
/// The content scrolls as a whole. With [fullHeight] it gets a fixed, tall
/// space instead and scrolls by itself, for a list under a search field.
Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  bool fullHeight = false,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    // Always leaves a strip of the screen behind it to tap and close.
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.9,
    ),
    sheetAnimationStyle: const AnimationStyle(
      duration: AppMotion.standard,
      reverseDuration: AppMotion.standard,
      curve: AppMotion.curve,
    ),
    builder: (context) {
      final heading = Text(
        title,
        style: Theme.of(context).textTheme.titleLarge,
      );
      const gap = SizedBox(height: AppSpacing.md);
      const padding = EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      );
      return Padding(
        // Stay above the keyboard.
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(
          top: false,
          child: fullHeight
              ? Padding(
                  padding: padding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      heading,
                      gap,
                      Expanded(child: builder(context)),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: padding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [heading, gap, builder(context)],
                  ),
                ),
        ),
      );
    },
  );
}
