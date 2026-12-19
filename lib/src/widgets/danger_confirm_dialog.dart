import 'package:flutter/material.dart';

import '../localization/app_strings.dart';
import '../theme/app_motion.dart';
import '../theme/palermo_tokens.dart';

/// Shows an irreversible danger confirmation dialog styled with the
/// Swiss Master v3.0 Crimson danger tokens (`#B91C1C` light, `#DC2626` dark)
/// and 12px panel radius.
Future<bool> showDangerConfirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  String? cancelLabel,
  Key? dialogKey,
  Key? confirmButtonKey,
  Key? cancelButtonKey,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    animationStyle: AppMotion.animationStyle(context),
    builder: (_) => DangerConfirmDialog(
      key: dialogKey,
      title: title,
      body: body,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      confirmButtonKey: confirmButtonKey,
      cancelButtonKey: cancelButtonKey,
    ),
  );
  return confirmed == true;
}

class DangerConfirmDialog extends StatelessWidget {
  const DangerConfirmDialog({
    required this.title,
    required this.body,
    required this.confirmLabel,
    this.cancelLabel,
    this.confirmButtonKey,
    this.cancelButtonKey,
    super.key,
  });

  final String title;
  final String body;
  final String confirmLabel;
  final String? cancelLabel;
  final Key? confirmButtonKey;
  final Key? cancelButtonKey;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final red = PalermoTokens.red(isDark);

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PalermoTokens.radiusPanel),
        side: BorderSide(color: red.border),
      ),
      title: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: red.mutedFill,
              borderRadius: BorderRadius.circular(PalermoTokens.radiusControl),
              border: Border.all(color: red.border),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.warning_amber_rounded,
              color: red.base,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(title)),
        ],
      ),
      content: Text(body),
      actions: [
        TextButton(
          key: cancelButtonKey,
          onPressed: () => Navigator.pop(context, false),
          child: Text(cancelLabel ?? context.strings.t('commonCancel')),
        ),
        FilledButton(
          key: confirmButtonKey,
          style: FilledButton.styleFrom(
            backgroundColor: red.base,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}
