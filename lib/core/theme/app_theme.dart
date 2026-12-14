import 'package:material_ui/material_ui.dart';

/// Semantic tokens for the Bakery Minimalist palette so custom surfaces and
/// accent highlights stay consistent across Light and Dark modes.
class BakeryColors extends ThemeExtension<BakeryColors> {
  const BakeryColors({
    required this.background,
    required this.cardSurface,
    required this.primaryCrust,
    required this.wheatGold,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.softWash,
  });

  final Color background;
  final Color cardSurface;
  final Color primaryCrust;
  final Color wheatGold;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color softWash;

  @override
  BakeryColors copyWith({
    Color? background,
    Color? cardSurface,
    Color? primaryCrust,
    Color? wheatGold,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? softWash,
  }) => BakeryColors(
    background: background ?? this.background,
    cardSurface: cardSurface ?? this.cardSurface,
    primaryCrust: primaryCrust ?? this.primaryCrust,
    wheatGold: wheatGold ?? this.wheatGold,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    border: border ?? this.border,
    softWash: softWash ?? this.softWash,
  );

  @override
  BakeryColors lerp(covariant BakeryColors? other, double t) {
    if (other is! BakeryColors) return this;
    return BakeryColors(
      background: Color.lerp(background, other.background, t)!,
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t)!,
      primaryCrust: Color.lerp(primaryCrust, other.primaryCrust, t)!,
      wheatGold: Color.lerp(wheatGold, other.wheatGold, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      softWash: Color.lerp(softWash, other.softWash, t)!,
    );
  }
}

class AppTheme {
  // Bakery Minimalist Palette
  static const flourCream = Color(0xFFFAF7F2);
  static const warmWhite = Color(0xFFFFFFFF);
  static const bakedCrust = Color(0xFF8C583A);
  static const wheatGold = Color(0xFFD9A05B);
  static const toastedWheat = Color(0xFF85571E);
  static const softCharcoal = Color(0xFF2C2623);
  static const toastedGray = Color(0xFF7A7067);
  static const subtleBorder = Color(0xFFEAE3D9);
  static const warmWash = Color(0xFFF4EDE2);

  static const _darkBackground = Color(0xFF1A1614);
  static const _darkCard = Color(0xFF241F1C);
  static const _darkBorder = Color(0xFF38302B);
  static const _darkSecondaryText = Color(0xFFC4B9AC);
  static const _darkPrimary = Color(0xFFE6B88A);
  static const _darkWash = Color(0xFF2E2620);

  static const _fontFamily = 'Plus Jakarta Sans';
  static const _fontFallback = <String>[
    'Inter',
    'SF Pro Text',
    'Roboto',
    'sans-serif',
  ];

  static BakeryColors colorsOf(BuildContext context) =>
      Theme.of(context).extension<BakeryColors>() ?? _lightColors;

  static const _lightColors = BakeryColors(
    background: flourCream,
    cardSurface: warmWhite,
    primaryCrust: bakedCrust,
    wheatGold: wheatGold,
    textPrimary: softCharcoal,
    textSecondary: toastedGray,
    border: subtleBorder,
    softWash: warmWash,
  );

  static const _darkColors = BakeryColors(
    background: _darkBackground,
    cardSurface: _darkCard,
    primaryCrust: _darkPrimary,
    wheatGold: wheatGold,
    textPrimary: flourCream,
    textSecondary: _darkSecondaryText,
    border: _darkBorder,
    softWash: _darkWash,
  );

