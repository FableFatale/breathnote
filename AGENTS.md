# AGENTS.md — 初鸣 (Breathnote)

Guidance for AI coding agents working in `E:\breathnote`.

---

## 1. Project Overview & Authoritative Docs

- **Product**: 初鸣 (Breathnote) — 10-hole Richter harmonica learning & companion app (`app.breathnote`, `v1.9.1+24`).
- **Stack**: Flutter / Dart (`sdk: ^3.13.7`), Android 13+ native Kotlin (`minSdk = 33`), iOS native Swift (`ios/Runner/`, `AVAudioEngine` + `StoreKit 2`), and Web PWA shell (`web/`). A dedicated native `macos/` target is not yet added.
- **Authoritative References**:
  - Product requirements & milestone status: `docs/PRD.md`
  - Visual system & tokens: `design/design-spec.md`
  - Responsive & visual QA checklist: `design/design-qa.md`

---

## 2. Non-Negotiable Engineering & Privacy Rules

1. **Zero-bloat dependencies**: Keep runtime dependencies in `pubspec.yaml` minimal (`shared_preferences: ^2.5.6` only unless explicitly approved). Implement native OS features directly via Kotlin/Swift platform channels.
2. **100% local-first audio privacy**: All microphone capture, pitch detection, metronome synthesis, and scoring run on-device. Never record, persist, or upload raw audio, and always stop pitch detection on screen exit (`onStop` / `dispose`).
3. **Backup tamper protection**: Local JSON backup export/import must never export `isProUnlocked` or `firstInstallAt`, and must ignore them if injected into imported JSON.
4. **Synchronized version bumps**: Whenever bumping the version, update all three locations together:
   - `pubspec.yaml` (`version: X.Y.Z+N`)
   - `lib/src/version.dart` (`kAppVersionName` and `kAppBuildNumber` defaults)
   - `docs/PRD.md` (header progress line + milestone table)
5. **Android build isolation & signing**:
   - `debug` builds use `applicationIdSuffix = ".debug"` (`app.breathnote.debug`, app label `初鸣 Debug`, `android/app/debug.keystore`) so debug and CI APKs never conflict with release installs.
   - `release` builds use `app.breathnote` (app label `初鸣`) and local `android/key.properties`. Never commit keystores, passwords, or `android/key.properties`.
6. **Device safety**: When installing to a phone via ADB, use `adb install -r` only. Never wipe user app data without explicit permission.

---

## 3. Repository Structure

- `lib/src/`
  - `app.dart`, `version.dart`
  - `localization/app_strings.dart` (`zh`, `en`, `ja`)
  - `models/` (`harmonica_layout.dart`, `pitch_reading.dart`, `practice_note.dart`, `score_import.dart`, `song_score.dart`, `song.dart`)
  - `screens/` (`home_shell.dart`, `learn_screen.dart`, `songs_screen.dart`, `tuner_screen.dart`, `profile_screen.dart`, `practice_screen.dart`, `song_practice_screen.dart`, `breath_lesson_screen.dart`, `chord_rhythm_lesson_screen.dart`, `lesson_detail_screen.dart`, `lesson_routes.dart`, `harmonica_registration_screen.dart`, `local_data_screen.dart`, `legal_document_screen.dart`, `help_screen.dart`)
  - `services/` (`pitch_service.dart`, `guide_tone_service.dart`, `haptics.dart`, `preferences_service.dart`, `purchase_service.dart`, `score_file_picker.dart`, `share_service.dart`)
  - `state/app_controller.dart`
  - `theme/` (`palermo_tokens.dart`, `app_theme.dart`, `app_adaptive.dart`, `app_motion.dart`)
  - `widgets/` (`shared_widgets.dart`, `cute_illustrations.dart`, `chuming_coach.dart`, `chuming_launch_splash.dart`, `custom_song_import_sheet.dart`, `gesture_guide.dart`, `harmonica_guide.dart`, `liquid_glass_tab_bar.dart`, `microphone_permission_dialog.dart`, `motion_widgets.dart`, `pro_paywall_sheet.dart`, `song_score_report.dart`)
- `android/app/src/main/kotlin/app/breathnote/breathnote/`
  - `MainActivity.kt`, `PitchDetector.kt`, `HarmonicaPitchEngine.kt`, `GuideTonePlayer.kt`
- `ios/`
  - `ios/Runner/`: `AppDelegate.swift` (`BreathnoteNativeBridge`), `PitchDetector.swift`, `HarmonicaPitchEngine.swift`, `GuideTonePlayer.swift`, `Info.plist`
  - `ios/Podfile`, `ios/Flutter/CompilationCache.xcconfig`
- `scripts/`
  - `build_ios.sh`, `configure_ios_cache.sh`, `verify_worktree_cas_hit.sh`, `check_repo_sync.py`, `check_cas_hit_rate.py`, `ci/ios.yml`
