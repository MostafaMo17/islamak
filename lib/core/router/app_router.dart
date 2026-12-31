import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/core/router/main_shell_scaffold.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/features/adhkar/adhkar.dart';
import 'package:sakina/features/audio/audio.dart';
import 'package:sakina/features/fiqh/fiqh.dart';
import 'package:sakina/features/home/home.dart';
import 'package:sakina/features/khatmah/khatmah.dart';
import 'package:sakina/features/onboarding/onboarding.dart';
import 'package:sakina/features/prayer_times/prayer_times.dart';
import 'package:sakina/features/qibla/qibla.dart';
import 'package:sakina/features/quran/quran.dart';
import 'package:sakina/features/sadaqah/sadaqah.dart';
import 'package:sakina/features/settings/settings.dart';
import 'package:sakina/features/tracker/tracker.dart';
import 'package:sakina/features/zad/zad.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();

  final onboarded = ValueNotifier(ref.read(onboardingControllerProvider));
  ref.listen(onboardingControllerProvider, (_, next) => onboarded.value = next);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: ref.read(preferencesServiceProvider).showDedication
        ? AppRoutes.dedication
        : AppRoutes.home,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: onboarded,
    redirect: (context, state) {
      // Shown to everyone; it moves on to home, which may redirect below.
      if (state.matchedLocation == AppRoutes.dedication) return null;
      final isOnboarding = state.matchedLocation == AppRoutes.onboarding;
      if (!onboarded.value) return isOnboarding ? null : AppRoutes.onboarding;
      return isOnboarding ? AppRoutes.home : null;
    },
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: AppStateView(
          icon: Icons.explore_off_outlined,
          title: 'هذه الصفحة غير موجودة',
          actionLabel: 'العودة إلى اليوم',
          onAction: () => context.go(AppRoutes.home),
        ),
      ),
    ),
    routes: [
      GoRoute(
        path: AppRoutes.dedication,
        builder: (_, _) => const DedicationSplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainShellScaffold(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, _) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.quran,
                builder: (_, state) => QuranScreen(
                  target: QuranTarget.fromQuery(state.uri.queryParameters),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.prayerTimes,
                builder: (_, _) => const PrayerTimesScreen(),
                routes: [
                  _child(AppRoutes.qibla, const QiblaScreen()),
                  _child(AppRoutes.adhan, const AdhanScreen()),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.zad,
                builder: (_, _) => const ZadScreen(),
                routes: [
                  GoRoute(
                    path: 'adhkar',
                    builder: (_, _) => const AdhkarScreen(),
                    routes: [
                      GoRoute(
                        path: ':slug',
                        builder: (_, state) => AdhkarCategoryScreen(
                          slug: state.pathParameters['slug']!,
                        ),
                      ),
                    ],
                  ),
                  // Full screen: covers the bottom navigation bar.
                  _child(
                    AppRoutes.tasbih,
                    const TasbihScreen(),
                    navigatorKey: rootNavigatorKey,
                  ),
                  _child(AppRoutes.recitation, const RecitationScreen()),
                  _child(AppRoutes.tracker, const TrackerScreen()),
                  _child(AppRoutes.duas, const DuasScreen()),
                  _child(AppRoutes.khatmah, const KhatmahScreen()),
                  _child(AppRoutes.fiqh, const FiqhScreen()),
                  _child(AppRoutes.sadaqah, const SadaqahScreen()),
                  _child(
                    AppRoutes.settings,
                    const SettingsScreen(),
                    routes: [
                      _child(
                        AppRoutes.batteryGuide,
                        const BatteryGuideScreen(),
                      ),
                      _child(AppRoutes.backup, const BackupScreen()),
                      _child(AppRoutes.privacy, const PrivacyScreen()),
                      _child(AppRoutes.reminders, const RemindersScreen()),
                      _child(AppRoutes.tafsirPacks, const TafsirPacksScreen()),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    onboarded.dispose();
  });
  return router;
});

/// A route one level below its parent. go_router wants only the last segment.
GoRoute _child(
  String location,
  Widget screen, {
  GlobalKey<NavigatorState>? navigatorKey,
  List<RouteBase> routes = const [],
}) => GoRoute(
  path: location.split('/').last,
  parentNavigatorKey: navigatorKey,
  builder: (_, _) => screen,
  routes: routes,
);
