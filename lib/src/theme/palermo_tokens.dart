import 'package:flutter/material.dart';

/// Semantic color family aligned with Swiss Master v3.0 / Geist `100-400-900`
/// tiers (adapted from `trade-new` Scheme B for Breathnote / 初鸣).
/// Each accent family provides 4 coordinated tokens:
/// - [base]: Primary vibrant fill / icon / active signal color
/// - [border]: Subtle `1px` hairline border tint (`alpha-400` tier)
/// - [mutedFill]: Soft background badge/pill fill (`100` tier)
/// - [emphasis]: High-contrast text / ink color on [mutedFill] (`900` tier)
@immutable
class PalermoSemanticFamily {
  const PalermoSemanticFamily({
    required this.base,
    required this.border,
    required this.mutedFill,
    required this.emphasis,
  });

  final Color base;
  final Color border;
  final Color mutedFill;
  final Color emphasis;
}

/// Complete Scheme B Design System Tokens (Institutional Cool Gray & Obsidian)
/// adapted for Breathnote (初鸣). Preserves `PalermoTokens` symbol names for
/// full API compatibility across screens and widgets.
abstract final class PalermoTokens {
  // ── Light Mode Surfaces (Institutional Cool Gray) ─────────────────
  static const lightBgBase = Color(0xFFFFFFFF);
  static const lightBgPrimary = Color(0xFFFFFFFF);
  static const lightBgSecondary = Color(0xFFF7F8FA);
  static const lightBgTertiary = Color(0xFFEEF0F4);
  static const lightBgQuaternary = Color(0xFFE4E7EE);

  // ── Light Mode Foregrounds & Borders ──────────────────────────────
  static const lightTextPrimary = Color(0xFF111318);
  static const lightTextSecondary = Color(0xFF525866);
  static const lightTextTertiary = Color(0xFF6B7280);
  static const lightTextQuaternary = Color(0xFF9CA3AF);
  static const lightBorder = Color(0xFFE2E5EC); // 1px structural hairline
  static const lightBorderHard = Color(0xFF8C94A6); // WCAG 1.4.11 >= 3.0:1

  // ── Dark Mode Surfaces (Institutional Obsidian) ───────────────────
  static const darkBgBase = Color(0xFF090A0F);
  static const darkBgShell = Color(0xFF11131A);
  static const darkBgPrimary = Color(0xFF161922);
  static const darkBgSecondary = Color(0xFF1C202B);
  static const darkBgTertiary = Color(0xFF232836);
  static const darkBgQuaternary = Color(0xFF2E3446);

  // ── Dark Mode Foregrounds & Borders ───────────────────────────────
  static const darkTextPrimary = Color(0xFFF4F5F7);
  static const darkTextSecondary = Color(0xFF8B93A7);
  static const darkTextTertiary = Color(0xFF6B7387);
  static const darkBorder = Color(0xFF262B38); // 1px structural hairline
  static const darkBorderHard = Color(0xFF525B70); // WCAG 1.4.11 >= 3.0:1

  // ── Semantic Accent Families (Light Mode · Geist 100-400-900) ─────
  /// One Accent Colour: Institutional Cobalt Blue (active state / blow ↑).
  static const blueLight = PalermoSemanticFamily(
    base: Color(0xFF2563EB),
    border: Color(0xFFBFDBFE),
    mutedFill: Color(0xFFEFF6FF),
    emphasis: Color(0xFF1D4ED8),
  );

  /// Emerald: In-tune lock (±10¢) / completed lesson.
  static const greenLight = PalermoSemanticFamily(
    base: Color(0xFF16A34A),
    border: Color(0xFFBBF7D0),
    mutedFill: Color(0xFFF0FDF4),
    emphasis: Color(0xFF15803D),
  );

  /// Orange: Draw ↓ / streak counter.
  static const orangeLight = PalermoSemanticFamily(
    base: Color(0xFFEA580C),
    border: Color(0xFFFED7AA),
    mutedFill: Color(0xFFFFF7ED),
    emphasis: Color(0xFFC2410C),
  );

  /// Amber: Near-pitch guidance (10¢~25¢) / stale warning.
  static const amberLight = PalermoSemanticFamily(
    base: Color(0xFFB45309),
    border: Color(0xFFFDE68A),
    mutedFill: Color(0xFFFEF8EC),
    emphasis: Color(0xFF92400E),
  );

