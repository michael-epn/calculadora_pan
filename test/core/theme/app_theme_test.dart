import 'package:calculadora_pan/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('light and dark text colors meet WCAG AA contrast', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      final colors = theme.colorScheme;
      _expectContrast(colors.onSurface, colors.surface);
      _expectContrast(colors.primary, colors.surface);
      _expectContrast(colors.onPrimary, colors.primary);
      _expectContrast(colors.secondary, colors.surface);
      _expectContrast(colors.onSecondary, colors.secondary);
      _expectContrast(colors.onSurfaceVariant, colors.surface);
      _expectContrast(colors.error, colors.surface);
      _expectContrast(colors.onError, colors.error);
    }
  });

  test('light theme applies the Bakery Minimalist palette and geometry', () {
    final theme = AppTheme.light;
    final bakery = theme.extension<BakeryColors>()!;

    expect(theme.scaffoldBackgroundColor, const Color(0xFFFAF7F2));
    expect(bakery.cardSurface, const Color(0xFFFFFFFF));
    expect(theme.colorScheme.primary, const Color(0xFF8C583A));
    expect(bakery.wheatGold, const Color(0xFFD9A05B));
    expect(theme.colorScheme.onSurface, const Color(0xFF2C2623));
    expect(theme.colorScheme.onSurfaceVariant, const Color(0xFF7A7067));
    expect(bakery.border, const Color(0xFFEAE3D9));

    expect(theme.cardTheme.elevation, 0);
    expect(theme.cardTheme.color, const Color(0xFFFFFFFF));
    final cardShape = theme.cardTheme.shape! as RoundedRectangleBorder;
    expect(cardShape.borderRadius, BorderRadius.circular(16));
    expect(cardShape.side, const BorderSide(color: Color(0xFFEAE3D9), width: 1));
  });
}

void _expectContrast(Color foreground, Color background) {
  final foregroundLuminance = foreground.computeLuminance();
  final backgroundLuminance = background.computeLuminance();
  final lighter = foregroundLuminance > backgroundLuminance
      ? foregroundLuminance
      : backgroundLuminance;
  final darker = foregroundLuminance > backgroundLuminance
      ? backgroundLuminance
      : foregroundLuminance;
  expect((lighter + 0.05) / (darker + 0.05), greaterThanOrEqualTo(4.5));
}
