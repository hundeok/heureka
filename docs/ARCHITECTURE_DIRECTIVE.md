# HEUREKA Flutter MVP — Architecture Directive & Guardrails

> **Status Note (Pass 5 / `61239b5` 기준)**:
> 이 문서는 초기 프로토타입(Flame/Forge2D)을 폐기하고 프로덕션 지향 Flutter MVP로 재건할 때 확립한 **아키텍처 헌법**이다.
> Pass 0~5를 거치며 다음 사항이 의도적으로 정교화되었으며, 세부 현재 구현은 [`CURRENT_STATE.md`](./CURRENT_STATE.md)를 기준으로 따른다.
> - **의존성 정화 (Pass 0~1)**: 당장 사용하지 않는 `dio`, `sentry_flutter`, `shared_preferences`, `uuid` 등 미사용 패키지를 `pubspec.yaml`에서 제거했다 (`dio` 등은 Stage 2 백엔드 연동 시점에 재도입).
> - **공간 엔진 V2 (Pass 5)**: 중앙 수렴 대신 분산 BFS 클러스터 앵커, 차수 정규화 인력(`1 / sqrt(degA * degB)`), `SpatialGrid`, `1/120s` 고정 타임스텝, Sleep/Wake 최적화가 적용되었다.
> - **데이터셋 & DB**: 현재 `universe_pack_v1.json`(36 atoms / 77 edges / 19 discoveries)과 Drift `schemaVersion = 2`(`SavedAtoms`, `SavedDiscoveries`) 상태이며, **Pass 6 (Data Architecture v2)**에서 다중 팩 스키마·2계층 충돌 해소·Idea DNA/Mutation·Drift v3로 확장 예정이다.

---

You are rebuilding the HEUREKA Flutter application from its current prototype into a clean, production-oriented MVP.
Do not incrementally patch the existing architecture.

The existing `lib/` implementation must be treated as a disposable visual experiment. Preserve only useful mock content and the high-level product concept.

## 1. Product Goal
HEUREKA is a mobile-first idea exploration game.
The user enters a living sky filled with floating Idea Clouds.

Core interactions:
- Clouds float naturally.
- Tapping a cloud reveals related clouds.
- Dragging moves a cloud.
- Colliding two clouds produces a Discovery.
- Long-pressing saves an atom or discovery.
- Flicking a cloud away removes it from the current session.
- Saved discoveries appear in Constellation.
- **No live AI call is required for the MVP.**

The MVP must feel like a playful interactive space, not a dashboard, graph editor, or AI chatbot.

## 2. Mandatory Architectural Decision
**Use:**
- Flutter
- Material 3
- Riverpod with manual providers
- go_router
- Drift for local persistence
- Dio for future backend communication *(re-introduce in Stage 2 when backend begins)*
- CustomPainter for the Universe
- A lightweight custom simulation engine
- Immutable domain models written manually
- Repository interfaces
- Feature-first Clean Architecture

**Do not use:**
- Flame
- Forge2D
- glassmorphism package
- vibration package
- Google Generative AI SDK
- Riverpod generator
- Freezed *(domain models are immutable and written manually with `Equatable` + `copyWith`)*
- direct client-side LLM calls
- one widget per continuously moving cloud
- physics state inside Riverpod

## 3. Prohibited Legacy Patterns (Already Removed — Never Reintroduce)
Do not retain or reintroduce:
- `Future.delayed(100ms)` initialization
- random unrelated atom expansion
- AI calls inside widget builders
- hardcoded discovery title and tags
- collision logic based on arbitrary Forge2D impulse thresholds
- fake save SnackBars without persistence
- direct Gemini API keys in the app
- StatefulBuilder network logic
- full-screen rebuilds on every simulation frame

## 4. Target Folder Architecture
Preserve these Feature-first Clean Architecture boundaries (do not create empty folders only for appearance; add layers as each pass requires them):

