import 'package:flutter/material.dart';

import '../localization/app_strings.dart';
import '../services/pitch_service.dart';
import '../theme/app_motion.dart';
import '../theme/palermo_tokens.dart';

/// Shows an on-device privacy & headphone latency explanation before triggering
/// the OS microphone prompt whenever permission is not yet granted.
///
/// Returns `null` if the user cancels (or the widget unmounts), or the OS
/// [MicrophonePermission] outcome once confirmed or already granted.
Future<MicrophonePermission?> requestMicrophonePermissionWithGuide(
  BuildContext context,
  PitchService pitchService,
) async {
  final alreadyGranted = await pitchService.checkPermissionGranted();
  if (!context.mounted) return null;

  if (alreadyGranted == false) {
    final proceed = await _showPrePermissionDialog(context);
    if (proceed != true || !context.mounted) return null;
  }

  return pitchService.requestPermission();
}

Future<bool?> _showPrePermissionDialog(BuildContext context) {
  final strings = context.strings;
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final blueFamily = PalermoTokens.blue(isDark);

  return showDialog<bool>(
    context: context,
    animationStyle: AppMotion.animationStyle(context),
    builder: (dialogContext) => AlertDialog(
      key: const Key('mic-pre-permission-dialog'),
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: blueFamily.mutedFill,
              shape: BoxShape.circle,
              border: Border.all(color: blueFamily.border),
            ),
            child: Icon(
              Icons.mic_rounded,
              color: blueFamily.base,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(strings.t('micPrePermTitle'))),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.t('micPrePermIntro'),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            _PermissionBulletRow(
              icon: Icons.shield_outlined,
              iconColor: blueFamily.base,
              text: strings.t('micPrePermPrivacy'),
            ),
            const SizedBox(height: 10),
            _PermissionBulletRow(
              icon: Icons.headphones_rounded,
              iconColor: blueFamily.base,
              text: strings.t('micPrePermHeadphones'),
            ),
            const SizedBox(height: 10),
            _PermissionBulletRow(
              icon: Icons.graphic_eq_rounded,
              iconColor: blueFamily.base,
              text: strings.t('micPrePermUsage'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('mic-pre-permission-cancel'),
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(strings.t('micPrePermLater')),
        ),
        FilledButton(
          key: const Key('mic-pre-permission-continue'),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(strings.t('micPrePermContinue')),
        ),
      ],
    ),
  );
}

class _PermissionBulletRow extends StatelessWidget {
  const _PermissionBulletRow({
    required this.icon,
    required this.iconColor,
    required this.text,
  });

  final IconData icon;
  final Color iconColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
