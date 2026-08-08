# HEUREKA Physics / Spatial Engine V2 Report

## Manifest

- Pass: Physics / Spatial Engine V2
- Base: `aaad0d1 feat: refine HEUREKA universe identity`
- Objective: replace inherited force-directed convergence with a calm adaptive semantic field
- Protected: Riverpod ownership, Painter purity, repositories, Drift, collision intent/cooldown, Discovery lifecycle, routing, approved visual identity
- Dependencies / DB / product loop / dataset changed: No

## What V2 changed

### Distributed semantic field

V2 has no global center force. Active atoms are deterministically grouped through a small bounded breadth-first traversal of visible semantic adjacency. Groups receive viewport-distributed anchors and each atom receives a stable local offset. The anchor field scales from viewport area and body count, so the same engine uses a phone and iPad differently without device-specific product behavior.

Phone fields reserve breathing space for product chrome, Dynamic Island, and the Constellation control. Tablet fields use wider and taller safe occupancy.

### Degree-normalized attraction

Semantic pull is scaled by `1 / sqrt(degreeA * degreeB)`. Highly connected nodes therefore retain meaning without becoming gravity wells. The formula is explicit, tested, and can be tuned later without changing graph ownership.

### Spatial grid

`SpatialGrid` bins bodies into 220-logical-pixel cells and emits de-duplicated candidates from neighboring cells. Collision intent remains identical, while local overlap separation and density queries no longer require unconditional all-pairs iteration. Barnes–Hut, quadtree, and third-party engines were not introduced.

### Initial placement

`SpatialLayout.poissonLike` uses deterministic best-candidate sampling over a Halton sequence. It is viewport-aware, collision-resistant at the current scale, reproducible by session seed, and reserves adaptive top/bottom/side margins. It replaces the clipped phyllotaxis seed that immediately generated corrective motion.

### Fixed timestep

Frame delta enters a capped accumulator and advances at 1/120 second fixed steps. Spawn/removal, collision, cooldown, damping, field, and attraction now see stable steps across refresh variance. Existing 60/120 Hz consistency and collision tests remain green.

### Sleep / wake and local activation

Bodies below the motion threshold for 2.4 seconds may sleep. Drag, release, selection, relation changes, new bodies, removal/collision proximity, and active feedback wake relevant bodies. One deterministic sleeping body is periodically awakened so the atmosphere does not become visually dead.

In the real iPad 24-body settled profile, sleeping ratio reached 79%; the 36-body run reached roughly 42% during the captured window.

## Spatial quality evidence

### V1 versus V2

V1 did not expose spatial metrics, so equivalent V1 numbers are not manufactured. Its accepted baseline screenshot is the comparison source:

- V1: `docs/screenshots/refinement/universe_36_ipad_after.png`
- V2: `docs/screenshots/spatial_v2/universe_36_ipad_v2.png`

V1 settles into one phone-sized central ball on the iPad. V2 visibly occupies multiple regions across the available canvas, keeps local neighborhoods, has no overlaps in recorded samples, and preserves large negative-space passages.

V2 real-iPad stable measurements:

| Bodies | Nearest neighbor | Occupancy | Center concentration | Overlaps | Sleeping |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 12 | 131–144 px | 0.45–0.52 | 0.60–0.65 | 0 | 0% during early sample |
| 24 | 110–112 px | 0.47–0.53 | 0.63 | 0 | up to 79% settled |
| 36 | 93–96 px | 0.40–0.46 | 0.57–0.59 | 0 | up to 42% captured |

Center concentration is normalized so 1 means strongly central. No single metric is treated as an absolute quality score; screenshots, occupancy, spacing, overlaps, and motion were reviewed together.

## Performance evidence

Real `Hundeok의 iPad 12.9`, iOS 17.7.11, wireless profile builds:

| Bodies | Build average | Raster average | Simulation average |
| ---: | ---: | ---: | ---: |
| 12 | 0.47–0.54 ms | 1.08–1.24 ms | 118–146 µs |
| 24 | 1.00–1.08 ms | 6.16–6.31 ms | 262–304 µs |
| 36 | 1.09–1.27 ms | 5.2–6.5 ms | 392–500 µs |

V1 used roughly 0.16–0.25 ms simulation time at 36 bodies on the same iPad during Visual Refinement. V2 is intentionally more complex and approximately doubles that simulation cost, but remains under 0.5 ms and comfortably inside frame budget. Raster cost is higher in the wide-spread scene because substantially more screen area is actively painted; stable maxima remained approximately 7–8 ms.

