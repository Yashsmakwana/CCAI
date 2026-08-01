# Project: Skill Builder Agent (CCAI)

## Architecture
Clean Architecture with feature-first organization under `lib/features/skill_builder/`:
- **Domain**: Entities (`SkillNode`, `SkillRoadmap`, `SkillSession`, `SkillResource`, `NodeState`), UseCases (`GenerateSkillRoadmapUseCase`, `MutateNodeStateUseCase`, `RunSkillQuizUseCase`), Repositories (`ISkillStorageRepository`), Utils (`DagUtils`).
- **Data**: Isar Collection Schemas (`SkillSessionIsar`, `SkillRoadmapIsar`), `TavilySearchAdapter` querying Tavily API with fallback, mapper classes.
- **Application**: Riverpod Notifiers (`SkillSessionNotifier`, `SkillRoadmapNotifier`), state providers.
- **Presentation**: `SkillBuilderScreen`, `SkillBuilderWizard`, `SkillDagView`, `NodeDetailsModal`, `QuizGrindModal`.
- **Integrations**: `CareerPathScreen` handoff CTA, `HomeScreen` feature card, `ChatSidebar` session list, `AppRouter` routes.

## Feature Inventory
| # | Feature | Description | Milestone | Source |
|---|---------|-------------|-----------|--------|
| 1 | Domain Models & Entities | Pure Dart entities: SkillNode, SkillRoadmap, SkillSession, SkillResource, NodeState with copyWith, equals, hashing, DagUtils | M1 | DONE |
| 2 | Isar Persistence Schemas & Storage | Isar collections SkillSessionIsar & SkillRoadmapIsar, mapper, GetIt DI, FakeStorageRepository updates | M2 | IN_PROGRESS |
| 3 | Tavily Search Provider Integration | Tavily search API client & enrichment logic for real-time web grounding with offline fallback | M3 | PLANNED |
| 4 | Riverpod State Notifiers | SkillSessionNotifier & SkillRoadmapNotifier managing immutable state streams and mutations | M4 | PLANNED |
| 5 | Presentation Screens & DAG Visualizer | SkillBuilderScreen, SkillDagView (interactive DAG layout), NodeDetailsModal, QuizGrindModal | M5 | PLANNED |
| 6 | Career Path Synergy & Routing | Handoff CTA from CareerPathScreen, SkillBuilderWizard context transfer, GoRouter routing, HomeScreen & ChatSidebar cards | M6 | PLANNED |
| 7 | Comprehensive Automated Test Suite | Unit tests for SkillRoadmapNotifier & SkillSessionIsar, widget tests for SkillBuilderScreen, full test pass | M7 | PLANNED |

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| 1 | Domain Models & Entities | Domain entities, enums, value objects, DAG validation utils | none | DONE |
| 2 | Isar Data Layer & Storage | Isar collections, mapper, GetIt DI, FakeStorageRepository updates | M1 | IN_PROGRESS |
| 3 | Tavily Search Provider Integration | Tavily search provider adapter, web resource enrichment, fallback logic | M1 | PLANNED |
| 4 | Riverpod State Management | Notifiers, state classes, provider wiring | M1, M2, M3 | PLANNED |
| 5 | Presentation UI & DAG Graph | SkillBuilderScreen, SkillDagView, NodeDetailsModal, QuizGrindModal | M4 | PLANNED |
| 6 | Career Path Synergy & Routing | CareerPathScreen handoff CTA, wizard, router, HomeScreen/ChatSidebar cards | M5 | PLANNED |
| 7 | E2E & Automated Testing Suite | Unit tests for SkillRoadmapNotifier, SkillSessionIsar, widget tests for SkillBuilderScreen, full test pass | M1-M6 | PLANNED |

## Interface Contracts

### Domain Entities
- `NodeState`: Enum (`notStarted`, `inProgress`, `completed`, `skipped`).
- `SkillNode`: Immutable entity with `id`, `title`, `description`, `estimatedHours`, `state`, `prerequisiteIds`, `resources` (`List<SkillResource>`), `keyTopics`, `quizQuestions`. Getter `bool isUnlocked(Map<String, SkillNode> lookup)`.
- `SkillRoadmap`: Immutable entity with `id`, `sessionId`, `targetSkill`, `targetRole`, `nodes` (`Map<String, SkillNode>`), `createdAt`, `updatedAt`. Methods: `copyWithNodeState(...)`, `calculateProgress()`.
- `SkillSession`: Immutable entity with `id`, `title`, `targetRole`, `weeklyHourBudget`, `experienceLevel`, `webSearchEnabled`, `roadmap`, `createdAt`, `updatedAt`.
- `DagUtils`: `hasCycle`, `getTopologicalSort`, `validateAcyclic`, `getOrphanPrerequisiteIds`.

### Isar Storage Contract
- `SkillSessionIsar`: `@collection` with fast-hashed `id` (int), `sessionId` (String `@Index(unique: true)`), title, targetRole, weeklyHourBudget, experienceLevel, webSearchEnabled, createdAt, updatedAt, `roadmap` (`SkillRoadmapIsar?`).
- `SkillRoadmapIsar`: `@embedded` schema holding roadmap metadata and embedded/JSON node representations.

### Riverpod Application State
- `SkillSessionNotifier`: State notifier managing active sessions, listing sessions, switching session, creating session, deleting session.
- `SkillRoadmapNotifier`: State notifier managing active roadmap, updating node state (`mutatingNodeState`), unlocking downstream nodes, running quiz/grind, refreshing resources.

## Code Layout
- `lib/features/skill_builder/domain/entities/node_state.dart` (DONE)
- `lib/features/skill_builder/domain/entities/skill_resource.dart` (DONE)
- `lib/features/skill_builder/domain/entities/skill_quiz_question.dart` (DONE)
- `lib/features/skill_builder/domain/entities/skill_node.dart` (DONE)
- `lib/features/skill_builder/domain/entities/skill_roadmap.dart` (DONE)
- `lib/features/skill_builder/domain/entities/skill_session.dart` (DONE)
- `lib/features/skill_builder/domain/utils/dag_utils.dart` (DONE)
- `lib/features/skill_builder/data/models/skill_session_isar.dart`
- `lib/features/skill_builder/data/models/skill_roadmap_isar.dart`
- `lib/features/skill_builder/data/models/skill_node_isar.dart`
- `lib/features/skill_builder/data/repositories/tavily_search_adapter.dart`
- `lib/features/skill_builder/application/notifiers/skill_roadmap_notifier.dart`
- `lib/features/skill_builder/application/notifiers/skill_session_notifier.dart`
- `lib/features/skill_builder/presentation/screens/skill_builder_screen.dart`
- `lib/features/skill_builder/presentation/screens/skill_builder_wizard.dart`
- `lib/features/skill_builder/presentation/widgets/skill_dag_view.dart`
- `lib/features/skill_builder/presentation/widgets/node_details_modal.dart`
- `lib/features/skill_builder/presentation/widgets/quiz_grind_modal.dart`
