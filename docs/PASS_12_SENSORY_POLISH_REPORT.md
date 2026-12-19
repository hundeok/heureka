# HEUREKA — Pass 12: Sensory Polish, Onboarding & Shareable Sky Cards Report

> **Pass**: Pass 12 (Post-MVP Commercial Polish #1)
> **Date**: 2026-12-19
> **Status**: ✅ Complete & Verified (0 lints · 83/83 unit+widget tests · 1/1 live iPhone 16 Pro E2E QA)

---

## 1. Scope & Product Intent

Pass 12 elevates HEUREKA from a complete Blueprint Stage 1–7 build into a **store-ready sensory experience** with a natural viral sharing loop — strictly preserving zero-dependency lean architecture (no third-party audio or share CocoaPods) and the *"Play First, Share Later"* guardrail:

1. **Bespoke Sky Acoustic Sound Design (5 Harmonic WAV Micro-SFX)**
   - Deterministic studio-clean Python synthesizer (`tool/generate_sky_audio.py`) generates 5 pop-free 44.1kHz 16-bit mono WAV chimes in `assets/audio/` (~145 KB total): `tap_cloud.wav`, `collision_spark.wav`, `mutate_chime.wav`, `keep_orbit.wav`, `save_constellation.wav`.
   - Native iOS bridge (`ios/Runner/AppDelegate.swift`, `com.heureka/audio`) uses `AVAudioSession(.ambient, options: [.mixWithOthers])` + preloaded asset byte cache + polyphonic `AVAudioPlayer` pool so chimes blend softly **without ever pausing Spotify/Apple Music**.
   - Native Android bridge (`android/app/src/main/kotlin/com/heureka/heureka/MainActivity.kt`) mirrors `com.heureka/audio` via `SoundPool`.
   - `FeedbackService` dispatches distinct chimes non-blockingly (`unawaited`) and falls back silently in widget tests.
2. **Non-Blocking Two-Beat Sky Gesture Onboarding**
   - `SkyOnboardingOverlay` (`lib/features/universe/presentation/widgets/sky_onboarding_overlay.dart`) floats a calm whisper pill on first launch (`Tap any cloud to blossom thoughts` → `Drag two clouds together to spark an idea`) with zero modal walls.
   - Auto-advances on first cloud tap, persists permanent completion (`onboarding_completed_v1` in Drift `AppPreferences`) on first discovery or dismiss, and can be replayed anytime via **Settings → Replay Sky Guide**.
3. **4:5 Shareable Sky Poster Card & Native Share Sheet**
   - `SkyShareCardSheet` (`lib/features/discovery/presentation/widgets/sky_share_card_sheet.dart`) renders a canonical `360 × 450` (4:5) Sky editorial poster inside `FittedBox` + `RepaintBoundary` (zero overflow on any viewport), exported at `pixelRatio: 3.0` (`1080 × 1350` PNG) through native `com.heureka/share` (`UIActivityViewController` with iPad popover anchor) plus one-tap `Copy Text`.
   - Accessible from both `DiscoverySheet` and `ConstellationDetailSheet` headers (`Key('share-discovery-card')`), keeping the main Sky canvas uncluttered.

---

## 2. File Manifest

### Added
- `tool/generate_sky_audio.py`
- `assets/audio/{tap_cloud,collision_spark,mutate_chime,keep_orbit,save_constellation}.wav`
- `lib/core/services/sky_share_service.dart`
- `lib/features/universe/presentation/widgets/sky_onboarding_overlay.dart`
- `lib/features/discovery/presentation/widgets/sky_share_card_sheet.dart`
- `test/sensory_polish_test.dart`
- `docs/PASS_12_SENSORY_POLISH_REPORT.md`

### Modified
- `ios/Runner/AppDelegate.swift` (ambient `AVAudioPlayer` pool + iPad-safe `UIActivityViewController`)
- `android/app/src/main/kotlin/com/heureka/heureka/MainActivity.kt` (`SoundPool` audio bridge + share fallback)
- `lib/core/services/feedback_service.dart` & `lib/core/providers/feedback_provider.dart`
- `lib/core/preferences/app_preferences_repository.dart` (`hasCompletedOnboarding` / `setOnboardingCompleted`)
- `lib/features/universe/presentation/providers/universe_provider.dart` (`skyOnboardingProvider`)
- `lib/features/universe/presentation/widgets/universe_canvas.dart` & `universe_page.dart`
- `lib/features/discovery/presentation/widgets/discovery_sheet.dart`
- `lib/features/constellation/presentation/widgets/constellation_detail_sheet.dart`
- `lib/features/settings/presentation/pages/settings_page.dart` (`Replay Sky Guide`)
- `integration_test/app_qa_test.dart`

---

## 3. Verification Results

| Check | Command | Result |
| :--- | :--- | :--- |
| **Audio Synthesis** | `python3 tool/generate_sky_audio.py` | 5 WAV assets generated (`144,868 bytes` total) |
| **Strict Static Analysis** | `flutter analyze --fatal-infos --fatal-warnings` | **0 issues** |
| **Unit + Widget Tests** | `flutter test` | **83 / 83 passed** (11 suites) |
| **Live iOS Simulator E2E QA** | `flutter test integration_test/app_qa_test.dart -d 998C1957-0C73-410D-A427-F9812DC03A53` | **1 / 1 passed** (Swift native bridge + Shareable Poster Card + Forge + World Events) |

---

## 4. Known Scope Boundaries / Next Pass
- **Android PNG FileProvider Share**: Android currently uses clean clipboard fallback via `com.heureka/share`; full `FileProvider` `Intent.ACTION_SEND` image sharing will be wired during **Pass 13 (Store Distribution & Signing)**.
- **Next Active Phase**: **Pass 13 — Real Device & Store Packaging (TestFlight / Google Play Internal)** (release `--dart-define` scripts, `PrivacyInfo.xcprivacy`, signing, store assets).