  static ThemeData get light {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: bakedCrust,
      onPrimary: warmWhite,
      primaryContainer: Color(0xFFF3E6D8),
      onPrimaryContainer: softCharcoal,
      secondary: toastedWheat,
      onSecondary: warmWhite,
      secondaryContainer: Color(0xFFF5E6D0),
      onSecondaryContainer: softCharcoal,
      tertiary: wheatGold,
      onTertiary: softCharcoal,
      tertiaryContainer: Color(0xFFF8ECDA),
      onTertiaryContainer: softCharcoal,
      error: Color(0xFFB3261E),
      onError: warmWhite,
      errorContainer: Color(0xFFFBE9E7),
      onErrorContainer: Color(0xFF5F1410),
      surface: flourCream,
      onSurface: softCharcoal,
      surfaceContainerLowest: warmWhite,
      surfaceContainerLow: warmWhite,
      surfaceContainer: Color(0xFFF4EFE6),
      surfaceContainerHigh: Color(0xFFEDE6DA),
      onSurfaceVariant: toastedGray,
      outline: subtleBorder,
      outlineVariant: subtleBorder,
    );
    return _theme(scheme, _lightColors);
  }

  static ThemeData get dark {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: _darkPrimary,
      onPrimary: softCharcoal,
      primaryContainer: Color(0xFF473326),
      onPrimaryContainer: flourCream,
      secondary: wheatGold,
      onSecondary: softCharcoal,
      secondaryContainer: Color(0xFF3E3022),
      onSecondaryContainer: flourCream,
      tertiary: wheatGold,
      onTertiary: softCharcoal,
      tertiaryContainer: Color(0xFF3E3022),
      onTertiaryContainer: flourCream,
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF410002),
      errorContainer: Color(0xFF5C1915),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: _darkBackground,
      onSurface: flourCream,
      surfaceContainerLowest: _darkCard,
      surfaceContainerLow: _darkCard,
      surfaceContainer: Color(0xFF2B2521),
      surfaceContainerHigh: Color(0xFF342D28),
      onSurfaceVariant: _darkSecondaryText,
      outline: _darkBorder,
      outlineVariant: _darkBorder,
    );
    return _theme(scheme, _darkColors);
  }

  static TextStyle tabularNumber(TextStyle? base) =>
      (base ?? const TextStyle()).copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static ThemeData _theme(ColorScheme scheme, BakeryColors bakery) {
    final textTheme = _buildTextTheme(bakery.textPrimary, bakery.textSecondary);
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    const buttonPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 14);
    const buttonMinSize = Size(48, 50);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      textTheme: textTheme,
      scaffoldBackgroundColor: bakery.background,
      extensions: [bakery],
      appBarTheme: AppBarTheme(
        backgroundColor: bakery.background,
        foregroundColor: bakery.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        shape: Border(bottom: BorderSide(color: bakery.border, width: 1)),
      ),
      cardTheme: CardThemeData(
        color: bakery.cardSurface,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: bakery.border, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: bakery.border,
        thickness: 1,
        space: 28,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonMinSize,
          padding: buttonPadding,
          shape: buttonShape,
          elevation: 0,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonMinSize,
          padding: buttonPadding,
          shape: buttonShape,
          foregroundColor: scheme.primary,
          side: BorderSide(color: bakery.border, width: 1),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
          shape: WidgetStatePropertyAll(buttonShape),
          side: WidgetStatePropertyAll(
            BorderSide(color: bakery.border, width: 1),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.secondaryContainer;
            }
            return bakery.cardSurface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return bakery.textPrimary;
            }
            return bakery.textSecondary;
          }),
          textStyle: WidgetStatePropertyAll(textTheme.labelMedium),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bakery.cardSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: bakery.textSecondary),
        floatingLabelStyle: textTheme.bodySmall?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w600,
        ),
        helperStyle: textTheme.bodySmall?.copyWith(color: bakery.textSecondary),
        hintStyle: textTheme.bodyMedium?.copyWith(color: bakery.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: bakery.border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: bakery.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: bakery.cardSurface,
        selectedColor: scheme.secondaryContainer,
        secondarySelectedColor: scheme.secondaryContainer,
        checkmarkColor: scheme.primary,
        elevation: 0,
        pressElevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        side: BorderSide(color: bakery.border, width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: textTheme.labelMedium?.copyWith(color: bakery.textPrimary),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: bakery.cardSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.secondaryContainer,
        height: 74,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? scheme.primary : bakery.textSecondary,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: selected ? bakery.textPrimary : bakery.textSecondary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: bakery.border,
        thumbColor: scheme.primary,
        overlayColor: bakery.wheatGold.withValues(alpha: 0.2),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 22),
        trackHeight: 6,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
        valueIndicatorColor: scheme.primary,
        valueIndicatorTextStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onPrimary,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: bakery.cardSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: bakery.border, width: 1),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: bakery.cardSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          side: BorderSide(color: bakery.border, width: 1),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: softCharcoal,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: flourCream),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      visualDensity: VisualDensity.standard,
    );
  }

  static TextTheme _buildTextTheme(Color primary, Color secondary) => TextTheme(
    headlineMedium: TextStyle(
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      fontSize: 28,
      height: 1.2,
      letterSpacing: -0.5,
      fontWeight: FontWeight.w700,
      color: primary,
    ),
    headlineSmall: TextStyle(
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      fontSize: 24,
      height: 1.25,
      letterSpacing: -0.35,
      fontWeight: FontWeight.w700,
      color: primary,
    ),
    titleLarge: TextStyle(
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      fontSize: 20,
      height: 1.3,
      letterSpacing: -0.2,
      fontWeight: FontWeight.w700,
      color: primary,
    ),
    titleMedium: TextStyle(
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      fontSize: 16,
      height: 1.35,
      letterSpacing: -0.1,
      fontWeight: FontWeight.w600,
      color: primary,
    ),
    titleSmall: TextStyle(
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      fontSize: 14,
      height: 1.35,
      fontWeight: FontWeight.w600,
      color: primary,
    ),
    bodyLarge: TextStyle(
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      fontSize: 16,
      height: 1.5,
      fontWeight: FontWeight.w400,
      color: primary,
    ),
    bodyMedium: TextStyle(
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      fontSize: 14,
      height: 1.45,
      fontWeight: FontWeight.w400,
      color: primary,
    ),
    bodySmall: TextStyle(
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      fontSize: 12.5,
      height: 1.4,
      fontWeight: FontWeight.w400,
      color: secondary,
    ),
    labelLarge: TextStyle(
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      fontSize: 15,
      height: 1.25,
      letterSpacing: 0.1,
      fontWeight: FontWeight.w600,
      color: primary,
    ),
    labelMedium: TextStyle(
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      fontSize: 13,
      height: 1.25,
      letterSpacing: 0.1,
      fontWeight: FontWeight.w600,
      color: primary,
    ),
  );
}
