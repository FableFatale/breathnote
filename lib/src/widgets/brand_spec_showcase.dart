import 'dart:async';

import 'package:flutter/material.dart';

import '../localization/app_strings.dart';
import '../services/haptics.dart';
import '../theme/app_adaptive.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import 'cute_illustrations.dart';
import 'shared_widgets.dart';

/// Opens the live frontend Brand Design System showcase in a modal bottom sheet.
Future<void> showBrandSpecSheet(BuildContext context) {
  unawaited(AppHaptics.selection(context));
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    sheetAnimationStyle: AppMotion.sheetAnimationStyle(context),
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        minChildSize: 0.55,
        maxChildSize: 0.96,
        builder: (context, scrollController) {
          return BrandSpecShowcase(
            scrollController: scrollController,
            onClose: () => Navigator.of(sheetContext).pop(),
          );
        },
      );
    },
  );
}

/// Reusable frontend showcase of Breathnote's Swiss Master v3.0 (Scheme B ·
/// Geist Cardless) brand design system.
///
/// Reads live tokens directly from [AppPalette], [PalermoTokens], and
/// [AppMotion], so Light, Dark (Institutional Obsidian), High-Contrast, and
/// Reduced-Motion modes are reflected accurately in real time.
class BrandSpecShowcase extends StatelessWidget {
  const BrandSpecShowcase({
    super.key,
    this.scrollController,
    this.onClose,
    this.harmonicaKey = 'C',
  });

  final ScrollController? scrollController;
  final VoidCallback? onClose;
  final String harmonicaKey;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pagePadding = AppAdaptive.pagePadding(context);

    final blue = PalermoTokens.blue(isDark);
    final green = PalermoTokens.green(isDark);
    final orange = PalermoTokens.orange(isDark);
    final amber = PalermoTokens.amber(isDark);
    final red = PalermoTokens.red(isDark);

