import 'dart:io';

import 'package:breathnote/src/localization/app_strings.dart';
import 'package:breathnote/src/models/practice_note.dart';
import 'package:breathnote/src/models/song.dart';
import 'package:breathnote/src/models/song_score.dart';
import 'package:breathnote/src/screens/breath_lesson_screen.dart';
import 'package:breathnote/src/screens/lesson_detail_screen.dart';
import 'package:breathnote/src/screens/song_practice_screen.dart';
import 'package:breathnote/src/state/app_controller.dart';
import 'package:breathnote/src/theme/app_theme.dart';
import 'package:breathnote/src/widgets/pro_paywall_sheet.dart';
import 'package:breathnote/src/widgets/song_score_report.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _placeholderPattern = RegExp(r'\{([a-zA-Z0-9_]+)\}');
final _cjkPattern = RegExp(r'[\u4e00-\u9fff]');

String _stripDartComments(String source) {
  final withoutBlock = source.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '');
  return withoutBlock
      .split('\n')
      .map((line) {
        final commentIndex = line.indexOf('//');
        return commentIndex >= 0 ? line.substring(0, commentIndex) : line;
      })
      .join('\n');
}

List<File> _dartFilesUnder(String rootPath) {
  final dir = Directory(rootPath);
  return dir
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));
}

Widget _wrapForLocale(AppController controller, Widget child) {
  return AppScope(
    controller: controller,
    child: MaterialApp(
      theme: AppTheme.light(highContrast: false, reduceMotion: true),
      home: child,
    ),
  );
}

