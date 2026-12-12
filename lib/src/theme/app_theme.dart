import 'package:flutter/material.dart';

import 'palermo_tokens.dart';

export 'palermo_tokens.dart';

// Scheme B Institutional Cobalt & Acoustic Draw accent anchors.
const _lightPrimary = Color(0xFF2563EB);
const _lightAccent = Color(0xFFEA580C);
const _darkPrimary = Color(0xFF3B82F6);
const _darkAccent = Color(0xFFFB923C);

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceHigh,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.accentInk,
    required this.text,
    required this.muted,
    required this.success,
    required this.warning,
    required this.danger,
    required this.outline,
    this.controlBorder = PalermoTokens.lightBorderHard,
  });

  /// Scheme B Light Mode Palette (Institutional Cool Gray)
  static const light = AppPalette(
    background: PalermoTokens.lightBgSecondary, // #F7F8FA
    surface: PalermoTokens.lightBgPrimary, // #FFFFFF
    surfaceHigh: PalermoTokens.lightBgTertiary, // #EEF0F4
    primary: _lightPrimary, // #2563EB
    onPrimary: Color(0xFFFFFFFF),
    accent: _lightAccent, // #EA580C
    accentInk: Color(0xFF1D4ED8),
    text: PalermoTokens.lightTextPrimary, // #111318
    muted: PalermoTokens.lightTextSecondary, // #525866
    success: Color(0xFF16A34A), // #16A34A
    warning: Color(0xFFB45309), // #B45309
    danger: Color(0xFFB91C1C), // #B91C1C
    outline: PalermoTokens.lightBorder, // #E2E5EC
    controlBorder: PalermoTokens.lightBorderHard, // #8C94A6
  );

  /// Scheme B Dark Mode Palette (Institutional Obsidian)
  static const dark = AppPalette(
    background: PalermoTokens.darkBgBase, // #090A0F
    surface: PalermoTokens.darkBgPrimary, // #161922
    surfaceHigh: PalermoTokens.darkBgSecondary, // #1C202B
    primary: _darkPrimary, // #3B82F6
    onPrimary: Color(0xFFFFFFFF),
    accent: _darkAccent, // #FB923C
    accentInk: Color(0xFF93C5FD),
    text: PalermoTokens.darkTextPrimary, // #F4F5F7
    muted: PalermoTokens.darkTextSecondary, // #8B93A7
    success: Color(0xFF22C55E), // #22C55E
    warning: Color(0xFFF59E0B), // #F59E0B
    danger: Color(0xFFDC2626), // #DC2626
    outline: PalermoTokens.darkBorder, // #262B38
    controlBorder: PalermoTokens.darkBorderHard, // #525B70
  );

  final Color background;
  final Color surface;
  final Color surfaceHigh;
  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color accentInk;
  final Color text;
  final Color muted;
  final Color success;
  final Color warning;
  final Color danger;
  final Color outline;

  /// WCAG 1.4.11 >= 3.0:1 border reserved for interactive controls
  /// (inputs, buttons, filter pills), distinct from structural [outline] hairlines.
  final Color controlBorder;

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceHigh,
    Color? primary,
    Color? onPrimary,
    Color? accent,
    Color? accentInk,
    Color? text,
    Color? muted,
    Color? success,
    Color? warning,
    Color? danger,
    Color? outline,
    Color? controlBorder,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceHigh: surfaceHigh ?? this.surfaceHigh,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      accentInk: accentInk ?? this.accentInk,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      outline: outline ?? this.outline,
      controlBorder: controlBorder ?? this.controlBorder,
    );
  }

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceHigh: Color.lerp(surfaceHigh, other.surfaceHigh, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentInk: Color.lerp(accentInk, other.accentInk, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      controlBorder: Color.lerp(controlBorder, other.controlBorder, t)!,
    );
  }

  static const List<Color> holeSpectrum = PalermoTokens.holeSpectrum;

  static Color holeColor(int hole) {
    final index = (hole - 1).clamp(0, holeSpectrum.length - 1);
    return holeSpectrum[index];
  }
}

extension AppThemeContext on BuildContext {
  AppPalette get colors =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;

  AppPalette get palette => colors;
}

abstract final class AppTheme {
  static ThemeData light({
    required bool highContrast,
    required bool reduceMotion,
  }) {
    return _build(
      palette: AppPalette.light,
      brightness: Brightness.light,
      highContrast: highContrast,
      reduceMotion: reduceMotion,
    );
  }

  static ThemeData dark({
    required bool highContrast,
    required bool reduceMotion,
  }) {
    return _build(
      palette: AppPalette.dark,
      brightness: Brightness.dark,
      highContrast: highContrast,
      reduceMotion: reduceMotion,
    );
  }