    return ListView(
      key: const Key('brand-spec-showcase'),
      controller: scrollController,
      padding: EdgeInsets.fromLTRB(pagePadding, 8, pagePadding, 28),
      children: [
        _BrandHeader(
          title: strings.t('brandSpecTitle'),
          subtitle: strings.t('brandSpecSubtitle'),
          isDark: isDark,
          onClose: onClose,
        ),
        const SizedBox(height: 18),

        // 01 · Color System (Scheme B)
        SectionLabel(strings.t('brandSpecColors')),
        const SizedBox(height: 10),
        _HairlinePanel(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ColorSwatchTile(label: 'Background', color: palette.background),
              _ColorSwatchTile(label: 'Surface', color: palette.surface),
              _ColorSwatchTile(label: 'Surface High', color: palette.surfaceHigh),
              _ColorSwatchTile(label: 'Primary', color: palette.primary),
              _ColorSwatchTile(label: 'Accent', color: palette.accent),
              _ColorSwatchTile(label: 'Success', color: palette.success),
              _ColorSwatchTile(label: 'Warning', color: palette.warning),
              _ColorSwatchTile(label: 'Danger', color: palette.danger),
              _ColorSwatchTile(label: 'Hairline', color: palette.outline),
              _ColorSwatchTile(label: 'Control 3:1', color: palette.controlBorder),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 02 · Typography & Tabular Numerals
        SectionLabel(strings.t('brandSpecTypography')),
        const SizedBox(height: 10),
        _HairlinePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${strings.t('appTitle')} · Swiss Master v3.0',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                'Title Medium · 16px SemiBold / -0.2 tracking',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Body Medium · 14.5px Regular — Scheme B Institutional Cool Gray & Obsidian.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: palette.muted,
                ),
              ),
              const SizedBox(height: 10),
              Divider(height: 1, color: palette.outline),
              const SizedBox(height: 10),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '440.0 Hz',
                    style: TextStyle(
                      color: palette.text,
                      fontFamily: 'monospace',
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    '+00 cents',
                    style: TextStyle(
                      color: palette.success,
                      fontFamily: 'monospace',
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    '98 / 100',
                    style: TextStyle(
                      color: palette.primary,
                      fontFamily: 'monospace',
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 03 · Converged Radii & 1px Hairlines
        SectionLabel(strings.t('brandSpecGeometry')),
        const SizedBox(height: 10),
        _HairlinePanel(
          child: Row(
            children: [
              Expanded(
                child: _RadiusSpecimen(
                  label: 'Cardless',
                  px: '0px',
                  radius: PalermoTokens.radiusCardless,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RadiusSpecimen(
                  label: 'Control',
                  px: '10px',
                  radius: PalermoTokens.radiusControl,
                  useControlBorder: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RadiusSpecimen(
                  label: 'Panel',
                  px: '12px',
                  radius: PalermoTokens.radiusPanel,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RadiusSpecimen(
                  label: 'Sheet',
                  px: '16px',
                  radius: PalermoTokens.radius16,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 04 · Shared UI Primitives
        SectionLabel(strings.t('brandSpecComponents')),
        const SizedBox(height: 10),
        KpiCorridor(
          items: [
            KpiCorridorItem(
              label: 'A4 REF',
              value: '440.0',
              caption: 'Hz · tabular',
              valueColor: palette.primary,
            ),
            KpiCorridorItem(
              label: 'IN-TUNE',
              value: '±5¢',
              caption: 'Emerald',
              valueColor: palette.success,
            ),
            KpiCorridorItem(
              label: 'RADIUS',
              value: '0/10/12',
              caption: 'px flat',
              valueColor: palette.accent,
            ),
          ],
        ),
        const SizedBox(height: 10),
        _HairlinePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  Pill(
                    label: 'Blow ↑',
                    icon: Icons.arrow_upward_rounded,
                    color: blue.mutedFill,
                    foreground: blue.emphasis,
                    borderColor: blue.border,
                  ),
                  Pill(
                    label: 'In-Tune',
                    icon: Icons.check_rounded,
                    color: green.mutedFill,
                    foreground: green.emphasis,
                    borderColor: green.border,
                  ),
                  Pill(
                    label: 'Draw ↓',
                    icon: Icons.arrow_downward_rounded,
                    color: orange.mutedFill,
                    foreground: orange.emphasis,
                    borderColor: orange.border,
                  ),
                  Pill(
                    label: 'Warning',
                    icon: Icons.warning_amber_rounded,
                    color: amber.mutedFill,
                    foreground: amber.emphasis,
                    borderColor: amber.border,
                  ),
                  Pill(
                    label: 'Off-Pitch',
                    icon: Icons.error_outline_rounded,
                    color: red.mutedFill,
                    foreground: red.emphasis,
                    borderColor: red.border,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  HarmonicaKeyPill(
                    harmonicaKey: harmonicaKey,
                    onTap: () => unawaited(AppHaptics.selection(context)),
                  ),
                  const HarmonicaBrandIcon(size: 24),
                  const ChumingBird(
                    size: 30,
                    mood: ChumingMood.idle,
                    interactive: false,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 05 · Motion & 11 Brand Core Principles
        SectionLabel(strings.t('brandSpecMotion')),
        const SizedBox(height: 10),
        _HairlinePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'micro ${AppMotion.micro.inMilliseconds}ms · '
                'comp ${AppMotion.comp.inMilliseconds}ms · '
                'layout ${AppMotion.layout.inMilliseconds}ms · '
                'Cubic(0.16, 1.0, 0.3, 1.0)',
                style: TextStyle(
                  color: palette.primary,
                  fontFamily: 'monospace',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 10),
              Divider(height: 1, color: palette.outline),
              const SizedBox(height: 8),
              for (var i = 0; i < _brandPrinciples.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 24,
                        child: Text(
                          '${i + 1}'.padLeft(2, '0'),
                          style: TextStyle(
                            color: palette.primary,
                            fontFamily: 'monospace',
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          _brandPrinciples[i],
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: palette.text,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

const List<String> _brandPrinciples = [
  'Single Accent Discipline — Cobalt Blue primary; decoupled semantic families.',
  'Cardless Flat Architecture — 1px structural hairlines, zero page drop shadows.',
  'Converged Radius Tiers — 0px cardless, 10px controls, 12px panels, 16px sheets.',
  'Scheme B Surfaces — Cool Gray (#F7F8FA) Light & Institutional Obsidian (#090A0F) Dark.',
  'WCAG 1.4.11 Control Borders — >= 3:1 non-text contrast on interactive inputs.',
  'Tabular Numerals — Monospace + tabularFigures() on Hz, cents, scores & BPM.',
  'Geist 100-400-900 Static Badges — Soft fill, 1px hairline border, high-contrast ink.',
  'Typography Floor — Minimum 10px readable CJK floor across compact layouts.',
  'Swiss Decel Motion — 110ms / 180ms / 280ms with Cubic(0.16, 1.0, 0.3, 1.0).',
  '100% Local-First Audio Privacy — Zero raw audio recording or cloud upload.',
  'Adaptive Compact Resilience — Zero overflow at 280x640 (1.5x text scale).',
];

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({
    required this.title,
    required this.subtitle,
    required this.isDark,
    this.onClose,
  });

  final String title;
  final String subtitle;
  final bool isDark;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final blue = PalermoTokens.blue(isDark);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: blue.mutedFill,
            borderRadius: BorderRadius.circular(PalermoTokens.radiusControl),
            border: Border.all(color: blue.border),
          ),
          alignment: Alignment.center,
          child: const HarmonicaBrandIcon(size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: palette.muted,
                ),
              ),
            ],
          ),
        ),
        if (onClose != null) ...[
          const SizedBox(width: 8),
          IconButton(
            key: const Key('brand-spec-close'),
            onPressed: onClose,
            icon: Icon(Icons.close_rounded, color: palette.muted),
            style: IconButton.styleFrom(
              minimumSize: const Size(40, 40),
              fixedSize: const Size(40, 40),
            ),
          ),
        ],
      ],
    );
  }
}

class _HairlinePanel extends StatelessWidget {
  const _HairlinePanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(PalermoTokens.radiusPanel),
        border: Border.all(color: palette.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: child,
      ),
    );
  }
}

class _ColorSwatchTile extends StatelessWidget {
  const _ColorSwatchTile({required this.label, required this.color});

  final String label;
  final Color color;

  String get _hex {
    final rgb = color.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Container(
      width: 112,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: palette.surfaceHigh.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(PalermoTokens.radiusControl),
        border: Border.all(color: palette.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: palette.outline),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.text,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  _hex,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.muted,
                    fontFamily: 'monospace',
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RadiusSpecimen extends StatelessWidget {
  const _RadiusSpecimen({
    required this.label,
    required this.px,
    required this.radius,
    this.useControlBorder = false,
  });

  final String label;
  final String px;
  final double radius;
  final bool useControlBorder;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: palette.surfaceHigh.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: useControlBorder ? palette.controlBorder : palette.outline,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              px,
              style: TextStyle(
                color: palette.primary,
                fontFamily: 'monospace',
                fontSize: 12,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                color: palette.muted,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
