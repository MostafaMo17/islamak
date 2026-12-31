import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/router/app_router.dart';
import 'package:sakina/core/router/opened_route.dart';
import 'package:sakina/core/theme/app_theme.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/appearance_controllers.dart';
import 'package:sakina/features/prayer_times/prayer_times.dart';
import 'package:sakina/features/quran/quran.dart';
import 'package:sakina/shared/widgets/launch_curtain.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fontScale = ref.watch(fontScaleControllerProvider);
    // Keeps the Android alarms up to date for as long as the app runs.
    ref
      ..listen(adhanScheduleSyncProvider, (_, _) {})
      ..listen(reminderSyncProvider, (_, _) {})
      // A tapped reminder goes straight to its screen, past the dedication.
      ..listen(openedRouteProvider, (_, opened) {
        if (opened.value case final route?) {
          ref.read(appRouterProvider).go(route.location);
        }
      });
    // Prepares the Mushaf during the dedication screen of the first launch.
    ref.listen(quranLibraryProvider, (_, _) {});
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      // Right-to-left layout follows from the Arabic locale.
      locale: AppConstants.defaultLocale,
      supportedLocales: AppConstants.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeControllerProvider),
      themeAnimationDuration: AppMotion.standard,
      themeAnimationCurve: AppMotion.curve,
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) => LaunchCurtain(
        child: _FontScale(scale: fontScale, child: child!),
      ),
    );
  }
}

class _FontScale extends StatelessWidget {
  const _FontScale({required this.scale, required this.child});

  final double scale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Leave Android's own (non-linear) scaling alone unless the user asked.
    if (scale == 1) return child;
    final system = MediaQuery.textScalerOf(context).scale(1);
    return MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(system * scale)),
      child: child,
    );
  }
}
