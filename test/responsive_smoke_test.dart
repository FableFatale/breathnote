import 'package:breathnote/src/app.dart';
import 'package:breathnote/src/state/app_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const preferencesChannel = MethodChannel('app.breathnote/preferences');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(preferencesChannel, (call) async {
          return switch (call.method) {
            'getAll' => <String, Object?>{},
            'setValue' => null,
            'clear' => null,
            _ => null,
          };
        });
  });

  testWidgets('main tabs adapt to compact screens and large text', (
    tester,
  ) async {
    final errors = <String>[];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      errors.add(details.exceptionAsString());
    };

    final controller = AppController()..textScale = 1.2;
    addTearDown(controller.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(280, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    await tester.pumpWidget(BreathnoteApp(controller: controller));
    await tester.pumpAndSettle();

    // First-launch harmonica registration fits compact screen & large text
    final skipFinder = find.byKey(const Key('registration-skip'));
    expect(skipFinder, findsOneWidget);
    await tester.tap(skipFinder);
    await tester.pumpAndSettle();

    for (final tab in ['学习', '曲谱', '调音', '我的']) {
      final finder = find.text(tab);
      if (finder.evaluate().isEmpty) continue;
      await tester.tap(finder.first, warnIfMissed: false);
      await tester.pumpAndSettle();
      final scrollables = find.byType(Scrollable);
      for (var index = 0; index < scrollables.evaluate().length; index++) {
        await tester.drag(
          scrollables.at(index),
          const Offset(0, -240),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
      }
    }

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    tester.view.resetDevicePixelRatio();
    tester.view.resetPhysicalSize();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    FlutterError.onError = previousOnError;

    final overflows = errors
        .where((error) => error.toLowerCase().contains('overflowed'))
        .toList();
    expect(overflows, isEmpty, reason: overflows.join('\n\n'));
  });

  testWidgets(
    'settings bottom sheets scroll without overflow at 280x640 and 1.5x text scale',
    (tester) async {
      final errors = <String>[];
      final previousOnError = FlutterError.onError;
      FlutterError.onError = (details) {
        errors.add(details.exceptionAsString());
      };

      final controller = AppController()..hasRegisteredHarmonica = true;
      addTearDown(controller.dispose);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(280, 640);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      try {
        await tester.pumpWidget(BreathnoteApp(controller: controller));
        await tester.pumpAndSettle();

        // Skip first-launch harmonica registration if shown
        final skipFinder = find.byKey(const Key('registration-skip'));
        if (skipFinder.evaluate().isNotEmpty) {
          await tester.tap(skipFinder);
          await tester.pumpAndSettle();
        }

        // 1. Open Profile -> Appearance & Language settings sheet
        await tester.tap(find.text('我的').first, warnIfMissed: false);
        await tester.pumpAndSettle();

        final appearanceTile = find.byKey(
          const Key('appearance-language-setting'),
        );
        await tester.dragUntilVisible(
          appearanceTile,
          find.byType(ListView).first,
          const Offset(0, -180),
        );
        await tester.pumpAndSettle();
        await tester.tap(appearanceTile);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('language-selector')), findsOneWidget);
        final profileSheetScrollable = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(SingleChildScrollView),
        );
        expect(profileSheetScrollable, findsOneWidget);
        await tester.drag(profileSheetScrollable, const Offset(0, -120));
        await tester.pumpAndSettle();

        // Close Profile sheet
        Navigator.of(
          tester.element(find.byKey(const Key('language-selector'))),
        ).pop();
        await tester.pumpAndSettle();

        // 2. Open Tuner -> Tuner settings sheet
        await tester.tap(find.text('调音').first, warnIfMissed: false);
        await tester.pumpAndSettle();

        final tunerSettingsBtn = find.byIcon(Icons.tune_rounded);
        expect(tunerSettingsBtn, findsOneWidget);
        await tester.tap(tunerSettingsBtn);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('tuner-help-setting')), findsOneWidget);
        final tunerSheetScrollable = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(SingleChildScrollView),
        );
        expect(tunerSheetScrollable, findsOneWidget);
        await tester.drag(tunerSheetScrollable, const Offset(0, -120));
        await tester.pumpAndSettle();

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      } finally {
        tester.view.resetDevicePixelRatio();
        tester.view.resetPhysicalSize();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
        FlutterError.onError = previousOnError;
      }

      final overflows = errors
          .where((error) => error.toLowerCase().contains('overflowed'))
          .toList();
      expect(overflows, isEmpty, reason: overflows.join('\n\n'));
    },
  );
}
