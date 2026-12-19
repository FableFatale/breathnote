import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../localization/app_strings.dart';
import '../services/haptics.dart';
import '../services/score_file_picker.dart';
import '../services/share_service.dart';
import '../state/app_controller.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../widgets/danger_confirm_dialog.dart';
import '../widgets/shared_widgets.dart';
import 'legal_document_screen.dart';

class LocalDataScreen extends StatefulWidget {
  const LocalDataScreen({
    this.shareService = const ShareService(),
    this.filePickerService = const ScoreFilePickerService(),
    super.key,
  });

  final ShareService shareService;
  final ScoreFilePickerService filePickerService;

  @override
  State<LocalDataScreen> createState() => _LocalDataScreenState();
}

class _LocalDataScreenState extends State<LocalDataScreen> {
  bool _busy = false;

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _runGuarded(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _exportBackup() => _runGuarded(() async {
    final controller = AppScope.read(context);
    final strings = context.strings;
    final jsonText = controller.exportBackupJson();
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    final fileName = 'breathnote_backup_$y$m$d.json';

    final shareResult = await widget.shareService.shareJsonBackup(
      content: jsonText,
      fileName: fileName,
      subject: strings.t('backupShareSubject'),
    );
    if (!mounted) return;
    if (shareResult.isSuccess) {
      unawaited(AppHaptics.success(context));
      _showMessage(strings.t('backupExported'));
      return;
    }
    if (shareResult.isCancelled) {
      return;
    }

    await Clipboard.setData(ClipboardData(text: jsonText));
    if (!mounted) return;
    unawaited(AppHaptics.selection(context));
    final fallbackKey = shareResult.errorCode == ShareErrorCode.pluginMissing
        ? 'backupCopiedToClipboard'
        : 'backupShareErrorFallback';
    _showMessage(strings.t(fallbackKey));
  });

  Future<void> _importFromFile() => _runGuarded(() async {
    final strings = context.strings;
    final FilePickResult<String> pickResult;
    try {
      pickResult = await widget.filePickerService.pickJsonBackupFile();
    } on FormatException {
      if (!mounted) return;
      unawaited(AppHaptics.warning(context));
      _showMessage(strings.t('backupInvalidFormat'));
      return;
    }
    if (!mounted || pickResult.isCancelled) return;
    if (pickResult.isFailure) {
      unawaited(AppHaptics.warning(context));
      final message = pickResult.isFileTooLarge
          ? strings.t('backupFileTooLargeError')
          : switch (pickResult.errorCode) {
              FilePickErrorCode.filePickerActive => strings.t(
                'filePickerActiveError',
              ),
              FilePickErrorCode.filePickerUnavailable ||
              FilePickErrorCode.pluginMissing => strings.t(
                'backupFilePickerUnavailable',
              ),
              FilePickErrorCode.fileReadError || null => strings.t(
                'fileReadError',
              ),
            };
      _showMessage(message);
      return;
    }
    await _confirmAndImportBackup(pickResult.data!);
  });

  Future<void> _importFromPaste() => _runGuarded(() async {
    final pasted = await showDialog<String>(
      context: context,
      animationStyle: AppMotion.animationStyle(context),
      builder: (_) => const _PasteBackupDialog(),
    );
    if (pasted == null || pasted.isEmpty || !mounted) return;
    await _confirmAndImportBackup(pasted);
  });

  Future<void> _confirmAndImportBackup(String rawJson) async {
    final strings = context.strings;
    final BackupPreview preview;
    try {
      preview = AppController.parseBackupPreview(rawJson);
    } on FormatException catch (error) {
      final key = error.message == 'backupUnsupportedVersion'
          ? 'backupUnsupportedVersion'
          : 'backupInvalidFormat';
      _showMessage(strings.t(key));
      return;
    }

    final displayName = preview.displayName == AppController.defaultDisplayName
        ? strings.t('profileDefaultName')
        : preview.displayName;
    final summary = strings.t('backupPreviewSummary', {
      'name': displayName,
      'key': preview.harmonicaKey,
      'lessons': preview.completedLessonCount,
      'songs': preview.customSongCount,
      'minutes': preview.practiceMinutes,
    });

    final confirmed = await showDialog<bool>(
      context: context,
      animationStyle: AppMotion.animationStyle(context),
      builder: (dialogContext) => AlertDialog(
        key: const Key('import-backup-confirm-dialog'),
        title: Text(strings.t('backupConfirmTitle')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(summary, style: Theme.of(dialogContext).textTheme.titleSmall),
            const SizedBox(height: 10),
            Text(
              strings.t('backupConfirmWarning'),
              style: Theme.of(dialogContext).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.t('commonCancel')),
          ),
          FilledButton(
            key: const Key('confirm-import-backup'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.t('backupConfirmAction')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await AppScope.read(context).importBackupJson(rawJson);
    if (!mounted) return;
    await AppHaptics.success(context);
    if (!mounted) return;
    _showMessage(strings.t('backupImportSuccess'));
  }

  Future<void> _clearData() => _runGuarded(() async {
    final strings = context.strings;
    final confirmed = await showDangerConfirmDialog(
      context,
      dialogKey: const Key('clear-local-data-dialog'),
      confirmButtonKey: const Key('confirm-clear-local-data'),
      title: strings.t('clearLocalData'),
      body: strings.t('clearLocalDataBody'),
      confirmLabel: strings.t('confirmClear'),
    );
    if (!confirmed || !mounted) return;
    await AppScope.read(context).reset();
    if (!mounted) return;
    await AppHaptics.warning(context);
    if (!mounted) return;
    _showMessage(strings.t('localDataCleared'));
  });

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final palette = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dangerFamily = PalermoTokens.red(isDark);
    final strings = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(strings.t('localDataPrivacy'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.shield_outlined, color: palette.success, size: 34),
                  const SizedBox(height: 12),
                  Text(
                    strings.t('audioAnalyzedOnDevice'),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    strings.t('audioPrivacyDetail'),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const Key('local-data-privacy-policy-btn'),
                    onPressed: () {
                      unawaited(AppHaptics.selection(context));
                      unawaited(
                        showLegalDocumentScreen(
                          context,
                          initialTab: LegalDocumentType.privacyPolicy,
                        ),
                      );
                    },
                    icon: const Icon(Icons.policy_outlined, size: 18),
                    label: Text(strings.t('viewFullPrivacyTerms')),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          SectionLabel(strings.t('locallySavedContent')),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                _DataRow(
                  icon: Icons.calendar_today_rounded,
                  title: strings.t('practiceDates'),
                  value: strings.t('commonDays', {
                    'count': controller.practiceDates.length,
                  }),
                ),
                const Divider(height: 1),
                _DataRow(
                  icon: Icons.timer_outlined,
                  title: strings.t('practiceTime'),
                  value: strings.t('commonMinutes', {
                    'count': controller.practiceMinutes,
                  }),
                ),
                const Divider(height: 1),
                _DataRow(
                  icon: Icons.task_alt_rounded,
                  title: strings.t('courseProgress'),
                  value:
                      '${controller.completedLessons.length}/${AppController.totalLessonCount}',
                ),
                const Divider(height: 1),
                _DataRow(
                  icon: Icons.queue_music_rounded,
                  title: strings.t('customSongs'),
                  value: strings.t('commonSongs', {
                    'count': controller.customSongs.length,
                  }),
                ),
                const Divider(height: 1),
                _DataRow(
                  icon: Icons.leaderboard_rounded,
                  title: strings.t('localDataSongScores'),
                  value:
                      '${controller.songBestScores.length} / ${controller.songScoreHistory.length}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionLabel(strings.t('localBackupSection')),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    strings.t('localBackupDescription'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: palette.muted,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    key: const Key('export-backup-button'),
                    onPressed: _busy ? null : _exportBackup,
                    icon: const Icon(Icons.upload_file_rounded, size: 19),
                    label: Text(strings.t('exportBackupButton')),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        key: const Key('import-backup-file-button'),
                        onPressed: _busy ? null : _importFromFile,
                        icon: const Icon(Icons.folder_open_rounded, size: 18),
                        label: Text(strings.t('importBackupFileButton')),
                      ),
                      OutlinedButton.icon(
                        key: const Key('import-backup-paste-button'),
                        onPressed: _busy ? null : _importFromPaste,
                        icon: const Icon(Icons.content_paste_rounded, size: 18),
                        label: Text(strings.t('importBackupPasteButton')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('clear-local-data-button'),
              onPressed: _busy ? null : _clearData,
              style: OutlinedButton.styleFrom(
                foregroundColor: dangerFamily.base,
                backgroundColor: dangerFamily.mutedFill,
                side: BorderSide(color: dangerFamily.border),
              ),
              icon: Icon(
                Icons.delete_outline_rounded,
                color: dangerFamily.base,
              ),
              label: Text(
                strings.t('clearAllLocalData'),
                style: TextStyle(
                  color: dangerFamily.base,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  const _DataRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: Text(
        value,
        style: TextStyle(
          color: context.colors.primary,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _PasteBackupDialog extends StatefulWidget {
  const _PasteBackupDialog();

  @override
  State<_PasteBackupDialog> createState() => _PasteBackupDialogState();
}

class _PasteBackupDialogState extends State<_PasteBackupDialog> {
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;
    final canSubmit = _textController.text.trim().isNotEmpty;
    return AlertDialog(
      title: Text(strings.t('backupPasteTitle')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            key: const Key('import-backup-text-field'),
            controller: _textController,
            autofocus: true,
            maxLines: 6,
            minLines: 4,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: strings.t('backupPasteHint'),
              border: const OutlineInputBorder(),
            ),
          ),
          if (!canSubmit) ...[
            const SizedBox(height: 8),
            Text(
              strings.t('backupPasteEmptyHint'),
              key: const Key('import-backup-empty-hint'),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: palette.muted),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.t('commonCancel')),
        ),
        FilledButton(
          key: const Key('import-backup-parse-button'),
          onPressed: canSubmit
              ? () => Navigator.pop(context, _textController.text.trim())
              : null,
          child: Text(strings.t('backupParseAction')),
        ),
      ],
    );
  }
}
