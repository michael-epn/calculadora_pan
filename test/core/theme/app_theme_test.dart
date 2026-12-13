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
      _expectContrast(colors.error, colors.surface);
      _expectContrast(colors.onError, colors.error);
    }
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
