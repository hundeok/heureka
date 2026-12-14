# HEUREKA — Pass 8: Spatial & Productization Polish Report

- **Date**: 2026-12-14
- **Milestone**: **Stage 1 — Thought Playground (Local MVP Complete & Release-Polished)**
- **Strict Analysis**: `flutter analyze --fatal-infos --fatal-warnings` → **0 issues**
- **Automated Tests**: **62/62** unit & widget tests passing across 7 suites (`flutter test`) + **1/1** live iOS Simulator end-to-end interactive QA walkthrough (`integration_test/app_qa_test.dart` on `iPhone 16 Pro`, iOS 18.6)
- **Visual Verification**: Live iPhone 16 Pro (`402×874`) and iPad Pro 13-inch M4 (`1032×1376`) builds visually verified with zero edge clipping, zero chrome overlap, and branded Sky identity.

---

## 1. Scope & Completed Deliverables

### 1.1 Wide-Label Horizontal Cloud Fit & Edge Clamping
- **`CloudBody` (`lib/features/universe/presentation/simulation/cloud_body.dart`)**:
  - Added canonical `labelAspectFor(String)`, `labelAspect`, `visualHalfWidth`, and `visualHalfHeight` so physics bounds and rendering share one source of truth.
- **`UniversePainter` (`lib/features/universe/presentation/painters/universe_painter.dart`)**:
  - Aligned `_buildCloudPath` aspect ratio and `TextPainter.layout(maxWidth: ...)` to `CloudBody.labelAspectFor` / `visualHalfWidth` so long English labels (`Brain-Computer Interface`, `Haptic Language`, `On-device Voice`) breathe comfortably inside 5-lobe silhouettes.
- **`UniverseSimulation` (`lib/features/universe/presentation/simulation/universe_simulation.dart`)**:
  - Updated `constrainPosition`, `moveDraggedBody`, `_applyDistributedField`, and `_applyBounds` to clamp against `visualHalfWidth + 14` instead of only circular `radius`.
  - **Live-QA Physics Bug Fixed (`_processPairs`)**: Visual inspection on iPhone 16 Pro revealed that pair-overlap positional corrections could nudge a *sleeping* cloud past the right viewport boundary because `_integrateAndConstrain` skips sleeping bodies. `_processPairs` now constrains corrected positions against `visualHalfWidth` and wakes displaced bodies (`overlap > 0.5`), backed by a regression test in `test/simulation_test.dart`.

### 1.2 Idle Repaint Conservation
- **`UniverseSimulation`**:
  - Added `hasActiveMotion` getter and initialized `_modeledScreenSize` / `_modeledSafeInsets` from constructor parameters so initial settled scenes do not falsely wake on frame 1.
  - `update(dt)` now skips `notifyListeners()` when all bodies are sleeping with no active drag, spawn, removal, or pulse animations, conserving battery and GPU repaints while idle.

### 1.3 Minimal Editorial Settings & Live Pack Switcher
- **`SettingsPage` (`lib/features/settings/presentation/pages/settings_page.dart`)**:
  - Replaced `/settings` placeholder with a calm Sky-editorial Settings screen exposing:
    - Live **Universe Pack** switcher (`pack_core_v2` *Core Living Universe* ↔ `pack_theme_nocturne` *Nocturne & Quiet Craft*), persisted in Drift `AppPreferences`.
    - **Tactile Haptics** & **Subtle Sound** switches wrapped in `Material` cards (preserving clean ink splashes without Flutter debug assertions), persisted to `AppPreferences` and applied live to `FeedbackService`.
    - **Refresh the Sky** action (`UniverseSessionController.resetSession()`) to gather a fresh drifting cluster without affecting saved Constellation items.
- **`UniversePage` & `UniverseCanvas`**:
  - Added a subtle top-right circular Settings button (`Key('settings-control')`, `tune_rounded`) matching the bottom-right Constellation capsule aesthetic.
  - `UniverseCanvas` hydrates saved `activePackId` on startup and cleanly respawns when switching packs or refreshing the sky (`clearAllBodies()` + `_spawnedPackId` / `_spawnedSessionSeed` tracking).
- **Router Lifecycle Hygiene (`lib/app/router/app_router.dart`, `lib/main.dart`)**:
  - Refactored `appRouter` singleton into `createAppRouter()` owned and disposed by `HeurekaApp`'s `State`, eliminating cross-instance route leaks in multi-test runs and hot restarts.
- **Native Modal Sheet Dismiss Ergonomics (`lib/features/discovery/presentation/widgets/discovery_sheet.dart`, `lib/features/constellation/presentation/widgets/constellation_detail_sheet.dart`)**:
  - Bounded `Align` with `heightFactor: 1.0, widthFactor: 1.0` so tapping dimmed empty space above (or around on iPad) immediately dismisses the modal sheet via `ModalBarrier`.
  - Split the drag handle + header outside `SingleChildScrollView` and switched scroll physics to `ClampingScrollPhysics` so swiping down natively closes both `DiscoverySheet` and `ConstellationDetailSheet` without iOS overscroll bounce stealing the gesture.