  /// Decoupled Danger Crimson: Pitch off (>25¢) / destructive actions.
  static const redLight = PalermoSemanticFamily(
    base: Color(0xFFB91C1C),
    border: Color(0xFFFECACA),
    mutedFill: Color(0xFFFEF2F2),
    emphasis: Color(0xFF991B1B),
  );

  static const purpleLight = PalermoSemanticFamily(
    base: Color(0xFF9333EA),
    border: Color(0xFFE9D5FF),
    mutedFill: Color(0xFFFAF5FF),
    emphasis: Color(0xFF7E22CE),
  );

  static const cyanLight = PalermoSemanticFamily(
    base: Color(0xFF0891B2),
    border: Color(0xFFCFFAFE),
    mutedFill: Color(0xFFECFEFF),
    emphasis: Color(0xFF0E7490),
  );

  // ── Semantic Accent Families (Dark Mode · Obsidian 100-400-900) ───
  static const blueDark = PalermoSemanticFamily(
    base: Color(0xFF3B82F6),
    border: Color(0xFF1E3A5F),
    mutedFill: Color(0xFF101D35),
    emphasis: Color(0xFF93C5FD),
  );

  static const greenDark = PalermoSemanticFamily(
    base: Color(0xFF22C55E),
    border: Color(0xFF14532D),
    mutedFill: Color(0xFF092117),
    emphasis: Color(0xFF86EFAC),
  );

  static const orangeDark = PalermoSemanticFamily(
    base: Color(0xFFFB923C),
    border: Color(0xFF5C2D12),
    mutedFill: Color(0xFF2A1508),
    emphasis: Color(0xFFFDBA74),
  );

  static const amberDark = PalermoSemanticFamily(
    base: Color(0xFFF59E0B),
    border: Color(0xFF5E450B),
    mutedFill: Color(0xFF281800),
    emphasis: Color(0xFFFCD34D),
  );

  static const redDark = PalermoSemanticFamily(
    base: Color(0xFFDC2626),
    border: Color(0xFF5C1D20),
    mutedFill: Color(0xFF2A0E11),
    emphasis: Color(0xFFFCA5A5),
  );

  static PalermoSemanticFamily blue(bool isDark) =>
      isDark ? blueDark : blueLight;
  static PalermoSemanticFamily green(bool isDark) =>
      isDark ? greenDark : greenLight;
  static PalermoSemanticFamily orange(bool isDark) =>
      isDark ? orangeDark : orangeLight;
  static PalermoSemanticFamily amber(bool isDark) =>
      isDark ? amberDark : amberLight;
  static PalermoSemanticFamily red(bool isDark) =>
      isDark ? redDark : redLight;

  // ── 10-Hole Chromatic Spectrum (Restrained Acoustic Palette) ──────
  static const List<Color> holeSpectrum = [
    Color(0xFFDC2626), // Hole 1 - Crimson
    Color(0xFFEA580C), // Hole 2 - Warm Orange
    Color(0xFFD97706), // Hole 3 - Amber
    Color(0xFF16A34A), // Hole 4 - Emerald (First Note C5)
    Color(0xFF0891B2), // Hole 5 - Cyan
    Color(0xFF0284C7), // Hole 6 - Sky Cobalt
    Color(0xFF2563EB), // Hole 7 - Institutional Cobalt
    Color(0xFF4F46E5), // Hole 8 - Indigo
    Color(0xFF9333EA), // Hole 9 - Signal Violet
    Color(0xFFDB2777), // Hole 10 - Rose
  ];

  // ── Converged Border Radii (0 / 10 / 12 primary tiers) ────────────
  static const double radiusCardless = 0;
  static const double radiusControl = 10;
  static const double radiusPanel = 12;

  static const double radius4 = 4;
  static const double radius6 = 6;
  static const double radius8 = 8;
  static const double radius10 = 10;
  static const double radius12 = 12;
  static const double radius16 = 16;
  static const double radius20 = 20;
  static const double radius24 = 24;
  static const double radiusFull = 9999;

  // ── Floating-Only Surface Shadows (Above-the-page layers only) ────
  static const List<BoxShadow> shadowLowLight = [
    BoxShadow(
      color: Color(0x0A0F172A),
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
    BoxShadow(
      color: Color(0x0F0F172A),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> shadowMediumLight = [
    BoxShadow(
      color: Color(0x140F172A),
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color(0x0A0F172A),
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
  ];
}
