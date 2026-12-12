import 'dart:async';

import 'package:flutter/material.dart';

import '../localization/app_strings.dart';
import '../services/haptics.dart';
import '../state/app_controller.dart';
import '../theme/app_adaptive.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_spec_showcase.dart';
import '../widgets/cute_illustrations.dart';
import '../widgets/harmonica_guide.dart' show showHarmonicaKeyPicker;
import '../widgets/liquid_glass_tab_bar.dart';
import '../widgets/pro_paywall_sheet.dart';
import '../widgets/shared_widgets.dart';
import 'help_screen.dart';
import 'legal_document_screen.dart';
import 'local_data_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context) async {
    final controller = AppScope.read(context);
    final strings = context.strings;
    final fieldController = TextEditingController(
      text: controller.displayName == AppController.defaultDisplayName
          ? strings.t('profileDefaultName')
          : controller.displayName,
    );
    final value = await showDialog<String>(
      context: context,
      animationStyle: AppMotion.animationStyle(context),
      builder: (context) => AlertDialog(
        title: Text(strings.t('editNickname')),
        content: TextField(
          key: const Key('profile-name-field'),
          controller: fieldController,
          autofocus: true,
          maxLength: 20,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(labelText: strings.t('localNickname')),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(strings.t('commonCancel')),
          ),
          FilledButton(
            key: const Key('save-profile-name'),
            onPressed: () => Navigator.pop(context, fieldController.text),
            child: Text(strings.t('commonSave')),
          ),
        ],
      ),
    );
    if (value == null || value.trim().isEmpty || !context.mounted) return;
    if (controller.displayName == AppController.defaultDisplayName &&
        value.trim() == strings.t('profileDefaultName')) {
      return;
    }
    await controller.setDisplayName(value);
    if (!context.mounted) return;
    await AppHaptics.success(context);
  }

  Future<void> _chooseKey(BuildContext context) async {
    await showHarmonicaKeyPicker(context);
  }

  Future<void> _showAccessibility(BuildContext context) async {
    unawaited(AppHaptics.selection(context));
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      sheetAnimationStyle: AppMotion.sheetAnimationStyle(context),
      builder: (context) {
        final controller = AppScope.of(context);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.strings.t('accessibilityDisplay'),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 18),
                Text(
                  context.strings.t('textSize'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                SegmentedButton<double>(
                  segments: const [
                    ButtonSegment(value: 0.9, label: Text('90%')),
                    ButtonSegment(value: 1, label: Text('100%')),
                    ButtonSegment(value: 1.1, label: Text('110%')),
                    ButtonSegment(value: 1.2, label: Text('120%')),
                  ],
                  selected: {controller.textScale},
                  showSelectedIcon: false,
                  onSelectionChanged: (value) async {
                    await controller.setTextScale(value.first);
                    if (!context.mounted) return;
                    await AppHaptics.selection(context);
                  },
                ),
                const SizedBox(height: 14),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.contrast_rounded),
                  title: Text(context.strings.t('highContrast')),
                  value: controller.highContrast,
                  onChanged: (value) async {
                    await controller.setHighContrast(value);
                    if (!context.mounted) return;
                    await AppHaptics.selection(context);
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.animation_rounded),
                  title: Text(context.strings.t('reduceMotion')),
                  value: controller.reduceMotion,
                  onChanged: (value) async {
                    await controller.setReduceMotion(value);
                    if (!context.mounted) return;
                    await AppHaptics.selection(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showAppearanceLanguage(BuildContext context) async {
    unawaited(AppHaptics.selection(context));
    await showModalBottomSheet<void>(
      context: context,
      sheetAnimationStyle: AppMotion.sheetAnimationStyle(context),
      builder: (context) {
        final controller = AppScope.of(context);
        final strings = context.strings;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.t('appearanceLanguage'),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 20),
                Text(
                  strings.t('theme'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    segments: [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text(strings.t('themeSystem')),
                        icon: const Icon(Icons.brightness_auto_rounded),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text(strings.t('themeLight')),
                        icon: const Icon(Icons.light_mode_rounded),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text(strings.t('themeDark')),
                        icon: const Icon(Icons.dark_mode_rounded),
                      ),
                    ],
                    selected: {controller.themeMode},
                    showSelectedIcon: false,
                    onSelectionChanged: (value) async {
                      await controller.setThemeMode(value.first);
                      if (!context.mounted) return;
                      await AppHaptics.selection(context);
                    },
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  strings.t('language'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    key: const Key('language-selector'),
                    segments: [
                      ButtonSegment(
                        value: 'zh',
                        label: Text(strings.t('languageChinese')),
                      ),
                      ButtonSegment(
                        value: 'en',
                        label: Text(strings.t('languageEnglish')),
                      ),
                      ButtonSegment(
                        value: 'ja',
                        label: Text(strings.t('languageJapanese')),
                      ),
                    ],
                    selected: {controller.languageCode},
                    showSelectedIcon: false,
                    onSelectionChanged: (value) async {
                      await controller.setLanguageCode(value.first);
                      if (!context.mounted) return;
                      await AppHaptics.selection(context);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final palette = context.colors;
    final strings = context.strings;
    final displayName =
        controller.displayName == AppController.defaultDisplayName
        ? strings.t('profileDefaultName')
        : controller.displayName;
    final pagePadding = AppAdaptive.pagePadding(context);
    return ListView(
      key: const PageStorageKey('profile'),
      padding: EdgeInsets.fromLTRB(
        pagePadding,
        20,
        pagePadding,
        floatingNavBarClearance(context, extra: 40),
      ),
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(PalermoTokens.radiusPanel),
            border: Border.all(color: palette.outline),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: palette.surfaceHigh,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: palette.controlBorder,
                      width: 1.2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: ChumingBird(
                    size: 42,
                    mood: controller.practiceDates.isNotEmpty
                        ? ChumingMood.celebrating
                        : ChumingMood.idle,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    displayName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton.outlined(
                  key: const Key('edit-profile-name'),
                  tooltip: strings.t('editNickname'),
                  onPressed: () => _editName(context),
                  icon: const Icon(Icons.edit_rounded, size: 20),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        KpiCorridor(
          items: [
            KpiCorridorItem(
              label: strings.t('practiceDays'),
              value: '${controller.practiceDates.length}',
              valueColor: palette.primary,
            ),
            KpiCorridorItem(
              label: strings.t('practiceMinutes'),
              value: '${controller.practiceMinutes}',
              caption: strings.t('minuteUnit'),
              valueColor: palette.success,
            ),
            KpiCorridorItem(
              label: strings.t('bestScore'),
              value: '${controller.bestScore}',
              caption: '/ 100',
              valueColor: palette.accent,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Card(
          key: const Key('profile-pro-card'),
          color: controller.isProUnlocked
              ? palette.success.withValues(alpha: 0.08)
              : palette.primary.withValues(alpha: 0.07),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PalermoTokens.radiusPanel),
            side: BorderSide(
              color:
                  (controller.isProUnlocked ? palette.success : palette.primary)
                      .withValues(alpha: 0.35),
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 6,
            ),
            leading: Icon(
              controller.isProUnlocked
                  ? Icons.verified_rounded
                  : Icons.workspace_premium_rounded,
              color: controller.isProUnlocked
                  ? palette.success
                  : palette.primary,
            ),
            title: Text(
              strings.t(
                controller.isProUnlocked
                    ? 'proUnlockedBanner'
                    : 'proCardTitle',
              ),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            subtitle: Text(
              strings.t(
                controller.isProUnlocked
                    ? 'proUnlockedSubtitle'
                    : 'proCardSubtitle',
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            trailing: controller.isProUnlocked
                ? null
                : Icon(Icons.chevron_right_rounded, color: palette.primary),
            onTap: controller.isProUnlocked
                ? null
                : () => showProPaywallSheet(context),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              ListTile(
                key: const Key('harmonica-key-setting'),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 2,
                ),
                leading: const HarmonicaBrandIcon(size: 22),
                title: Text(strings.t('myHarmonica')),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.activePreset != null
                          ? '${controller.activePreset!.name} · ${strings.t('keyName', {'key': controller.harmonicaKey})}'
                          : strings.t('keyName', {
                              'key': controller.harmonicaKey,
                            }),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.chevron_right_rounded, color: palette.muted),
                  ],
                ),
                onTap: () => _chooseKey(context),
              ),
              const Divider(height: 1, indent: 18, endIndent: 18),
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 2,
                ),
                secondary: const Icon(Icons.vibration_rounded),
                title: Text(strings.t('haptics')),
                value: controller.hapticsEnabled,
                onChanged: (value) async {
                  await controller.setHapticsEnabled(value);
                  if (!context.mounted) return;
                  if (value) {
                    await AppHaptics.reedResonance(context);
                  }
                },
              ),
              const Divider(height: 1, indent: 18, endIndent: 18),
              SwitchListTile(
                key: const Key('profile-metronome-switch'),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 2,
                ),
                secondary: const Icon(Icons.timer_outlined),
                title: Text(strings.t('metronomeSetting')),
                subtitle: Text(strings.t('metronomeSettingSubtitle')),
                value: controller.metronomeEnabled,
                onChanged: (value) async {
                  await controller.setMetronomeEnabled(value);
                  if (!context.mounted) return;
                  await AppHaptics.selection(context);
                },
              ),
              const Divider(height: 1, indent: 18, endIndent: 18),
              SwitchListTile(
                key: const Key('profile-strict-octave-switch'),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 2,
                ),
                secondary: const Icon(Icons.tune_rounded),
                title: Text(strings.t('strictOctaveSetting')),
                subtitle: Text(strings.t('strictOctaveSubtitle')),
                value: controller.strictOctave,
                onChanged: (value) async {
                  await controller.setStrictOctave(value);
                  if (!context.mounted) return;
                  await AppHaptics.selection(context);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Column(
            children: [
              ListTile(
                key: const Key('appearance-language-setting'),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 2,
                ),
                leading: const Icon(Icons.palette_outlined),
                title: Text(strings.t('theme')),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: palette.muted,
                ),
                onTap: () => _showAppearanceLanguage(context),
              ),
              const Divider(height: 1, indent: 18, endIndent: 18),
              ListTile(
                key: const Key('accessibility-setting'),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 2,
                ),
                leading: const Icon(Icons.accessibility_new_rounded),
                title: Text(strings.t('accessibilityDisplay')),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: palette.muted,
                ),
                onTap: () => _showAccessibility(context),
              ),
              const Divider(height: 1, indent: 18, endIndent: 18),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 2,
                ),
                leading: const Icon(Icons.lock_outline_rounded),
                title: Text(strings.t('localDataPrivacy')),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: palette.muted,
                ),
                onTap: () {
                  unawaited(AppHaptics.selection(context));
                  Navigator.of(context).push(
                    AppPageRoute<void>(
                      reduceMotion: AppMotion.isReduced(context),
                      builder: (_) => const LocalDataScreen(),
                    ),
                  );
                },
              ),
              const Divider(height: 1, indent: 18, endIndent: 18),
              ListTile(
                key: const Key('legal-privacy-setting'),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 2,
                ),
                leading: const Icon(Icons.policy_outlined),
                title: Text(strings.t('legalPrivacyTermsTitle')),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: palette.muted,
                ),
                onTap: () {
                  unawaited(AppHaptics.selection(context));
                  unawaited(
                    showLegalDocumentScreen(
                      context,
                      initialTab: LegalDocumentType.privacyPolicy,
                    ),
                  );
                },
              ),
              const Divider(height: 1, indent: 18, endIndent: 18),
              ListTile(
                key: const Key('brand-spec-setting'),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 2,
                ),
                leading: const Icon(Icons.design_services_outlined),
                title: Text(strings.t('brandSpecTitle')),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: palette.muted,
                ),
                onTap: () => unawaited(showBrandSpecSheet(context)),
              ),
              const Divider(height: 1, indent: 18, endIndent: 18),
              ListTile(
                key: const Key('help-setting'),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 2,
                ),
                leading: const Icon(Icons.help_outline_rounded),
                title: Text(strings.t('help')),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: palette.muted,
                ),
                onTap: () {
                  unawaited(AppHaptics.selection(context));
                  unawaited(showHelpScreen(context));
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: Text(
            '${strings.t('appTitle')} ${controller.appVersionLabel}',
            key: const Key('profile-version-label'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: palette.muted,
              fontFamily: 'monospace',
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}