```text
lib/
├── main.dart
├── app/
│   ├── router/
│   └── theme/
├── core/
│   ├── database/
│   ├── debug/
│   ├── errors/
│   └── providers/
└── features/
    ├── universe/
    │   ├── domain/       # entities, repositories, usecases
    │   ├── data/         # datasources, models, repositories
    │   └── presentation/ # providers, simulation, painters, pages, widgets, debug
    ├── discovery/
    │   ├── domain/
    │   ├── data/
    │   └── presentation/
    ├── constellation/
    │   ├── domain/
    │   ├── data/
    │   └── presentation/
    └── settings/
        └── presentation/
```

## 5. Domain Models
All domain models must be immutable, have `copyWith`, implement value equality (`Equatable`), contain no Flutter imports, contain no database annotations, and contain no JSON parsing logic.

## 6. Local MVP Data
Local bundled pack(s) must provide semantically curated Idea Atoms, weighted/directional Atom Edges, and Discoveries.
Tap expansion must select actual related atoms using edges. Collision lookup must search for exact or category-compatible structured discoveries locally. No network/LLM calls in Stage 1 MVP.

## 7. Universe State Separation
Riverpod state and simulation state must remain strictly separate.
- **Riverpod owns**: loaded Pack, selected atom ID, saved IDs, visible logical IDs, current discovery, theme, loading/error.
- **Simulation owns**: pixel position, velocity, radius, drag state, opacity, scale, cooldown, animation progress, sleep state.

Do not emit Riverpod state every frame.

## 8. Universe Simulation
Custom simulation driven by a single `Ticker` with a fixed physics timestep (`1/120s` accumulator).
Update flow:
`Ticker tick -> dt -> fixedStep(drift -> semantic attraction -> anchor field -> integrate velocity -> boundaries -> spatial-grid overlap & collision -> animation progress) -> notify CustomPainter only`.

## 9. Collision Rules
Trigger Discovery only on intentional interaction:
`isDraggingOrRecentlyReleased AND overlapRatio >= 0.18 AND relativeSpeed >= threshold AND approaching AND pairCooldownExpired`

## 10. Rendering
Render through one `CustomPainter` (`UniversePainter`).
- Do not make each moving cloud a `Positioned` widget.
- `UniversePainter.paint()` must remain strictly pure: no body mutation, no animation advancement, no Riverpod reads, no repository calls, no per-frame allocation explosion.

## 11. Hit Testing and Gestures
`UniverseCanvas` owns gestures. Convert pointer coordinates, search nearest cloud within hit radius, and forward atom IDs to the simulation/controller.

## 12. Tap Expansion
Set as selected -> read strongest unused outgoing edges -> select 2–4 related atoms -> add to visible logical state -> synchronize physical bodies -> apply haptic. Never shuffle arbitrarily.

## 13. Discovery Sheet
Dedicated `DiscoverySheet` widget receiving a `Discovery` entity. No async work from `build()`. Mutate selects/derives structured mutations. Save writes to Drift via `ConstellationRepository`.

## 14. Persistence
Drift SQLite local-first persistence with explicit versioned migrations and round-trip/reopen/upgrade tests:
- Current (v2): `saved_atoms`, `saved_discoveries`
- Planned (v3 in Pass 6+): `discovery_lineage` / Idea DNA metadata, `app_preferences`

## 15. Routing
`go_router` with routes: `/universe`, `/constellation`, `/settings`, `/forge/:discoveryId`.

## 16. Theme System
Centralized theme tokens (`HeurekaTokens`, `UniverseThemeData`) so Sky can be extended with future Universe themes without scattering palette values across widgets.

## 17. Haptics
Use `flutter/services.dart` (`HapticFeedback`) directly. No third-party vibration packages.

## 18. Error and Loading UX
Open immediately using bundled JSON. Show Sky shell instead of a generic full-screen spinner on launch. Never expose raw exceptions to users (`AppFailure` typed errors).

## 19. Performance Requirements
60 FPS target (120Hz capable simulation), no widget tree rebuild per frame, no allocation explosion in `paint()`, no per-path blur regressions, no client-side AI requests.

## 20. Testing Requirements
Automated unit, repository, migration, simulation, controller, data hygiene, and vertical-slice widget tests must pass (`flutter analyze` clean + `flutter test` all green) before any pass is considered complete.