  static ThemeData _build({
    required AppPalette palette,
    required Brightness brightness,
    required bool highContrast,
    required bool reduceMotion,
  }) {
    final isDark = brightness == Brightness.dark;
    final textColor = highContrast
        ? isDark
              ? Colors.white
              : Colors.black
        : palette.text;
    final outline = highContrast ? palette.controlBorder : palette.outline;
    final controlBorder = highContrast ? textColor : palette.controlBorder;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: palette.primary,
          brightness: brightness,
          primary: palette.primary,
          onPrimary: palette.onPrimary,
          secondary: palette.primary,
          surface: palette.surface,
          error: palette.danger,
        ).copyWith(
          primary: palette.primary,
          onPrimary: palette.onPrimary,
          secondary: palette.primary,
          onSecondary: palette.onPrimary,
          primaryContainer: palette.primary.withValues(alpha: 0.12),
          onPrimaryContainer: textColor,
          surface: palette.surface,
          onSurface: textColor,
          onSurfaceVariant: palette.muted,
          surfaceContainerLow: palette.surface,
          surfaceContainer: palette.surface,
          surfaceContainerHigh: palette.surfaceHigh,
          surfaceContainerHighest: palette.surfaceHigh,
          outline: outline,
          outlineVariant: outline,
          error: palette.danger,
        );

    const tabularFeatures = [FontFeature.tabularFigures()];

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: 'MingjieSans',
      scaffoldBackgroundColor: palette.background,
      extensions: [palette],
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: reduceMotion
                ? const _NoTransitionsBuilder()
                : const FadeForwardsPageTransitionsBuilder(),
        },
      ),
      textTheme: TextTheme(
        displayLarge: TextStyle(
          color: textColor,
          fontFamily: 'MingjieSans',
          fontSize: 56,
          height: 1.0,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.0,
          fontFeatures: tabularFeatures,
        ),
        displaySmall: TextStyle(
          color: textColor,
          fontFamily: 'MingjieSans',
          fontSize: 28,
          height: 1.2,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          fontFeatures: tabularFeatures,
        ),
        headlineSmall: TextStyle(
          color: textColor,
          fontFamily: 'MingjieSans',
          fontSize: 20,
          height: 1.3,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          color: textColor,
          fontFamily: 'MingjieSans',
          fontSize: 20,
          height: 1.3,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.25,
        ),
        titleMedium: TextStyle(
          color: textColor,
          fontFamily: 'MingjieSans',
          fontSize: 16,
          height: 1.35,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        bodyMedium: TextStyle(
          color: textColor,
          fontSize: 14,
          height: 1.5,
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
        ),
        bodySmall: TextStyle(
          color: palette.muted,
          fontSize: 12,
          height: 1.45,
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
        ),
        labelLarge: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PalermoTokens.radiusPanel),
          side: BorderSide(color: outline),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        elevation: 8,
        shadowColor: const Color(0x26000000),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PalermoTokens.radiusPanel),
          side: BorderSide(color: outline),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark
            ? PalermoTokens.darkBgShell
            : palette.background,
        foregroundColor: textColor,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: Border(bottom: BorderSide(color: outline)),
        titleTextStyle: TextStyle(
          color: textColor,
          fontFamily: 'MingjieSans',
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 76,
        elevation: 0,
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: palette.primary.withValues(alpha: 0.12),
        indicatorShape: const StadiumBorder(),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? palette.primary
                : palette.muted,
            size: 22,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            color: states.contains(WidgetState.selected)
                ? palette.primary
                : palette.muted,
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            letterSpacing: 0,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PalermoTokens.radiusControl),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: textColor,
          side: BorderSide(color: controlBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PalermoTokens.radiusControl),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PalermoTokens.radiusControl),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PalermoTokens.radiusControl),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PalermoTokens.radiusControl),
          borderSide: BorderSide(color: controlBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PalermoTokens.radiusControl),
          borderSide: BorderSide(color: controlBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PalermoTokens.radiusControl),
          borderSide: BorderSide(color: textColor, width: 1.5),
        ),
      ),
      searchBarTheme: SearchBarThemeData(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStatePropertyAll(palette.surface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        side: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.focused)) {
            return BorderSide(color: textColor, width: 1.5);
          }
          return BorderSide(color: controlBorder);
        }),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PalermoTokens.radiusControl),
          ),
        ),
      ),
      dividerColor: outline,
      dividerTheme: DividerThemeData(
        color: outline,
        thickness: 1,
        space: 1,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: palette.primary,
        inactiveTrackColor: palette.surfaceHigh,
        thumbColor: palette.primary,
        overlayColor: palette.primary.withValues(alpha: 0.12),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? palette.onPrimary
              : palette.surface;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? palette.primary
              : palette.surfaceHigh;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? palette.primary
              : controlBorder;
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: textColor,
        contentTextStyle: TextStyle(color: palette.background),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PalermoTokens.radiusControl),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        modalElevation: 8,
        shadowColor: const Color(0x26000000),
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(PalermoTokens.radius16),
          ),
        ),
      ),
    );
  }
}

class _NoTransitionsBuilder extends PageTransitionsBuilder {
  const _NoTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}