- `.github/workflows/`
  - `android.yml` (repo version/mirror sync, Web PWA build, Flutter analyze/test, Android Gradle Kotlin unit tests, debug APK)
  - `ios.yml` (macOS Worktree A Xcode CAS build + workflow artifacts; keep `scripts/ci/ios.yml` synchronized when editing `ios.yml`)
  - `ios-cas-nightly.yml` (scheduled nightly & manual cross-worktree CAS hit-rate verification with minimum threshold assertion)
  - `release.yml` (tag-triggered `v*` / manual dual-platform build + immutable GitHub Release publishing with SHA-256 checksums)
- `web/`: `index.html`, `manifest.json`, `favicon.png` (Consult the `modern-web-guidance` skill before editing HTML/CSS/client JS.)
- `test/`: `adaptive_guide_test.dart`, `responsive_smoke_test.dart`, `widget_test.dart`

---

## 4. Native Platform Channel Contracts (`MainActivity.kt` & `AppDelegate.swift`)

Both Android (`MainActivity.kt`) and iOS (`BreathnoteNativeBridge` in `ios/Runner/AppDelegate.swift`) implement these exact 6 channels (preserve them for parity across any future `macos/` port):

| Channel | Type | Methods / Behavior |
| :--- | :--- | :--- |
| `app.breathnote/audio_control` | `MethodChannel` | `hasMicrophonePermission`, `requestMicrophonePermission`, `startPitchDetection`, `setSensitivity`, `stopPitchDetection`, `playGuideSequence`, `playMetronomeClick`, `stopGuideSequence`, `triggerHaptic`, `openAppSettings` |
| `app.breathnote/pitch_events` | `EventChannel` | Streams pitch reading maps to Flutter UI; emits error events on audio failure |
| `app.breathnote/preferences` | `MethodChannel` | `getAll` (injects `__runtimeAppVersion` = `"v<versionName> (<longVersionCode>)"`), `setValue`, `clear` |
| `app.breathnote/billing` | `MethodChannel` | `purchaseProLifetime`, `restorePurchases` (target SKU `breathnote_pro_lifetime`; implemented with StoreKit 2 on iOS, currently `"unavailable"` stub on Android until Play Console setup) |
| `app.breathnote/file_picker` | `MethodChannel` | `pickScoreFile`, `pickJsonFile` (SAF / Document picker, 2 MB limit, returns `{name, bytes}` or `null`) |
| `app.breathnote/share` | `MethodChannel` | `shareImage` (PNG), `shareTextFile` (e.g. UTF-8 JSON); Android writes under `cacheDir/shares/` and shares via `${applicationId}.fileprovider`, iOS writes to `temporaryDirectory/shares/` and presents the native share sheet |

---

## 5. Palermo 2.0 UI & Localization Conventions

- **Reuse existing design tokens and components** before creating new UI:
  - Tokens & layout helpers: `PalermoSemanticFamily` (`palermo_tokens.dart`), `app_theme.dart`, `app_adaptive.dart`
  - Unified headers & shared controls (`shared_widgets.dart`): `TabPageHeader`, `HarmonicaKeyPill`, `HarmonicaDiagram`, `SectionLabel`, `Pill`, `EmptyState`, `PrivacyNote`, `BeatPulseBadge`
  - Brand illustrations & coach: `ChumingBird`, `HarmonicaBrandIcon`, `CuteStreakBadge`, `SongArtworkBadge` (`cute_illustrations.dart`), `ChumingCoachBanner` (`chuming_coach.dart`)
  - Bottom navigation (`liquid_glass_tab_bar.dart`): `LiquidGlassTabBar`, `LiquidGlassBottomScrim`, `LiquidGlassNavMetrics`
- **Localization**: Every user-facing string in `lib/src/localization/app_strings.dart` must be added across all 3 locales (`zh`, `en`, `ja`).
- **Responsive QA**: New screens and modals must avoid overflow at compact `280x640` (up to `1.5x` text scale) and `360x792` phone dimensions, and preserve bottom clearance above `LiquidGlassTabBar` via `LiquidGlassNavMetrics`.

---

## 6. Local Toolchain & Mandatory Verification Gate

- **Flutter CLI**: `C:\Users\Administrator\flutter\bin\flutter.bat`
- **Android SDK (required for APK builds)**:
  ```powershell
  $env:ANDROID_HOME = 'C:\Android\sdk'
  $env:ANDROID_SDK_ROOT = 'C:\Android\sdk'
  ```
- **iOS CI / macOS scripts**: Build and shared Xcode CAS caching are driven by `scripts/build_ios.sh`, `scripts/configure_ios_cache.sh`, and `scripts/verify_worktree_cas_hit.sh` (used by `.github/workflows/ios.yml`).
- **Required checks before finishing any code or build change**:
  1. `flutter analyze` — must return `No issues found!`
  2. `flutter test` — all tests in `test/` must pass (currently `107` tests)
  3. If Android native code, manifests, Gradle, or versions changed: build `flutter build apk --release` and verify `package`, `versionCode`, `versionName`, and signing certificate with `aapt2 dump badging` and `apksigner verify --print-certs`.
