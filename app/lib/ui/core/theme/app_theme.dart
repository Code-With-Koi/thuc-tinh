import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

import 'app_tokens.dart';

abstract final class AppTheme {
  static const Color _amber = Color(0xFFD97706);

  static final ThemeData light = _createTheme(
    const ColorScheme.light(
      primary: Color(0xFF8A4700),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFFFDCC0),
      onPrimaryContainer: Color(0xFF2D1600),
      secondary: Color(0xFF62584D),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFFFDCC0),
      onSecondaryContainer: Color(0xFF291800),
      surface: Color(0xFFFFFBF7),
      onSurface: Color(0xFF211A14),
      surfaceContainerHighest: Color(0xFFF2ECE5),
      onSurfaceVariant: Color(0xFF51463B),
      outline: Color(0xFF817568),
      outlineVariant: Color(0xFF97816A),
      error: Color(0xFFBA1A1A),
      onError: Colors.white,
    ),
  );

  static final ThemeData dark = _createTheme(
    const ColorScheme.dark(
      primary: Color(0xFFFFB45C),
      onPrimary: Color(0xFF321A00),
      primaryContainer: Color(0xFF633100),
      onPrimaryContainer: Color(0xFFFFDCC0),
      secondary: Color(0xFFD0C4B8),
      onSecondary: Color(0xFF402C18),
      secondaryContainer: Color(0xFF59432D),
      onSecondaryContainer: Color(0xFFFFDCC0),
      surface: Color(0xFF111720),
      onSurface: Color(0xFFEAE1D8),
      surfaceContainerHighest: Color(0xFF252D38),
      onSurfaceVariant: Color(0xFFD0C4B8),
      outline: Color(0xFF9B8F83),
      outlineVariant: Color(0xFF8A7966),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
    ),
  );

  static final FThemeData foruiLight = _createForuiTheme(light.colorScheme);
  static final FThemeData foruiDark = _createForuiTheme(dark.colorScheme);

  static FThemeData _createForuiTheme(ColorScheme colors) {
    final base = colors.brightness == Brightness.dark
        ? FTheme.neutral.dark.touch
        : FTheme.neutral.light.touch;

    return FThemeData(
      colors: base.colors.copyWith(
        brightness: colors.brightness,
        background: colors.surface,
        foreground: colors.onSurface,
        primary: colors.primary,
        primaryForeground: colors.onPrimary,
        secondary: colors.secondaryContainer,
        secondaryForeground: colors.onSecondaryContainer,
        muted: colors.surfaceContainerHighest,
        mutedForeground: colors.onSurfaceVariant,
        destructive: colors.error,
        destructiveForeground: colors.onError,
        error: colors.error,
        errorForeground: colors.onError,
        card: colors.surfaceContainerHighest,
        border: colors.outlineVariant,
      ),
      typography: base.typography,
      style: base.style,
      touch: true,
      debugLabel: 'Thức Tỉnh ${colors.brightness.name}',
    );
  }

  static ThemeData _createTheme(ColorScheme colors) {
    final borderRadius = BorderRadius.circular(AppTokens.radiusInput);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        shape: Border(bottom: BorderSide(color: colors.outlineVariant)),
        titleTextStyle: TextStyle(
          color: colors.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.surfaceContainerHighest,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space4,
          vertical: AppTokens.space3,
        ),
        border: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: colors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: colors.error, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected) ? colors.primary : null;
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected) ? colors.primary : null;
        }),
      ),
      dividerColor: colors.outlineVariant,
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.inverseSurface,
        contentTextStyle: TextStyle(color: colors.onInverseSurface),
      ),
    ).copyWith(colorScheme: colors.copyWith(tertiary: _amber));
  }
}