`hd•Pro XV` successfully signed, installed, and launched the V2 36-body profile build. The wireless device produced no frame batches before losing connection, so no iPhone performance numbers are claimed. Phone composition was instead visually inspected at 12 and 24 bodies on the iPhone 17 Pro simulator.

## Startup profiling

Real iPad trace, compile-time `HEUREKA_PROFILE_STARTUP=true`:

| Phase | Elapsed from Dart main |
| --- | ---: |
| App start | 0 ms |
| Sky first Flutter frame | 3035 ms |
| Pack asset read | 3052 ms |
| JSON decoded | 3052 ms |
| Pack parsed and validated | 3053 ms |
| Graph indexes ready | 3053 ms |
| 36 bodies placed | 3060 ms |

Pack read through body preparation consumed about 25 ms after the Sky became visible; validation/indexing was roughly 1 ms and V2 body placement roughly 7 ms. The approximately 3-second pre-Sky interval is iOS/Flutter engine and first-frame startup, not JSON, graph indexing, or spatial simulation. The first recorded raster batch contained a 22 ms maximum and then stabilized.

Evidence did not justify artificial staged delays or broad precomputation. The app already shows the Sky before content work and bundled content preparation is cheap. Native splash/engine startup belongs to MVP Productization unless a later Instruments trace identifies an app-controlled blocker.

All startup/profile logging is compile-time disabled in normal builds.

## Screenshot evidence

- iPhone 12: `docs/screenshots/spatial_v2/universe_12_iphone_v2.png`
- iPhone 24: `docs/screenshots/spatial_v2/universe_24_iphone_v2.png`
- iPad 36 V1: `docs/screenshots/refinement/universe_36_ipad_after.png`
- iPad 36 V2: `docs/screenshots/spatial_v2/universe_36_ipad_v2.png`

## Tests

Final suite: 42 tests passed.

New focused proof covers:

- degree-normalized attraction scaling;
- absence of a shared global-center target;
- deterministic viewport-adaptive best-candidate placement;
- spatial-grid neighbor correctness and pair de-duplication;
- sleeping-body wake on direct manipulation, selection, and relation changes;
- existing refresh-rate damping consistency;
- existing intentional collision and pair cooldown;
- real Canvas tap through the new deterministic initial layout;
- complete Discovery save and Constellation vertical slice.

## Self-review

### What actually improved?

The iPad no longer settles into one central force-directed ball. Screen coverage, negative space, overlap-free spacing, and local semantic association improved visibly. Initial placement no longer starts from clipped/explosive positions. Physics is refresh-stable and exposes comparable quality metrics.

### What became more complex?

The engine gained a grid, cluster assignment, distributed anchors, fixed-step accumulator, sleep state, deterministic placement, metrics, and compile-time profiling. The complexity is localized under simulation/debug and does not leak into Riverpod, repositories, Painter, or persistence.

### Was all complexity justified?

At 36 bodies, the grid is not necessary for raw speed but provides the correct local-query boundary for future packs and eliminates unconditional pair scans. Barnes–Hut would not be justified. Cluster grouping is deliberately bounded and simple rather than a community-detection system.

### What remains imperfect?

Semantic clusters can produce a few long quiet relation lines between regions. The simple bounded BFS grouping is deterministic but not a sophisticated semantic community model. Sleeping reduces motion work but the simulation still emits repaint notifications while its ambient field is active.

### Did metrics ever improve while layout worsened?

The first phone 24-body adaptive layout improved spread metrics but entered the title/Dynamic Island region. Screenshot review caught it; viewport breathing insets were added and the final capture replaced it.

### What would be simplified below 100 atoms?

Keep the grid and fixed timestep, but avoid quadtrees, Barnes–Hut, graph partitioning packages, and interpolation layers. The current bounded BFS anchors are sufficient until real content scale proves otherwise.

## Final verification

- `dart format .`: 40 files checked
- `flutter pub get`: succeeded; manifests unchanged
- `dart run build_runner build`: succeeded
- `flutter analyze`: no issues found
- `flutter test`: all 42 tests passed
- `git diff --check`: clean
- Dataset unchanged: SHA-256 `63e69b23f2092ccc371853a34b5c94f338201fbd2d6828bdb32542d69019d159`, 36 atoms, 77 edges, 19 discoveries

## Review bundle

Review this report, V1/V2 screenshots, `spatial_grid.dart`, `spatial_metrics.dart`, `universe_simulation.dart`, `cloud_body.dart`, profile/startup probes, repository timing marks, Canvas placement integration, and simulation/widget tests. Stop after this pass; Data Architecture v2 has not begun.