void main() {
  group('AppStrings static localization guards', () {
    test('zh, en, and ja have identical key sets and matching emptiness', () {
      final zhKeys = AppStrings.keysForLocale('zh');
      final enKeys = AppStrings.keysForLocale('en');
      final jaKeys = AppStrings.keysForLocale('ja');

      expect(zhKeys, isNotEmpty);
      expect(
        enKeys.difference(zhKeys),
        isEmpty,
        reason: 'en has extra keys not in zh',
      );
      expect(
        zhKeys.difference(enKeys),
        isEmpty,
        reason: 'en is missing keys from zh',
      );
      expect(
        jaKeys.difference(zhKeys),
        isEmpty,
        reason: 'ja has extra keys not in zh',
      );
      expect(
        zhKeys.difference(jaKeys),
        isEmpty,
        reason: 'ja is missing keys from zh',
      );

      for (final key in zhKeys) {
        final zhVal = AppStrings.rawValue('zh', key)!;
        final enVal = AppStrings.rawValue('en', key)!;
        final jaVal = AppStrings.rawValue('ja', key)!;
        expect(
          enVal.isEmpty,
          zhVal.isEmpty,
          reason: 'Emptiness mismatch for en["$key"]',
        );
        expect(
          jaVal.isEmpty,
          zhVal.isEmpty,
          reason: 'Emptiness mismatch for ja["$key"]',
        );
      }
    });

    test('placeholders match across zh, en, and ja for every key', () {
      final zhKeys = AppStrings.keysForLocale('zh');
      for (final key in zhKeys) {
        final zhPlaceholders = _placeholderPattern
            .allMatches(AppStrings.rawValue('zh', key)!)
            .map((m) => m.group(1)!)
            .toSet();
        for (final locale in ['en', 'ja']) {
          final localePlaceholders = _placeholderPattern
              .allMatches(AppStrings.rawValue(locale, key)!)
              .map((m) => m.group(1)!)
              .toSet();
          expect(
            localePlaceholders,
            zhPlaceholders,
            reason:
                'Placeholder mismatch for $locale["$key"]: expected $zhPlaceholders, got $localePlaceholders',
          );
        }
      }
    });

    test('every static .t(...) key in lib/ resolves in zh, en, and ja', () {
      final directCallPattern = RegExp(
        r'''\.t\(\s*['"]([A-Za-z0-9_]+)['"]''',
        multiLine: true,
      );
      final ternaryCallPattern = RegExp(
        r'''\.t\(\s*[^?]+\?\s*['"]([A-Za-z0-9_]+)['"]\s*:\s*['"]([A-Za-z0-9_]+)['"]''',
        multiLine: true,
      );

      final missing = <String>[];
      for (final file in _dartFilesUnder('lib')) {
        final content = _stripDartComments(file.readAsStringSync());
        final keys = <String>{};
        for (final match in directCallPattern.allMatches(content)) {
          keys.add(match.group(1)!);
        }
        for (final match in ternaryCallPattern.allMatches(content)) {
          keys.add(match.group(1)!);
          keys.add(match.group(2)!);
        }
        for (final key in keys) {
          for (final locale in AppStrings.supportedLocales) {
            if (AppStrings.rawValue(locale, key) == null) {
              missing.add('${file.path}: missing $locale["$key"]');
            }
          }
        }
      }

      expect(missing, isEmpty, reason: missing.join('\n'));
    });

    test('paywall pricing currencies and appTitle match each locale', () {
      expect(AppStrings.rawValue('zh', 'appTitle'), '初鸣');
      expect(AppStrings.rawValue('en', 'appTitle'), 'Breathnote');
      expect(_cjkPattern.hasMatch(AppStrings.rawValue('en', 'appTitle')!), isFalse);
      expect(AppStrings.rawValue('ja', 'appTitle'), '初鳴');
      expect(AppStrings.rawValue('ja', 'appTitle'), isNot('初鸣'));

      // zh uses CNY ¥68 / ¥28
      expect(AppStrings.rawValue('zh', 'proStandardPrice'), '¥68');
      expect(AppStrings.rawValue('zh', 'proBuyStandardBtn'), contains('¥68'));

      // en uses USD $9.99 / $4.99 and never ¥68
      expect(AppStrings.rawValue('en', 'proStandardPrice'), '\$9.99');
      expect(
        AppStrings.rawValue('en', 'proBuyStandardBtn'),
        'Unlock Lifetime · \$9.99',
      );
      for (final key in AppStrings.keysForLocale('en')) {
        if (key.startsWith('pro')) {
          final value = AppStrings.rawValue('en', key)!;
          expect(value, isNot(contains('¥68')), reason: 'en["$key"] leaked ¥68');
          expect(value, isNot(contains('¥')), reason: 'en["$key"] leaked ¥');
        }
      }

      // ja uses JPY ¥1,200 / ¥580 and never ¥68 or $
      expect(AppStrings.rawValue('ja', 'proStandardPrice'), '¥1,200');
      expect(
        AppStrings.rawValue('ja', 'proBuyStandardBtn'),
        '¥1,200 で永久アンロック',
      );
      for (final key in AppStrings.keysForLocale('ja')) {
        if (key.startsWith('pro')) {
          final value = AppStrings.rawValue('ja', key)!;
          expect(value, isNot(contains('¥68')), reason: 'ja["$key"] leaked ¥68');
          expect(value, isNot(contains('\$')), reason: 'ja["$key"] leaked \$');
        }
      }
    });

    test('no unapproved CJK UI literals appear outside app_strings.dart', () {
      final violations = <String>[];

      for (final file in _dartFilesUnder('lib')) {
        final normalizedPath = file.path.replaceAll('\\', '/');
        if (normalizedPath.endsWith('lib/src/localization/app_strings.dart')) {
          continue;
        }
        // harmonica_layout.dart holds intentional trilingual (en/ja/zh) hole
        // guide descriptions keyed by language code.
        if (normalizedPath.endsWith('lib/src/models/harmonica_layout.dart')) {
          continue;
        }

        final lines = file.readAsLinesSync();
        var inBlockComment = false;
        for (var i = 0; i < lines.length; i++) {
          var line = lines[i];
          if (inBlockComment) {
            final endIdx = line.indexOf('*/');
            if (endIdx < 0) continue;
            line = line.substring(endIdx + 2);
            inBlockComment = false;
          }
          final startBlock = line.indexOf('/*');
          if (startBlock >= 0) {
            final endBlock = line.indexOf('*/', startBlock + 2);
            if (endBlock >= 0) {
              line =
                  line.substring(0, startBlock) + line.substring(endBlock + 2);
            } else {
              line = line.substring(0, startBlock);
              inBlockComment = true;
            }
          }
          final commentIdx = line.indexOf('//');
          final code = commentIdx >= 0 ? line.substring(0, commentIdx) : line;

          if (!_cjkPattern.hasMatch(code)) continue;

          // Built-in Song.title fallback values in song.dart are resolved via
          // AppStrings.songTitle(song.id, song.title).
          if (normalizedPath.endsWith('lib/src/models/song.dart') &&
              RegExp(r"^\s*title:\s*'[^']+',\s*$").hasMatch(code)) {
            continue;
          }

          violations.add('$normalizedPath:${i + 1}: ${lines[i].trim()}');
        }
      }

      expect(
        violations,
        isEmpty,
        reason: 'Found unapproved CJK literals:\n${violations.join('\n')}',
      );
    });
  });

  group('Localized UI & domain behavior', () {
    testWidgets(
      'Lesson 2 renders localized breath-complete-btn in zh, en, and ja',
      (tester) async {
        for (final entry in {
          'zh': '标记本课完成',
          'en': 'Mark lesson complete',
          'ja': 'このレッスンを完了にする',
        }.entries) {
          final controller = AppController()..languageCode = entry.key;
          addTearDown(controller.dispose);

          await tester.pumpWidget(
            _wrapForLocale(controller, const BreathLessonScreen()),
          );
          await tester.pumpAndSettle();

          final buttonFinder = find.byKey(const Key('breath-complete-btn'));
          expect(buttonFinder, findsOneWidget);
          expect(
            find.descendant(
              of: buttonFinder,
              matching: find.text(entry.value),
            ),
            findsOneWidget,
          );
          expect(find.text('markLessonComplete'), findsNothing);
        }
      },
    );

    testWidgets(
      'post-48h Pro paywall renders locale currency in zh, en, and ja',
      (tester) async {
        final cases = <(String, String, String)>[
          ('zh', '¥68', '¥68 立即永久解锁'),
          ('en', '\$9.99', 'Unlock Lifetime · \$9.99'),
          ('ja', '¥1,200', '¥1,200 で永久アンロック'),
        ];

        for (final (locale, expectedPrice, expectedBtn) in cases) {
          final controller = AppController()
            ..languageCode = locale
            ..isProUnlocked = false
            ..firstInstallAt = DateTime.now().subtract(
              const Duration(hours: 50),
            );
          addTearDown(controller.dispose);

          await tester.pumpWidget(
            _wrapForLocale(
              controller,
              Scaffold(
                body: Builder(
                  builder: (context) => ElevatedButton(
                    key: const Key('open-paywall'),
                    onPressed: () => showProPaywallSheet(context),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.byKey(const Key('open-paywall')));
          await tester.pumpAndSettle();

          expect(find.byKey(const Key('paywall-offer-badge')), findsOneWidget);
          expect(find.text(expectedPrice), findsOneWidget);
          expect(find.text(expectedBtn), findsOneWidget);
          if (locale != 'zh') {
            expect(find.text('¥68'), findsNothing);
          }

          Navigator.of(
            tester.element(find.byKey(const Key('paywall-buy-pro'))),
          ).pop();
          await tester.pumpAndSettle();
        }
      },
    );

    testWidgets(
      'lesson detail key badge renders without Chinese in en and ja',
      (tester) async {
        for (final entry in {
          'en': 'Key of C: C5',
          'ja': 'C 調: C5',
        }.entries) {
          final controller = AppController()
            ..languageCode = entry.key
            ..harmonicaKey = 'C';
          addTearDown(controller.dispose);

          await tester.pumpWidget(
            _wrapForLocale(controller, const LessonDetailScreen()),
          );
          await tester.pumpAndSettle();

          expect(find.text(entry.value), findsOneWidget);
          expect(find.textContaining('调:'), findsNothing);
        }
      },
    );

    testWidgets(
      'song practice and score report rest badges localize cleanly in en and ja',
      (tester) async {
        const restSong = Song(
          id: 'rest_l10n_song',
          title: 'Rest Study',
          subtitle: 'customSongSubtitle',
          level: 'easy',
          color: Color(0xFF1A6BFF),
          notes: [
            PracticeNote.rest(beats: 1.5),
            PracticeNote(note: 'C', octave: 5, tab: '4↑', beats: 1.0),
          ],
        );

        for (final entry in {
          'en': 'Rest',
          'ja': '休符',
        }.entries) {
          final controller = AppController()..languageCode = entry.key;
          addTearDown(controller.dispose);

          await tester.pumpWidget(
            _wrapForLocale(
              controller,
              const SongPracticeScreen(
                song: restSong,
                initialMode: SongPracticeMode.score,
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.textContaining(entry.value), findsWidgets);
          if (entry.key == 'en') {
            expect(find.textContaining('休'), findsNothing);
          }
          expect(tester.takeException(), isNull);
        }

        // Verify SongScoreReportCard rest tile in en and ja
        final summary = SongScoreSummary(
          totalScore: 95,
          pitchScore: 96,
          timingScore: 94,
          stabilityScore: 95,
          stars: 3,
          hitCount: 1,
          maxCombo: 1,
          notes: [
            NoteScoreRecord.forRest(
              index: 0,
              note: const PracticeNote.rest(beats: 1.5),
              bleedFrames: 0,
            ),
          ],
        );

        for (final entry in {
          'en': 'Rest:1.5',
          'ja': '休符:1.5',
        }.entries) {
          final controller = AppController()
            ..languageCode = entry.key
            ..isProUnlocked = true;
          addTearDown(controller.dispose);

          await tester.pumpWidget(
            _wrapForLocale(
              controller,
              Scaffold(
                body: SingleChildScrollView(
                  child: SongScoreReportCard(
                    score: 95,
                    song: restSong,
                    title: restSong.title,
                    iconId: restSong.iconId ?? 'star',
                    summary: summary,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text(entry.value), findsOneWidget);
          if (entry.key == 'en') {
            expect(find.textContaining('休'), findsNothing);
          }
        }
      },
    );

    test('default harmonica preset names localize by active language', () async {
      for (final entry in {
        'zh': 'G 调口琴',
        'en': 'G Harmonica',
        'ja': 'G 調ハーモニカ',
      }.entries) {
        final controller = AppController()..languageCode = entry.key;
        addTearDown(controller.dispose);

        final preset = await controller.addHarmonicaPreset(name: '   ', key: 'G');
        expect(preset.name, entry.value);
        if (entry.key == 'en') {
          expect(_cjkPattern.hasMatch(preset.name), isFalse);
        }
      }
    });

    test('song share codes localize and parse both localized and legacy headers', () {
      final zhCode = formatSongShareCode(
        title: '小星星',
        tabs: '4↑ 4↑ 6↑',
        strings: AppStrings('zh'),
      );
      expect(zhCode, '【初鸣曲谱】小星星｜4↑ 4↑ 6↑');

      final enCode = formatSongShareCode(
        title: 'Twinkle',
        tabs: '4↑ 4↑ 6↑',
        strings: AppStrings('en'),
      );
      expect(enCode, '[Breathnote Tab] Twinkle | 4↑ 4↑ 6↑');
      expect(_cjkPattern.hasMatch(enCode), isFalse);

      final jaCode = formatSongShareCode(
        title: 'きらきら星',
        tabs: '4↑ 4↑ 6↑',
        strings: AppStrings('ja'),
      );
      expect(jaCode, '【初鳴楽譜】きらきら星｜4↑ 4↑ 6↑');
      expect(jaCode, isNot(contains('初鸣')));

      for (final (code, expectedTitle) in [
        (zhCode, '小星星'),
        (enCode, 'Twinkle'),
        (jaCode, 'きらきら星'),
        ('【初鸣曲谱】生日歌｜5 5 6 5 1\' 7', '生日歌'),
      ]) {
        final parsed = parseSongShareOrJianpu(code);
        expect(parsed.title, expectedTitle);
        expect(parsed.tabs, isNotEmpty);
      }
    });
  });
}
