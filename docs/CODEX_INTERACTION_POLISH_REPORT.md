# HEUREKA Interaction Polish Report

## Review manifest

- Pass: Interaction Polish
- Base commit: `6379c93 fix: harden HEUREKA core interaction and persistence`
- Scope: Universe movement, drag/release, collision feedback, spawn/removal, haptics, selection emphasis, relation-line hierarchy, and profile evidence
- Architecture changed: No
- Data schema changed: No
- DB schema changed: No
- Dependencies changed: No
- Dataset changed: No

## Outcome

The Core Integrity boundaries remain intact while the Universe now moves more calmly, releases more deliberately, distinguishes successful and failed combinations, and communicates selection and semantic relations without adding product features. Interaction constants are centralized in `InteractionTuning`, making later real-device calibration explicit and reviewable.

The product owner's baseline real-device assessment was that the interaction felt acceptable with no obvious blocker ("뭐 괜찮은거같에"). The tuned profile build subsequently installed and launched successfully on the same device. No detailed second subjective assessment was supplied, so the claims below are limited to implemented behavior, automated evidence, launch evidence, and measured frame timings.

## Tuning changes

| Area | Before | After | Intent |
| --- | ---: | ---: | --- |
| Idle force | 30 | 22 | Reduce restless motion |
| Idle X/Y frequency | 0.50 / 0.40 | 0.22 / 0.17 | Create slower organic drift |
| Semantic attraction | 2.0 | 1.2 | Keep relationships subtle |
| Release velocity | 100% raw gesture | 55%, 70 px/s dead zone, 1300 px/s cap | Improve control and prevent explosive throws |
| Recent-release window | 1.0 s | 0.8 s | Keep fusion intent immediate |
| Flick removal threshold | 1500 px/s | 1000 px/s | Preserve deliberate dismissal after release scaling |
| Spawn | 0.50 s, stationary | 0.42 s, 36 px/s outward | Make expansion readable but restrained |
| Fusion presentation | Immediate | 240 ms | Allow tactile/visual acknowledgement before the sheet |
| Success feedback | Heavy haptic only | Medium haptic + 300 ms soft pulse | Confirm without overpowering the scene |
| Failure feedback | Ad-hoc strong push | 180 ms compression + soft separation | Communicate rejection without punishment |

Unchanged collision safeguards include 18% overlap, 35 px/s minimum closing speed, pair-specific 2-second cooldown, delta-time damping, and bounds constraints.

## Interaction and visual behavior

- Drag cancellation now releases safely with zero velocity.
- Release velocity is simulation-owned, scaled, dead-zoned, and capped.
- Newly revealed atoms emerge near the selected parent and drift outward.
- Successful and failed combinations have distinct simulation-owned pulses.
- Discovery presentation is delayed 240 ms so collision feedback can read first; the timer is cancelled safely on disposal or state clearing.
- Selection uses a restrained scale lift, ring, and cached glow.
- Relation lines remain quiet by default and strengthen only around the selected atom.
- Cloud bodies use two soft lobes around the primary circle to reduce the generic circular-token appearance.
- Grab uses selection haptics, tap uses light impact, successful fusion uses medium impact, and successful save uses light impact.
- Painter work avoids a transient per-frame label `TextPainter` allocation during fade-in.

## Automated evidence

Final result before the full verification gate: 36 tests passed.

New deterministic tests prove:

- slow releases stop through the dead zone;
- fast releases are capped at the configured maximum;
- success produces only the success pulse;
- failure produces only the failure pulse and separation;
- the existing collision, cooldown, damping, bounds, persistence, controller, and vertical-slice coverage remains green;
- the widget flow accommodates the intentional fusion-feedback delay.

## Real-device verification and profiling

- Device: `hd•Pro XV`
- Device ID: `00008130-000404E40A08001C`
- OS: iOS 18.6.2
- Connection: wireless
- Mode: Flutter profile
- Result: signed, installed, launched, and emitted continuous frame/simulation measurements

Stable representative samples (startup/background outliers excluded and retained in the raw console history):

| Active bodies | Build avg / max | Raster avg / max | Simulation avg |
| ---: | ---: | ---: | ---: |
| 12 | 0.59 / 8.59 ms | 0.80 / 13.06 ms | 106.7 µs |
| 24 | 0.87-0.98 / 1.12-1.79 ms | 1.25-1.47 / 1.64-2.06 ms | 136.2-168.4 µs |
| 35-36 | 0.96-1.16 / 1.48-2.14 ms | 1.30-1.61 / 1.99-3.56 ms | 175.1-233.1 µs |

The requested 40-body profile is not representable with the current pack: it contains 36 unique atoms and the session/body identity model intentionally prevents duplicates. The maximum valid dataset profile was therefore 36, rather than manufacturing four duplicate identities and invalidating the test.

One 24-body raster batch and one 36-body build batch contained roughly 1.2-1.4 second external stalls while wireless profiling. Adjacent batches immediately returned to the stable ranges above, so they are reported as environment/startup outliers rather than steady-state rendering cost.

The profile probe is compile-time disabled unless `HEUREKA_PROFILE_INTERACTION=true`; production builds do not attach frame callbacks, start simulation stopwatches, or emit profile logs. `HEUREKA_PROFILE_BODY_COUNT` is likewise a profile bootstrap control and is clamped to the pack size.

## Dataset integrity

- Path: `assets/data/universe_pack_v1.json`
- SHA-256: `63e69b23f2092ccc371853a34b5c94f338201fbd2d6828bdb32542d69019d159`
- Atoms: 36
- Stored edges: 77
- Discoveries: 19

The dataset was unchanged.

## Level 2 self-review

- State ownership remains with the Riverpod session controller; simulation owns only physical interaction state.
- Painter remains read-only and receives resolved relation pairs.
- No persistence, routing, schema, repository, or pack behavior changed.
- Timers and frame callbacks have explicit lifecycle cleanup.
- Profile-only instrumentation has zero normal-build runtime path.
- No feature, AI, backend, onboarding, content, or dependency scope was introduced.

## Final verification

- `dart format .`: 36 files checked, 0 changed
- `flutter pub get`: succeeded; no dependency changes recorded
- `dart run build_runner build`: succeeded; generated outputs current
- `flutter analyze`: no issues found
- `flutter test`: all 36 tests passed
- `git diff --check`: clean
- Prohibited legacy reference scan: no Flame, Forge2D, `google_generative_ai`, Glassmorphism, or package Vibration references

## Known limitations and next calibration

- The product owner has not yet supplied a detailed post-tuning tactile comparison; numeric values remain a defensible first calibration, not a claim of final subjective perfection.
- Wireless profile outliers should be rechecked with an Xcode Instruments trace during the later Hardening/Performance pass if hitch reports emerge.
- The current pack cannot exercise 40 unique simultaneous atoms. A 40-body target belongs after a larger validated data pack or a dedicated non-product benchmark fixture.
- Visual/UX Polish should own any deeper cloud art, background, Discovery Sheet, and Constellation redesign; this pass intentionally stopped at interaction-readable cues.

## Review bundle

Level 2 review should focus on:

- `lib/features/universe/presentation/simulation/interaction_tuning.dart`
- `lib/features/universe/presentation/simulation/universe_simulation.dart`
- `lib/features/universe/presentation/widgets/universe_canvas.dart`
- `lib/features/universe/presentation/painters/universe_painter.dart`
- `lib/features/universe/presentation/debug/interaction_profile_probe.dart`
- `lib/features/discovery/presentation/widgets/discovery_sheet.dart`
- `test/simulation_test.dart`
- `test/widget_test.dart`
