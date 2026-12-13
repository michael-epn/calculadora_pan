import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const _cream = Color(0xFFFFF8E1);
  static const _darkBrown = Color(0xFF4E342E);
  static const _lightText = Color(0xFFF7F4EF);
  static const _darkSurface = Color(0xFF171412);
  static const _warmAccent = Color(0xFFFFCC80);

  static ThemeData get light {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: _darkBrown,
      onPrimary: Colors.white,
      secondary: Color(0xFF33691E),
      onSecondary: Colors.white,
      error: Color(0xFFB3261E),
      onError: Colors.white,
      surface: _cream,
      onSurface: Color(0xFF211A16),
    );
    return _theme(scheme);
  }

  static ThemeData get dark {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: _warmAccent,
      onPrimary: Color(0xFF302010),
      secondary: Color(0xFFA5D6A7),
      onSecondary: Color(0xFF102010),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF410002),
      surface: _darkSurface,
      onSurface: _lightText,
    );
    return _theme(scheme);
  }

  static ThemeData _theme(ColorScheme scheme) => ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      titleTextStyle: TextStyle(
        color: scheme.onSurface,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: scheme.onPrimary,
        backgroundColor: scheme.primary,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600),
      ),
    ),
    sliderTheme: SliderThemeData(
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
      trackHeight: 6,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
    ),
    visualDensity: VisualDensity.standard,
  );
}
