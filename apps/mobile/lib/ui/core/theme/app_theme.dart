import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

import 'app_tokens.dart';

abstract final class AppTheme {
  static final ThemeData light = _createTheme(
    const ColorScheme.light(
      primary: Color(0xFF174EA6),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFDCEBFF),
      onPrimaryContainer: Color(0xFF092954),
      secondary: Color(0xFF31597E),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFE0ECF8),
      onSecondaryContainer: Color(0xFF142D48),
      tertiary: Color(0xFF0E7490),
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFFD1F0F6),
      onTertiaryContainer: Color(0xFF00343E),
      surface: Color(0xFFF4F7FC),
      onSurface: Color(0xFF172334),
      surfaceContainerHighest: Colors.white,
      onSurfaceVariant: Color(0xFF4F6075),
      outline: Color(0xFF61758C),
      outlineVariant: Color(0xFF768AA1),
      error: Color(0xFFBA1A1A),
      onError: Colors.white,
    ),
  );

  static final ThemeData dark = _createTheme(
    const ColorScheme.dark(
      primary: Color(0xFF8FC7FF),
      onPrimary: Color(0xFF08213D),
      primaryContainer: Color(0xFF1D3D62),
      onPrimaryContainer: Color(0xFFDCEEFF),
      secondary: Color(0xFFA9C6E2),
      onSecondary: Color(0xFF102238),
      secondaryContainer: Color(0xFF223B57),
      onSecondaryContainer: Color(0xFFE0EEFA),
      tertiary: Color(0xFF59D6E8),
      onTertiary: Color(0xFF052734),
      tertiaryContainer: Color(0xFF0F4B5B),
      onTertiaryContainer: Color(0xFFC9F7FD),
      surface: Color(0xFF071421),
      onSurface: Color(0xFFE6F0FF),
      surfaceContainerHighest: Color(0xFF102238),
      onSurfaceVariant: Color(0xFFB2C4DA),
      outline: Color(0xFF8DA6BF),
      outlineVariant: Color(0xFF5F7894),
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
      iconTheme: const IconThemeData(size: AppTokens.iconStandard),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        iconTheme: const IconThemeData(size: AppTokens.iconStandard),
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
    );
  }
}
