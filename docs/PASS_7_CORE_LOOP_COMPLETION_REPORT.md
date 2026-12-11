# HEUREKA Pass 7 — Core Loop Completion & Living Window Report

## Manifest

- **Pass**: Pass 7 — Core Loop Completion & Living Window
- **Base Commit**: `143ea9b feat: introduce HEUREKA data architecture v2`
- **Objective**: Close every interactive loop in Blueprint §27 (`Touch → Expand → Collide → Discover → Mutate / Send to Sky / Save → Continue Wandering`), resolve iPhone congestion & chrome intrusion via Living Sliding Window + safe-area physics walls, surface Idea DNA & Constellation management, wire `Hold — Keep`, and unify tactile/sound feedback.
- **Protected Boundaries**: Riverpod↔Simulation separation, pure `UniversePainter` (zero per-frame mutations or blur regressions), zero live AI/network dependencies, zero new third-party packages (`pubspec.yaml` unchanged), strict zero-lint analyzer.

---

## What Changed

### 1. Safe-Area Physics Walls & Living Sliding Window
- **`UniverseSimulation`**: Added `EdgeInsets safeInsets` enforced directly inside `constrainPosition` and `_applyBounds`, eliminating top header (`HEUREKA`) and bottom `Constellation` chrome collisions.
- **Graceful Evaporation (`beginGracefulRemoval`)**: Softly fades out evicted clouds with gentle outward drift instead of abrupt popping.
- **Living Sliding Window (`UniverseSessionController`)**: Adaptive viewport capacity (`24` on phone, `40` on tablet). Expanding beyond capacity gracefully evaporates oldest untouched clouds while strictly protecting `selectedAtomId`, freshly spawned clouds, and `keptAtomIds`.
- **Semantics Optimization (`UniversePainter`)**: Added `membershipVersion` tracking so `shouldRebuildSemantics` only triggers on real membership changes instead of 60–120 times per second.

### 2. Recursive Discovery Clouds & On-Device Taste Signals
- **Recursive Evolution (`CollisionGrammarResolver.resolveRecursive` & `resolveTwoDiscoveries`)**: Sending a Discovery back into the Sky spawns a distinct warm-ochre **Synthesis Cloud** (`isSynthesis: true`) tethered to visible parent atoms. Colliding it with another atom or Synthesis Cloud produces a **Generation 2+** evolved Discovery with full ancestor `atomIds` and Idea DNA lineage (Blueprint §7.3).
- **Local Taste Engine (`UserTasteTracker`)**: Privacy-first on-device behavioral signal tracker (`tap +1`, `collision +2`, `save/mutate +4`, `flick -2`) with Blueprint §21 `60% familiar / 25% adjacent / 15% Black Swan` balanced selection (preserving cold-start determinism).

### 3. DiscoverySheet — In-Sheet Mutation Stack & Send to Sky
- Upgraded `DiscoverySheet` with origin/generation eyebrow, ingredient breadcrumb (`Atom A × Atom B`), interactive **Mutate This Spark** chips backed by the 198 bespoke mutations + Tier-2 contextual mutations, `Gen N` undo navigation, **`Send to Sky`** recursive cloud injection, and full-lineage saving to Constellation.

### 4. Constellation Depth, Idea DNA & `Hold — Keep`
- Added `ConstellationDetailSheet` showing full rationale, **Idea DNA** ancestry timeline (`discoveryLineageProvider`), in-sheet **Evolve Further** mutations, **Return to Sky for New Collisions**, and **Remove from Constellation**.
- Upgraded `ConstellationPage` with quiet **Discoveries** and **Kept Clouds** tabs (`savedAtomsProvider`) so long-pressed atoms (`Hold — Keep` on `UniverseCanvas`) are anchored with a sapphire rim in the Sky and manageable in Constellation.
- Added unified `FeedbackService` (`lib/core/services/feedback_service.dart`) honoring `AppPreferencesRepository` (`hapticsEnabled`, `soundEnabled`) via Flutter's built-in `HapticFeedback` and `SystemSound`.

---

## Verification

- `dart format .`: 54 files checked, 0 changes
- `flutter analyze --fatal-infos --fatal-warnings`: **`No issues found!`**
- `flutter test`: **59 / 59 passed** across 7 suites (including Living Sliding Window eviction, recursive Gen 2 Discovery Cloud collisions, two-discovery fusion, `UserTasteTracker` 60/25/15 diversity, safe-area physics wall bounds, graceful evaporation, and full E2E `launch → tap → collide → Mutate → save → Constellation Idea DNA detail → delete` vertical slice)
- `flutter build ios --simulator --debug` + live launch on **iPhone 16 Pro (iOS 18.6) Simulator**: verified visually via screenshot (0 clouds overlapping `HEUREKA` header or `Constellation` button)

---

## Honest Remaining Items (Queued for Pass 8)

- Long English labels (`On-device Voice`, `Brain-Computer Interface`) still sit slightly tight inside cloud edges; refine elliptical width padding in Pass 8.
- Full-sleep repaint conservation (`notifyListeners()` throttle when all bodies are resting) remains for Pass 8.
- Minimal `/settings` screen (Pack Switcher for `pack_core_v2` / `pack_theme_nocturne` + Haptics/Sound toggles + Reset Sky) and real `app_icon.png` / `splash_logo.png` assets belong to **Pass 8 (Spatial & Productization Polish)**.
