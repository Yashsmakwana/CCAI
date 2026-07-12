# Project: CareerCraft AI MVP Day 4 Plan

## Architecture
- **Architecture Standard**: Clean Architecture (Presentation -> Application -> Domain -> Data -> Datasource)
- **State Management**: Riverpod (Immutable, Predictable states)
- **Local Persistence**: Isar (Offline-first local database)
- **AI Gateway**: OpenRouter/Gemini integrations via Dio Client and secure credential storage.
- **Modularity**: Feature-first structure. Feature modules do not depend directly on each other. Communication is event-driven.

## Code Layout
- `app/lib/core/` — DI, network, router, theme, logging, environment, and AI provider clients.
- `app/lib/features/career_path/`
  - `domain/entities/` — Core entities: `CareerDNA`, `Roadmap`, `RoadmapStage`, `RoadmapNode`.
  - `domain/repositories/` — Repository interfaces (`StorageRepository`, `AICoachRepository`).
  - `domain/services/` — Core business policies (e.g. `InterviewCompletionPolicy`).
  - `data/` — Isar models/collections, implementations of repositories (`DefaultAICoachRepository`, `IsarStorageRepository`), and AI prompts.
  - `presentation/` — Screen widgets and state notifier controllers.
- `app/test/` — Unit and integration tests (`roadmap_generation_test.dart`, etc.).

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| 1 | Codebase Audit | Detailed exploration of current architecture, AI clients, state, and UI. | None | DONE (Subagents: 94b47883, f7c8c4c7, 4e5c9d68) |
| 2 | AI / Node Expansion Design | Define structured prompt contracts and retry/repair strategy. | M1 | DONE |
| 3 | Progression / Pacing System | Design LOCKED/UNLOCKED/COMPLETED state machine and pacing calculations. | M1 | DONE |
| 4 | UI / Interaction Flows | Design CareerPathScreen interaction models and detail view integration. | M1 | DONE |
| 5 | Bug Fix: Stale AI State | Diagnose and fix the interview screen stale AI state on restart. | M1 | DONE |
| 6 | Unified Day 4 Plan | Compile comprehensive audit findings and ready implementation plan. | M2, M3, M4, M5 | IN_PROGRESS (Subagents: 6464d3bf, f3c36a1b) |

## Interface Contracts
- **Node Expansion Output JSON Contract**: Defined in `plan.md#31`
- **Pacing Input Model**: Defined in `plan.md#42`
- **Progression State Transitions**: Defined in `plan.md#41`
