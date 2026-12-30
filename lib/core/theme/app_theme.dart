import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_colors.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';

/// How the palette maps to [ColorScheme]:
/// - `secondary`: decorative gold, for rings, hairlines and ornaments.
/// - `tertiary`: gold for icons and large bold text.
/// - `outlineVariant`: the 1px border around every surface.
abstract final class AppTheme {
  static final ThemeData light = _build(
    const ColorScheme.light(
      primary: AppColors.lightPrimary,
      onPrimary: AppColors.lightOnPrimary,
      primaryContainer: AppColors.lightPrimaryContainer,
      onPrimaryContainer: AppColors.lightPrimary,
      secondary: AppColors.lightAccent,
      onSecondary: AppColors.lightText,
      // Selected segments and chips: a soft lapis tint, not a block of gold.
      secondaryContainer: AppColors.lightPrimaryContainer,
      onSecondaryContainer: AppColors.lightPrimary,
      tertiary: AppColors.lightAccentStrong,
      onTertiary: AppColors.lightSurface,
      error: AppColors.lightError,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightText,
      onSurfaceVariant: AppColors.lightTextMuted,
      outline: AppColors.lightTextMuted,
      outlineVariant: AppColors.lightBorder,
      surfaceTint: Colors.transparent,
    ),
    background: AppColors.lightBackground,
  );

  static final ThemeData dark = _build(
    const ColorScheme.dark(
      primary: AppColors.darkPrimary,
      onPrimary: AppColors.darkOnPrimary,
      primaryContainer: AppColors.darkPrimaryContainer,
      onPrimaryContainer: AppColors.darkPrimary,
      secondary: AppColors.darkAccent,
      onSecondary: AppColors.darkBackground,
      // Selected segments and chips: a soft lapis tint, not a block of gold.
      secondaryContainer: AppColors.darkPrimaryContainer,
      onSecondaryContainer: AppColors.darkPrimary,
      tertiary: AppColors.darkAccent,
      onTertiary: AppColors.darkBackground,
      error: AppColors.darkError,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkText,
      onSurfaceVariant: AppColors.darkTextMuted,
      outline: AppColors.darkTextMuted,
      outlineVariant: AppColors.darkBorder,
      surfaceTint: Colors.transparent,
    ),
    background: AppColors.darkBackground,
  );

  static ThemeData _build(ColorScheme scheme, {required Color background}) {
    final isDark = scheme.brightness == Brightness.dark;
    final text = AppTypography.textTheme(
      scheme.onSurface,
      scheme.onSurfaceVariant,
    );
    final overlay = isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    final hairline = BorderSide(color: scheme.outlineVariant);

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      fontFamily: AppTypography.uiFamily,
      fontFamilyFallback: AppTypography.uiFallback,
      textTheme: text,
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: const _CalmPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        shape: Border(bottom: hairline),
        titleTextStyle: text.titleLarge,
        systemOverlayStyle: overlay.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        height: 72,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(color: _navColor(states, scheme)),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) =>
              text.labelSmall!.copyWith(color: _navColor(states, scheme)),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        elevation: 0,
        showDragHandle: true,
        dragHandleColor: scheme.outlineVariant,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
          side: hairline,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        // Tinted, or it would vanish over cards of the same colour.
        backgroundColor: scheme.primaryContainer,
        contentTextStyle: text.bodyMedium!.copyWith(
          color: scheme.onPrimaryContainer,
        ),
        actionTextColor: scheme.primary,
        elevation: 0,
        insetPadding: const EdgeInsets.all(AppSpacing.md),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: hairline,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        elevation: 0,
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: hairline,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surface,
        side: hairline,
        shape: const StadiumBorder(),
        labelStyle: text.labelLarge,
        iconTheme: IconThemeData(color: scheme.primary, size: 18),
        padding: const EdgeInsets.all(AppSpacing.sm),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.primary,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: CircleBorder(side: hairline),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(side: WidgetStatePropertyAll(hairline)),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: background,
        hintStyle: text.bodyMedium!.copyWith(color: scheme.onSurfaceVariant),
        prefixIconColor: scheme.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md - AppSpacing.xs,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
          borderSide: hairline,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
          borderSide: BorderSide(color: scheme.primary),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
    );
  }

  static Color _navColor(Set<WidgetState> states, ColorScheme scheme) =>
      states.contains(WidgetState.selected)
      ? scheme.primary
      : scheme.onSurfaceVariant;
}

class _CalmPageTransitionsBuilder extends PageTransitionsBuilder {
  const _CalmPageTransitionsBuilder();

  static final Animatable<Offset> _rise = Tween<Offset>(
    begin: const Offset(0, 0.02),
    end: Offset.zero,
  ).chain(CurveTween(curve: AppMotion.curve));

  static final Animatable<double> _fade = CurveTween(curve: AppMotion.curve);

  @override
  Duration get transitionDuration => AppMotion.standard;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: animation.drive(_fade),
      child: SlideTransition(position: animation.drive(_rise), child: child),
    );
  }
}