### 1.4 Branded App Identity Assets & Native Splash
- Created deterministic 2x-supersampled generator [`tool/generate_brand_assets.py`](../tool/generate_brand_assets.py) producing:
  - `assets/images/app_icon.png` (1024×1024)
  - `assets/images/splash_logo.png` (1024×1024)
  - `assets/images/splash_logo_android12.png` (1152×1152)
- Executed `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create` to regenerate native iOS (`AppIcon.appiconset`, `LaunchScreen.storyboard`, `LaunchImage.imageset`), Android (`mipmap-*`, `drawable-*`, `values-v31`), and Web splash assets.

### 1.5 Automated & Live iOS Simulator QA
- **Unit & Widget Tests (`62/62` green)**:
  - `test/simulation_test.dart`: added wide-label horizontal clamping + sleeping neighbor-push regression test, plus idle sleep repaint suppression test.
  - `test/widget_test.dart`: added Settings + Nocturne theme pack live-switching test and `setUp(rootBundle.clear)` test isolation.
- **Live iOS Simulator Integration QA (`integration_test/app_qa_test.dart`)**:
  - Executed end-to-end on booted `iPhone 16 Pro` (iOS 18.6):
    1. Clean boot on `pack_core_v2` (12 clouds).
    2. 12 consecutive tap-expansions verifying Living Sliding Window stays `<= 24`.
    3. Curated collision → `DiscoverySheet` → in-sheet Mutate (`Gen 1 → Gen 2`, *Desk Tide Vial*) → `Send to Sky` (live Synthesis Cloud).
    4. Recursive `Gen 3+` collision using the live Synthesis Cloud → Save to SQLite Constellation.
    5. Constellation → `IDEA DNA` detail sheet → Delete → `Kept Clouds` tab → Back to Sky.
    6. Settings → toggle Sound preference → switch to *Nocturne & Quiet Craft* (`pack_theme_nocturne`, 12 clouds) → switch back to *Core Living Universe* (`pack_core_v2`).

---

## 2. File Manifest

### Added
- `lib/features/settings/presentation/pages/settings_page.dart`
- `integration_test/app_qa_test.dart`
- `tool/generate_brand_assets.py`
- `assets/images/app_icon.png`
- `assets/images/splash_logo.png`
- `assets/images/splash_logo_android12.png`
- `docs/PASS_8_PRODUCTIZATION_POLISH_REPORT.md`
- Generated native icon/splash resources under `ios/Runner/Assets.xcassets/`, `android/app/src/main/res/`, and `web/splash/`.

### Modified
- `lib/app/router/app_router.dart`
- `lib/main.dart`
- `lib/features/constellation/presentation/widgets/constellation_detail_sheet.dart`
- `lib/features/discovery/presentation/widgets/discovery_sheet.dart`
- `lib/features/universe/presentation/pages/universe_page.dart`
- `lib/features/universe/presentation/painters/universe_painter.dart`
- `lib/features/universe/presentation/providers/universe_provider.dart`
- `lib/features/universe/presentation/simulation/cloud_body.dart`
- `lib/features/universe/presentation/simulation/universe_simulation.dart`
- `lib/features/universe/presentation/widgets/universe_canvas.dart`
- `test/simulation_test.dart`
- `test/widget_test.dart`
- `ios/Runner/Base.lproj/LaunchScreen.storyboard`, `ios/Runner/Info.plist`, `ios/Runner.xcodeproj/project.pbxproj`, `web/index.html`
- `docs/CURRENT_STATE.md`, `docs/ROADMAP.md`, `README.md`

*(Note: `ios/Podfile.lock` remained untouched and unstaged by user request.)*

---

## 3. Verification Commands & Results

```bash
dart format .                                                                  # 0 formatting issues
flutter analyze --fatal-infos --fatal-warnings                                 # No issues found!
flutter test                                                                   # 62/62 passed
flutter test integration_test/app_qa_test.dart -d 998C1957-0C73-410D-A427-F9812DC03A53  # 1/1 passed on iPhone 16 Pro
flutter build ios --simulator --debug                                          # Built Runner.app cleanly
```

---

## 4. Honest Remaining Items (Deferred to Stage 2+ by Design)

1. **Infinite Live Universe Sync (Pass 9 — Stage 2)**: Currently ships with 2 rich v2 bundled packs (`pack_core_v2` 80 atoms + `pack_theme_nocturne` 24 atoms) and 1 legacy v1 pack. Remote daily Delta Packs, server-side 4-stage Atom Refinery + `pgvector` deduplication, on-demand `POST /v1/expand`, and World Events belong in Pass 9.
2. **Spatial Constellation Map & Persistent Taste Profile (Pass 10 — Stage 3–4)**: `UserTasteTracker` currently scores the 60/25/15 balance in-memory per session; persisting taste weights and rendering Constellation as an interactive spatial map + branching Idea DNA tree belong in Pass 10.
3. **Forge / `MAKE IT` Gateway (Pass 11 — Stage 5–7)**: `/forge/:discoveryId` intentionally remains a `PlaceholderPage` until Stage 1 playtesting validates the playground loop.
