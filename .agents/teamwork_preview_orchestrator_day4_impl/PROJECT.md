# Project: CareerCraft AI Day 4 Implementation

## Architecture
- Feature-First Clean Architecture.
- Target feature: `lib/features/career_path`
- Data, Domain, Application, and Presentation layers.
- Riverpod for state management.
- Isar for local persistence.

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| 1 | Track A | Domain, Data, Storage & Cycle Detector | None | DONE |
| 2 | Track B | AI Contracts & Pacing Use Case | Track A | IN_PROGRESS |
| 3 | Track C | UI, Routes & Controller Bugfix | Track B | PLANNED |
| 4 | Verification | Run all tests and builds | Track A, B, C | PLANNED |

## Interface Contracts
- `NodeCompletionState` enum: `locked`, `unlocked`, `completed`.
- `LearningResource` VO: replaces raw URLs with `searchQuery`.
- `PacingPreferences` VO: `availableHoursPerWeek` and `targetDeadline`.
- `CycleDetector` utility: shared cycle detection logic.
- `CalculateRoadmapPacingUseCase`: schedules roadmap nodes topologically.

## Code Layout
- Domain:
  - `lib/features/career_path/domain/entities/node_completion_state.dart` (new)
  - `lib/features/career_path/domain/entities/learning_resource.dart` (new)
  - `lib/features/career_path/domain/entities/pacing_preferences.dart` (new)
  - `lib/features/career_path/domain/entities/roadmap_node.dart` (update)
  - `lib/features/career_path/domain/entities/roadmap.dart` (update)
  - `lib/features/career_path/domain/utils/cycle_detector.dart` (new)
- Data:
  - `lib/features/career_path/data/local/models/pacing_preferences_isar.dart` (new)
  - `lib/features/career_path/data/local/models/roadmap_node_isar.dart` (update)
  - `lib/features/career_path/data/ai/prompts/node_expansion_prompt.dart` (new)
  - `lib/features/career_path/data/repositories/default_ai_coach_repository.dart` (update)
- Application:
  - `lib/features/career_path/application/calculate_roadmap_pacing_use_case.dart` (new)
- Presentation & UI:
  - `lib/features/career_path/presentation/controllers/interview_controller.dart` (update)
  - `lib/features/career_path/presentation/screens/node_details_screen.dart` (new)
  - `lib/features/career_path/presentation/screens/career_path_screen.dart` (update)
  - `lib/features/career_path/presentation/widgets/change_pace_dialog.dart` (new)
