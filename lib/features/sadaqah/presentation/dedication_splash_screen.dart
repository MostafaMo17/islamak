import 'dart:math';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/features/sadaqah/presentation/widgets/dedication_content.dart';
import 'package:sakina/features/sadaqah/presentation/widgets/subtle_geometric_backdrop.dart';

/// First screen of every launch. Moves on by itself, or at once on a tap.
class DedicationSplashScreen extends StatefulWidget {
  const DedicationSplashScreen({super.key});

  @override
  State<DedicationSplashScreen> createState() => _DedicationSplashScreenState();
}

class _DedicationSplashScreenState extends State<DedicationSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  /// Both the progress line and the clock that ends the screen. `preserve`
  /// matters: with "remove animations" on, Flutter would otherwise run it at
  /// 20 times the speed and the dedication would flash past.
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: AppConstants.dedicationLaunchDuration,
    animationBehavior: AnimationBehavior.preserve,
  );

  late final CurvedAnimation _eased = CurvedAnimation(
    parent: _entrance,
    curve: AppMotion.curve,
  );

  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _progress
      ..addStatusListener((status) {
        if (status.isCompleted) _leave();
      })
      ..forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _entrance.value = 1;
    } else {
      _entrance.forward();
    }
  }

  @override
  void dispose() {
    _eased.dispose();
    _entrance.dispose();
    _progress.dispose();
    super.dispose();
  }

  void _leave() {
    if (_leaving) return;
    _leaving = true;
    _progress.stop();
    // The router sends first-time users on to onboarding.
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Theme.of(context).appBarTheme.systemOverlayStyle!,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _leave,
        child: Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              const SubtleGeometricBackdrop(),
              SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: FadeTransition(
                        opacity: _eased,
                        child: ScaleTransition(
                          scale: Tween<double>(
                            begin: 0.97,
                            end: 1,
                          ).animate(_eased),
                          child: const _CenteredContent(),
                        ),
                      ),
                    ),
                    _Footer(progress: _progress),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Centred when it fits, scrollable on small screens or with large text.
class _CenteredContent extends StatelessWidget {
  const _CenteredContent();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: DedicationContent(
                portraitWidth: min(
                  constraints.maxWidth * 0.5,
                  constraints.maxHeight * 0.28,
                ).clamp(110, 190),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.progress});

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        children: [
          SizedBox(
            width: 120,
            child: ExcludeSemantics(
              child: AnimatedBuilder(
                animation: progress,
                builder: (_, _) => LinearProgressIndicator(
                  value: progress.value,
                  minHeight: 2,
                  color: theme.colorScheme.secondary,
                  backgroundColor: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(1),
                  stopIndicatorRadius: 0,
                  trackGap: 0,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('اضغط للمتابعة', style: theme.textTheme.labelSmall),
        ],
      ),
    );
  }
}
