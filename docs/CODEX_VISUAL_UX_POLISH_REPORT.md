# HEUREKA Visual / UX Polish Report

## Review manifest

- Pass: Visual / UX Polish
- Base commit: `8bc2a33 feat: polish HEUREKA universe interaction`
- Scope: Sky visual identity, cloud language, visual tokens, Discovery Sheet, Constellation, loading/error states, navigation chrome, adaptive layout, screenshots
- Core architecture changed: No
- Routing architecture changed: No
- Data / DB / dependencies changed: No
- Dataset changed: No

## Product visual thesis

HEUREKA now uses a quiet editorial Sky language: cool open air transitioning into a warm horizon, soft illustrated clouds, low-contrast semantic structure, deep blue ink, and restrained ochre highlights for emergence and rarity. It intentionally avoids purple/neon AI styling, glass dashboards, dense analytics, photoreal clouds, and gamified feedback.

## Design system

`HeurekaTokens` centralizes product ink, surfaces, borders, accent/warm colors, spacing, radii, durations, and the app typography fallback chain. `UniverseThemeData.sky` owns the sky gradient, horizon haze, atmosphere, cloud volume, semantic lines, selection, rarity, and category tints so future visual universes do not require palette values across presentation widgets.

Typography uses platform-available SF typography with `Apple SD Gothic Neo` and `Noto Sans KR` fallbacks. No nonexistent bundled font is referenced.

### Atom encoding

- Label remains the only visible text inside a cloud.
- Category selects one of four extremely subtle fill tints; it is not a loud categorical legend.
- Rare and legendary atoms gain 3/6 logical pixels of size and a restrained warm rim segment.
- Selection retains the Interaction-pass scale lift and adds stronger volume, halo, and relations.
- Long English labels now receive a wider layout and smaller 12.5 px type to avoid awkward three-line breaks.

## Universe

- The sky uses a three-stop vertical gradient, blurred horizon haze, and one quiet atmospheric mass without animated full-screen effects.
- Clouds use four procedural overlapping lobes and a soft core; no bitmap assets or per-frame image allocations were added.
- The initial chrome is limited to HEUREKA, one quiet interaction cue, and a small Constellation control.
- Default relation lines remain atmospheric. Above 24 visible bodies, unselected lines are reduced to a deterministic quarter; after selection, only the selected neighborhood remains. This was added after the first iPad capture exposed visual spaghetti.
- Loading retains the Sky first frame and uses a small branded gathering signal.
- Errors hide technical exception text, preserve the Sky language, and provide a meaningful provider retry.

## Discovery

The Discovery Sheet is now an editorial crystallization moment rather than a generic Material form. Its hierarchy is:

1. emergence mark
2. title
3. pitch
4. restrained novelty / feasibility labels
5. why it holds together
6. possible forms
7. tags
8. future Make It disclosure and Save to Constellation

Scores are described as High, Medium, or Grounded instead of progress bars or dashboard gauges. Saving remains synchronous with the resolved Discovery, invalidates Constellation, gives non-blocking light haptics, closes cleanly, and adds no reward layer.

## Constellation

Constellation is now framed as “Ideas worth returning to.” Saved discoveries use spacious editorial tiles with contributing-thought counts, pitch, and tags. Phone layouts use one column; wide layouts adapt to two or three bounded columns rather than stretching cards. The empty state now reads: “Your sky is still open. Explore the sky and collide thoughts to begin your constellation.” Loading and recoverable error states share the same product voice.

Advanced spatial graph editing and full saved-discovery detail remain intentionally outside this MVP treatment.

## Behavioral evidence

- The vertical-slice widget test now asserts Discovery title, pitch, and rationale hierarchy by stable keys.
- It saves through the real Drift repository, closes the Discovery lifecycle, navigates through the visible Constellation control, and verifies the saved discovery.
- Existing repository, graph, persistence, simulation, controller, and data tests remain in the required full suite.
- A discovered issue where awaited test-channel haptics delayed modal dismissal was corrected: haptics are intentionally non-blocking while persistence remains awaited.

## Multi-device review

- iPhone 17 Pro simulator: initial Universe, Discovery Sheet, and populated Constellation visually inspected.
- Real `hd•Pro XV`, iOS 18.6.2: post-visual profile build installed and launched; the wireless session produced no frame batches before losing connection, so no same-device comparison is claimed.
- Real `Hundeok의 iPad 12.9`, iOS 17.7.11: 36-body profile build installed, launched, and emitted continuous timings.
- iPad Pro 12.9 simulator, iOS 18.6: maximum 36-body layout inspected; relation prioritization was refined from that evidence.

## Performance protection

Interaction baseline on `hd•Pro XV` at 35–36 bodies was approximately:

- build average: 0.96–1.16 ms
- raster average: 1.30–1.61 ms
- simulation average: 175–233 µs

Post-visual measurements on the real iPad 12.9 at 36 bodies stabilized around:

- build average: 1.04–1.33 ms
- raster average: 2.31–4.84 ms, usual max 7.6–14.9 ms
- simulation average: 161–245 µs

The iPad is a different, older, substantially larger device, so this is a budget check rather than a controlled regression ratio. The visual renderer remains comfortably inside frame budget at the valid pack maximum. The first raster batch contained a 313 ms launch/wireless outlier; adjacent samples returned immediately to steady state.

## Screenshot bundle

- `docs/screenshots/universe_initial_iphone.png`
- `docs/screenshots/discovery_sheet_iphone.png`
- `docs/screenshots/constellation_populated_iphone.png`
- `docs/screenshots/universe_max_ipad_12_9.png`

`tool/visual_review.dart` supplies deterministic sample-only Discovery and Constellation surfaces for screenshot review. It is a separate entry point and is never referenced by the production application.

## Dataset integrity

- SHA-256: `63e69b23f2092ccc371853a34b5c94f338201fbd2d6828bdb32542d69019d159`
- Atoms: 36
- Stored edges: 77
- Discoveries: 19

The dataset was unchanged.

## Final verification

- `dart format .`: 37 files checked; final visual-review entry point formatted
- `flutter pub get`: succeeded; dependency manifests unchanged
- `dart run build_runner build`: succeeded; generated outputs current
- `flutter analyze`: no issues found
- `flutter test`: all 36 tests passed
- `git diff --check`: clean
- Prohibited legacy reference scan: clean

## Self-critique

### What still looks generic?

The Constellation collection is intentionally editorial rather than spatial; its individual tiles still share familiar card geometry. The small floating navigation control also remains a recognizable Material affordance.

### What is still inconsistent?

Settings and Forge retain honest placeholder treatment and have not received the full Sky composition. They are not part of the working core loop. Saved Discovery tiles do not yet open a full detail surface.

### What could be simplified?

If future device traces show raster pressure, the first simplification should be reducing cloud blur and the two full-screen static haze layers. Category tints are subtle enough that a later review may decide to remove them entirely.

### What remains intentionally MVP?

Constellation is a polished collection, not a spatial knowledge graph. Relation-type differentiation, richer cloud rarity details, saved-detail navigation, and theme variants remain deferred.

### What belongs in the later visual pass?

Custom iconography, advanced Constellation spatial composition, transition choreography between saved ideas, and alternate Universe skins should wait until content and data architecture stabilize.

## Level 2 review bundle

Review the report, four screenshots, theme tokens, Universe page/Painter/body/canvas presentation changes, Discovery Sheet, Constellation page, loading/error widgets, visual review entry point, and modified widget test. Do not review a full project dump.
