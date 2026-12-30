import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/theme/app_theme.dart';
import 'package:sakina/core/theme/mushaf_theme.dart';

/// WCAG 2 contrast ratio.
double _contrast(Color a, Color b) {
  final (la, lb) = (a.computeLuminance(), b.computeLuminance());
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  final light = AppTheme.light;
  final dark = AppTheme.dark;

  test('light mode is Lapis and Antique Gold on Warm Ivory', () {
    final scheme = light.colorScheme;
    expect(light.scaffoldBackgroundColor, const Color(0xFFF8F5EE));
    expect(scheme.surface, const Color(0xFFFFFFFF));
    expect(scheme.outlineVariant, const Color(0xFFE7E1D4));
    expect(scheme.primary, const Color(0xFF163244));
    expect(scheme.onPrimary, const Color(0xFFFFFFFF));
    expect(scheme.secondary, const Color(0xFFC4A05A));
    expect(scheme.tertiary, const Color(0xFF9A7432));
    expect(scheme.onSurface, const Color(0xFF1D2328));
    expect(scheme.onSurfaceVariant, const Color(0xFF5A646B));
  });

  test('dark mode is Midnight Sanctuary', () {
    final scheme = dark.colorScheme;
    expect(dark.scaffoldBackgroundColor, const Color(0xFF0D1318));
    expect(scheme.surface, const Color(0xFF151E26));
    expect(scheme.outlineVariant, const Color(0xFF24313C));
    expect(scheme.primary, const Color(0xFF7FAEC4));
    expect(scheme.onPrimary, const Color(0xFF0D1318));
    expect(scheme.secondary, const Color(0xFFD8B779));
    expect(scheme.tertiary, const Color(0xFFD8B779));
    expect(scheme.onSurface, const Color(0xFFEFECE4));
    expect(scheme.onSurfaceVariant, const Color(0xFF9AA6B0));
  });

  test('Mushaf themes use their own page and ink', () {
    void expectPage(MushafReadingTheme theme, int background, int ink) {
      final colors = MushafThemeColors.of(theme);
      expect(colors.background, Color(background), reason: theme.key);
      expect(colors.ink, Color(ink), reason: theme.key);
    }

    expectPage(MushafReadingTheme.paper, 0xFFFBF8F1, 0xFF1D2328);
    expectPage(MushafReadingTheme.sepia, 0xFFF3E9D2, 0xFF2B241A);
    expectPage(MushafReadingTheme.night, 0xFF111518, 0xFFE6E2D8);
  });

  for (final (name, theme) in [('light', light), ('dark', dark)]) {
    test('$name text meets WCAG AA', () {
      final scheme = theme.colorScheme;
      for (final surface in [theme.scaffoldBackgroundColor, scheme.surface]) {
        expect(_contrast(scheme.onSurface, surface), greaterThan(4.5));
        expect(_contrast(scheme.onSurfaceVariant, surface), greaterThan(4.5));
        expect(_contrast(scheme.primary, surface), greaterThan(4.5));
        // Gold is limited to icons and large bold text, where AA asks for 3.
        expect(_contrast(scheme.tertiary, surface), greaterThan(3));
      }
      expect(_contrast(scheme.onPrimary, scheme.primary), greaterThan(4.5));
      expect(
        _contrast(scheme.onPrimaryContainer, scheme.primaryContainer),
        greaterThan(4.5),
      );
    });

    test('$name surfaces are flat with a 1px border', () {
      final border = theme.colorScheme.outlineVariant;
      final sides = [
        (theme.appBarTheme.shape! as Border).bottom,
        (theme.snackBarTheme.shape! as OutlinedBorder).side,
        (theme.bottomSheetTheme.shape! as OutlinedBorder).side,
      ];
      for (final side in sides) {
        expect(side.width, 1);
        expect(side.color, border);
      }
      expect(theme.appBarTheme.elevation, 0);
      expect(theme.snackBarTheme.elevation, 0);
      expect(theme.bottomSheetTheme.elevation, 0);
      expect(theme.navigationBarTheme.elevation, 0);
    });
  }
}
