import 'dart:async';
import 'dart:convert';

import 'package:breathnote/src/localization/app_strings.dart';
import 'package:breathnote/src/screens/local_data_screen.dart';
import 'package:breathnote/src/screens/songs_screen.dart';
import 'package:breathnote/src/services/purchase_service.dart';
import 'package:breathnote/src/services/score_file_picker.dart';
import 'package:breathnote/src/services/share_service.dart';
import 'package:breathnote/src/state/app_controller.dart';
import 'package:breathnote/src/theme/app_theme.dart';
import 'package:breathnote/src/widgets/custom_song_import_sheet.dart';
import 'package:breathnote/src/widgets/danger_confirm_dialog.dart';
import 'package:breathnote/src/widgets/pro_paywall_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ScoreFilePickerService typed results', () {
    const channel = MethodChannel('app.breathnote/file_picker');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    tearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
    });

    test('returns cancelled when native picker returns null', () async {
      messenger.setMockMethodCallHandler(channel, (call) async => null);
      const service = ScoreFilePickerService();

      final scoreResult = await service.pickScoreFile();
      expect(scoreResult.isCancelled, isTrue);
      expect(scoreResult.data, isNull);
      expect(scoreResult.errorCode, isNull);

      final jsonResult = await service.pickJsonBackupFile();
      expect(jsonResult.isCancelled, isTrue);
      expect(jsonResult.data, isNull);
    });

    test('returns typed failures for native error codes and 2MB limit', () async {
      const service = ScoreFilePickerService();

      messenger.setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(
          code: 'file_picker_active',
          message: 'A file picker request is already active.',
        );
      });
      final active = await service.pickScoreFile();
      expect(active.isFailure, isTrue);
      expect(active.errorCode, FilePickErrorCode.filePickerActive);
      expect(active.errorCode!.wireCode, 'file_picker_active');

      messenger.setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(
          code: 'file_picker_unavailable',
          message: 'No file manager found.',
        );
      });
      final unavailable = await service.pickJsonBackupFile();
      expect(unavailable.isFailure, isTrue);
      expect(unavailable.errorCode, FilePickErrorCode.filePickerUnavailable);
      expect(unavailable.errorCode!.wireCode, 'file_picker_unavailable');

      messenger.setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(
          code: 'file_read_error',
          message: 'File exceeds 2MB limit.',
        );
      });
      final tooLarge = await service.pickScoreFile();
      expect(tooLarge.isFailure, isTrue);
      expect(tooLarge.errorCode, FilePickErrorCode.fileReadError);
      expect(tooLarge.isFileTooLarge, isTrue);

      messenger.setMockMethodCallHandler(channel, null);
      final missing = await service.pickScoreFile();
      expect(missing.isFailure, isTrue);
      expect(missing.errorCode, FilePickErrorCode.pluginMissing);
      expect(missing.errorCode!.wireCode, 'plugin_missing');
    });

    test('returns success for valid score and json backup files', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'pickScoreFile') {
          return <String, Object?>{
            'name': 'demo.mid',
            'bytes': Uint8List.fromList([0x4D, 0x54, 0x68, 0x64]),
          };
        }
        return <String, Object?>{
          'name': 'backup.json',
          'bytes': Uint8List.fromList(utf8.encode('{"schema":"breathnote.backup"}')),
        };
      });
      const service = ScoreFilePickerService();

      final scoreResult = await service.pickScoreFile();
      expect(scoreResult.isSuccess, isTrue);
      expect(scoreResult.data?.name, 'demo.mid');
      expect(scoreResult.data?.isMidi, isTrue);

      final jsonResult = await service.pickJsonBackupFile();
      expect(jsonResult.isSuccess, isTrue);
      expect(jsonResult.data, contains('breathnote.backup'));
    });
  });

  group('ShareService typed results', () {
    const channel = MethodChannel('app.breathnote/share');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    tearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
    });

    test('distinguishes success, cancelled, invalid payload, and failures', () async {
      const service = ShareService();

      final emptyImg = await service.sharePngImage(
        bytes: Uint8List(0),
        fileName: 'a.png',
      );
      expect(emptyImg.isFailure, isTrue);
      expect(emptyImg.errorCode, ShareErrorCode.invalidPayload);

      final emptyJson = await service.shareJsonBackup(
        content: '',
        fileName: 'b.json',
      );
      expect(emptyJson.isFailure, isTrue);
      expect(emptyJson.errorCode, ShareErrorCode.invalidPayload);

      messenger.setMockMethodCallHandler(channel, (call) async => true);
      final ok = await service.shareJsonBackup(
        content: '{}',
        fileName: 'b.json',
      );
      expect(ok.isSuccess, isTrue);

      messenger.setMockMethodCallHandler(channel, (call) async => false);
      final cancelled = await service.sharePngImage(
        bytes: Uint8List.fromList([1, 2, 3]),
        fileName: 'a.png',
      );
      expect(cancelled.isCancelled, isTrue);

      messenger.setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: 'share_error', message: 'Disk full');
      });
      final shareErr = await service.shareJsonBackup(
        content: '{}',
        fileName: 'b.json',
      );
      expect(shareErr.isFailure, isTrue);
      expect(shareErr.errorCode, ShareErrorCode.shareError);
      expect(shareErr.message, 'Disk full');

      messenger.setMockMethodCallHandler(channel, null);
      final missing = await service.shareJsonBackup(
        content: '{}',
        fileName: 'b.json',
      );
      expect(missing.isFailure, isTrue);
      expect(missing.errorCode, ShareErrorCode.pluginMissing);
    });
  });

  group('PurchaseService.isBillingAvailable', () {
    const channel = MethodChannel('app.breathnote/billing');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    tearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
    });

    test('returns true/false from channel and false on missing plugin', () async {
      const service = PurchaseService();

      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'isBillingAvailable') return true;
        return null;
      });
      expect(await service.isBillingAvailable(), isTrue);

      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'isBillingAvailable') return false;
        return null;
      });
      expect(await service.isBillingAvailable(), isFalse);

      messenger.setMockMethodCallHandler(channel, null);
      expect(await service.isBillingAvailable(), isFalse);
    });
  });

  group('CustomSongImportSheet typed file picker feedback', () {
    testWidgets(
      'displays localized error banner for 2MB limit and unavailable picker, stays quiet on cancel',
      (tester) async {
        final controller = AppController()..languageCode = 'en';
        addTearDown(controller.dispose);

        final fakePicker = _StubFilePickerService();

        await tester.pumpWidget(
          AppScope(
            controller: controller,
            child: MaterialApp(
              theme: AppTheme.light(highContrast: false, reduceMotion: true),
              home: Scaffold(
                body: CustomSongImportSheet(
                  appController: controller,
                  filePicker: fakePicker,
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('MIDI / MusicXML'));
        await tester.pumpAndSettle();

        // 1. User cancels -> no error banner
        fakePicker.nextScoreResult = const FilePickResult.cancelled();
        await tester.tap(find.byKey(const Key('import-pick-file-btn')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('import-file-error')), findsNothing);

        // 2. 2MB limit error -> localized error banner
        fakePicker.nextScoreResult = const FilePickResult.failure(
          FilePickErrorCode.fileReadError,
          message: 'File exceeds 2MB limit.',
        );
        await tester.tap(find.byKey(const Key('import-pick-file-btn')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('import-file-error')), findsOneWidget);
        expect(
          find.text(AppStrings('en').t('fileTooLargeError')),
          findsOneWidget,
        );

        // 3. Picker unavailable -> localized recovery banner
        fakePicker.nextScoreResult = const FilePickResult.failure(
          FilePickErrorCode.filePickerUnavailable,
        );
        await tester.tap(find.byKey(const Key('import-pick-file-btn')));
        await tester.pumpAndSettle();
        expect(
          find.text(AppStrings('en').t('filePickerUnavailableError')),
          findsOneWidget,
        );
      },
    );
  });

  group('ProPaywallSheet billing capability gating', () {
    testWidgets(
      'hides 48h badge, disables buy/restore buttons, and shows unavailable banner when billing is unavailable',
      (tester) async {
        final controller = AppController(
          purchaseService: const _StubPurchaseService(available: false),
        )
          ..languageCode = 'en'
          ..firstInstallAt = DateTime.now().subtract(const Duration(hours: 2));
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          AppScope(
            controller: controller,
            child: MaterialApp(
              theme: AppTheme.light(highContrast: false, reduceMotion: true),
              home: Builder(
                builder: (context) => Scaffold(
                  body: Center(
                    child: FilledButton(
                      onPressed: () => showProPaywallSheet(context),
                      child: const Text('Open Paywall'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Paywall'));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('paywall-offer-badge')), findsNothing);
        expect(find.textContaining('48h New-Player Offer'), findsNothing);
        expect(
          find.byKey(const Key('paywall-unavailable-badge')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('paywall-unavailable-banner')),
          findsOneWidget,
        );
        expect(
          find.text(AppStrings('en').t('proBillingUnavailableNotice')),
          findsOneWidget,
        );

        final buyButton = tester.widget<FilledButton>(
          find.byKey(const Key('paywall-buy-pro')),
        );
        final restoreButton = tester.widget<TextButton>(
          find.byKey(const Key('paywall-restore')),
        );
        expect(buyButton.onPressed, isNull);
        expect(restoreButton.onPressed, isNull);
      },
    );
  });

  group('LocalDataScreen busy guard, typed picker errors, danger dialog, and paste validation', () {
    testWidgets(
      'surfaces typed file-picker errors, stays quiet on cancel, and prevents empty paste submission',
      (tester) async {
        final controller = AppController()..languageCode = 'en';
        addTearDown(controller.dispose);

        final fakePicker = _StubFilePickerService();

        await tester.pumpWidget(
          AppScope(
            controller: controller,
            child: MaterialApp(
              theme: AppTheme.light(highContrast: false, reduceMotion: true),
              home: LocalDataScreen(filePickerService: fakePicker),
            ),
          ),
        );

        // 1. Cancel file picker -> no snackbar
        fakePicker.nextJsonResult = const FilePickResult.cancelled();
        await tester.scrollUntilVisible(
          find.byKey(const Key('import-backup-file-button')),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(
          find.byKey(const Key('import-backup-file-button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('import-backup-file-button')));
        await tester.pumpAndSettle();
        expect(find.byType(SnackBar), findsNothing);

        // 2. 2MB limit -> localized snackbar
        fakePicker.nextJsonResult = const FilePickResult.failure(
          FilePickErrorCode.fileReadError,
          message: 'File exceeds 2MB limit.',
        );
        await tester.tap(find.byKey(const Key('import-backup-file-button')));
        await tester.pumpAndSettle();
        expect(
          find.text(AppStrings('en').t('backupFileTooLargeError')),
          findsOneWidget,
        );
        ScaffoldMessenger.of(
          tester.element(find.byType(LocalDataScreen)),
        ).clearSnackBars();
        await tester.pumpAndSettle();

        // 3. Picker unavailable -> localized snackbar
        fakePicker.nextJsonResult = const FilePickResult.failure(
          FilePickErrorCode.filePickerUnavailable,
        );
        await tester.tap(find.byKey(const Key('import-backup-file-button')));
        await tester.pumpAndSettle();
        expect(
          find.text(AppStrings('en').t('backupFilePickerUnavailable')),
          findsOneWidget,
        );
        ScaffoldMessenger.of(
          tester.element(find.byType(LocalDataScreen)),
        ).clearSnackBars();
        await tester.pumpAndSettle();

        // 4. _PasteBackupDialog disables parse button when empty or whitespace-only
        await tester.tap(find.byKey(const Key('import-backup-paste-button')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('import-backup-empty-hint')), findsOneWidget);
        var parseBtn = tester.widget<FilledButton>(
          find.byKey(const Key('import-backup-parse-button')),
        );
        expect(parseBtn.onPressed, isNull);

        await tester.enterText(
          find.byKey(const Key('import-backup-text-field')),
          '   \n\t  ',
        );
        await tester.pump();
        expect(find.byKey(const Key('import-backup-empty-hint')), findsOneWidget);
        parseBtn = tester.widget<FilledButton>(
          find.byKey(const Key('import-backup-parse-button')),
        );
        expect(parseBtn.onPressed, isNull);

        await tester.enterText(
          find.byKey(const Key('import-backup-text-field')),
          '{"schema":"breathnote.backup"}',
        );
        await tester.pump();
        expect(find.byKey(const Key('import-backup-empty-hint')), findsNothing);
        parseBtn = tester.widget<FilledButton>(
          find.byKey(const Key('import-backup-parse-button')),
        );
        expect(parseBtn.onPressed, isNotNull);
      },
    );

    testWidgets(
      'blocks duplicate async taps under _busy guard and styles clear-data trigger and dialog with Crimson danger tokens',
      (tester) async {
        final controller = AppController()..languageCode = 'en';
        addTearDown(controller.dispose);

        final completer = Completer<ShareResult>();
        var shareCalls = 0;
        final slowShare = _SlowShareService(
          onShare: () {
            shareCalls++;
            return completer.future;
          },
        );

        await tester.pumpWidget(
          AppScope(
            controller: controller,
            child: MaterialApp(
              theme: AppTheme.light(highContrast: false, reduceMotion: true),
              home: LocalDataScreen(shareService: slowShare),
            ),
          ),
        );

        await tester.scrollUntilVisible(
          find.byKey(const Key('export-backup-button')),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(const Key('export-backup-button')));
        await tester.pump();

        // While in flight, buttons are disabled and duplicate taps do nothing.
        expect(shareCalls, 1);
        final exportBtnWhileBusy = tester.widget<FilledButton>(
          find.byKey(const Key('export-backup-button')),
        );
        expect(exportBtnWhileBusy.onPressed, isNull);

        await tester.tap(
          find.byKey(const Key('export-backup-button')),
          warnIfMissed: false,
        );
        await tester.pump();
        expect(shareCalls, 1);

        completer.complete(const ShareResult.success());
        await tester.pumpAndSettle();
        ScaffoldMessenger.of(
          tester.element(find.byType(LocalDataScreen)),
        ).clearSnackBars();
        await tester.pumpAndSettle();

        // Clear-data trigger uses Light Crimson (#B91C1C)
        await tester.scrollUntilVisible(
          find.byKey(const Key('clear-local-data-button')),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(
          find.byKey(const Key('clear-local-data-button')),
        );
        await tester.pumpAndSettle();
        final clearTrigger = tester.widget<OutlinedButton>(
          find.byKey(const Key('clear-local-data-button')),
        );
        expect(
          clearTrigger.style?.foregroundColor?.resolve({}),
          PalermoTokens.redLight.base,
        );

        // Opening clear-data dialog shows DangerConfirmDialog with Crimson confirm button & 12px radius
        await tester.tap(find.byKey(const Key('clear-local-data-button')));
        await tester.pumpAndSettle();

        expect(find.byType(DangerConfirmDialog), findsOneWidget);
        final alertDialog = tester.widget<AlertDialog>(
          find.byType(AlertDialog),
        );
        final shape = alertDialog.shape! as RoundedRectangleBorder;
        expect(
          shape.borderRadius,
          BorderRadius.circular(PalermoTokens.radiusPanel),
        );

        final confirmBtn = tester.widget<FilledButton>(
          find.byKey(const Key('confirm-clear-local-data')),
        );
        expect(
          confirmBtn.style?.backgroundColor?.resolve({}),
          const Color(0xFFB91C1C),
        );
      },
    );
  });

  group('DangerConfirmDialog dark mode and SongsScreen delete dialog', () {
    testWidgets(
      'DangerConfirmDialog uses #DC2626 in dark mode and SongsScreen adopts it for deletion',
      (tester) async {
        final controller = AppController()
          ..languageCode = 'en'
          ..isProUnlocked = true
          ..hasRegisteredHarmonica = true
          ..reduceMotion = true;
        addTearDown(controller.dispose);
        await tester.runAsync(
          () => controller.addCustomSong(
            title: 'Test Melody',
            notation: '4↑ 5↑',
          ),
        );

        await tester.pumpWidget(
          AppScope(
            controller: controller,
            child: MaterialApp(
              theme: AppTheme.dark(highContrast: false, reduceMotion: true),
              home: const Scaffold(body: SongsScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Open custom song delete dialog
        final deleteIcon = find.byIcon(Icons.delete_outline_rounded);
        await tester.scrollUntilVisible(
          deleteIcon,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(deleteIcon.first);
        await tester.pumpAndSettle();

        expect(find.byType(DangerConfirmDialog), findsOneWidget);
        final confirmBtn = tester.widget<FilledButton>(
          find.byKey(const Key('confirm-delete-custom-song')),
        );
        expect(
          confirmBtn.style?.backgroundColor?.resolve({}),
          const Color(0xFFDC2626),
        );

        await tester.tap(find.byKey(const Key('confirm-delete-custom-song')));
        await tester.pumpAndSettle();
        expect(controller.customSongs, isEmpty);
      },
    );
  });

  group('Localization parity for new keys', () {
    test('all new keys resolve to non-key localized strings in zh, en, and ja', () {
      const newKeys = [
        'proBillingUnavailableBadge',
        'proBillingUnavailableNotice',
        'proBuyUnavailableBtn',
        'filePickerActiveError',
        'filePickerUnavailableError',
        'fileTooLargeError',
        'fileReadError',
        'backupFileTooLargeError',
        'backupShareErrorFallback',
        'backupPasteEmptyHint',
      ];
      for (final lang in ['zh', 'en', 'ja']) {
        final strings = AppStrings(lang);
        for (final key in newKeys) {
          final value = strings.t(key);
          expect(
            value,
            isNot(equals(key)),
            reason: 'Missing key "$key" in locale "$lang"',
          );
          expect(value.trim(), isNotEmpty);
        }
      }
    });
  });
}

class _StubFilePickerService extends ScoreFilePickerService {
  FilePickResult<PickedScoreFile> nextScoreResult =
      const FilePickResult.cancelled();
  FilePickResult<String> nextJsonResult = const FilePickResult.cancelled();

  @override
  Future<FilePickResult<PickedScoreFile>> pickScoreFile() async =>
      nextScoreResult;

  @override
  Future<FilePickResult<String>> pickJsonBackupFile() async => nextJsonResult;
}

class _StubPurchaseService extends PurchaseService {
  const _StubPurchaseService({required this.available});

  final bool available;

  @override
  Future<bool> isBillingAvailable() async => available;
}

class _SlowShareService extends ShareService {
  const _SlowShareService({required this.onShare});

  final Future<ShareResult> Function() onShare;

  @override
  Future<ShareResult> shareJsonBackup({
    required String content,
    required String fileName,
    String? subject,
  }) => onShare();
}
