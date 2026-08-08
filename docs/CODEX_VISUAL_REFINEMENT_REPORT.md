# HEUREKA Visual Refinement Report

## Manifest

- Pass: Visual Refinement
- Base: `3ce0f29 feat: establish HEUREKA visual identity`
- Scope: Universe cloud silhouette, label accommodation, initial canvas use, dense relation visibility, Constellation control
- Protected: Discovery Sheet, Constellation content hierarchy, Sky palette, interaction forces/collision, state, persistence, routing, data

## Result

Atoms now read as deterministic abstract clouds rather than blurred circular chips. Each cloud uses a cached five-lobe normalized path with atom-specific asymmetric upper and side contours. Label length widens the silhouette up to a restrained limit, so the form accommodates text rather than placing text on a circle.

Large uniform body glow was removed. Volume now comes from silhouette, a low-opacity unblurred offset, and subtle category tint. The rejected intermediate implementation used per-path blur and measured roughly 27 ms raster average at 36 bodies on the real iPad; it was removed before completion.

Initial placement now uses a viewport-relative elliptical low-discrepancy distribution. This improves the first composition without altering force behavior. The existing semantic attraction still pulls a settled 36-body iPad scene toward the center; that is explicitly reserved for Physics / Spatial Engine V2 rather than hidden inside this visual pass.

The relation-density threshold now starts at 20 bodies. Dense idle scenes show a deterministic quarter of default relations; selected neighborhoods remain fully emphasized.

The Material FAB was replaced by a flatter atmospheric capsule with a custom constellation mark and explicit label. Routing is unchanged.

## Evidence

- Before: `docs/screenshots/universe_initial_iphone.png`
- Before iPad: `docs/screenshots/universe_max_ipad_12_9.png`
- After initial iPhone: `docs/screenshots/refinement/universe_initial_iphone_after.png`
- After expanded iPhone (24): `docs/screenshots/refinement/universe_expanded_iphone_after.png`
- After iPad (36): `docs/screenshots/refinement/universe_36_ipad_after.png`

## Performance

Real iPad 12.9, iOS 17.7.11, profile mode, 36 bodies:

- build average: 0.83–1.08 ms
- raster average: 1.98–4.21 ms; typical maxima 3.1–9.1 ms
- simulation average: 155–250 µs

This preserves the accepted Visual/UX budget and is materially faster than the rejected blurred-path prototype. No new shader, bitmap, dependency, or animated full-screen layer was introduced.

## Tests and boundaries

- The vertical-slice test was updated only for the adaptive initial coordinates and new navigation control key.
- Existing 36 tests passed during development.
- No force, collision, controller, repository, database, pack, Discovery, or Constellation content behavior changed.
- Dataset checksum remains `63e69b23f2092ccc371853a34b5c94f338201fbd2d6828bdb32542d69019d159`.

## Honest remaining issue

The still iPad composition has clearer clouds and quieter relations, but the settled bodies remain centrally concentrated. This is evidence for—not a substitute for—the next Physics / Spatial Engine V2 pass.

## Final verification

- `dart format .`: 37 files, 0 changes
- `flutter pub get`: succeeded; manifests unchanged
- `dart run build_runner build`: succeeded
- `flutter analyze`: no issues found
- `flutter test`: all 36 tests passed
- `git diff --check`: clean
