# Skill Builder Agent — High-Level Orchestration Plan

## Objective
Deliver the complete Skill Builder Agent feature for CareerCraft AI (CCAI) matching `docs/skill_builder_spec_sheet.md` and user requirements.

## Phases & Milestones

### Phase 0: Survey & Specification Mining
- Spawn 3 parallel subagents (2 Explorers + 1 Spec Miner) to survey:
  - `docs/skill_builder_spec_sheet.md`
  - Existing CCAI Flutter codebase in `D:\Projects\CCAI\app`
  - Existing Isar, Riverpod, and API provider patterns
- Produce `PROJECT.md` with Feature Inventory, Architecture, Interface Contracts, and Milestone Decomposition.

### Phase 1: Implementation Track (Milestone Decomposition)
1. **M1: Domain Models & Entities**
   - Freezed / JsonSerializable models for Skill, SkillNode, SkillRoadmap, SkillSession, Prerequisite.
2. **M2: Isar Data Layer & Persistence Schemas**
   - Isar collections for SkillSession, SkillRoadmap, SkillNode. Local DB service.
3. **M3: Tavily Search Provider & External API Integration**
   - Dio API client, search queries, resource enrichment, Tavily API service.
4. **M4: Riverpod Application State Notifiers**
   - SkillRoadmapNotifier, SkillSessionNotifier, state providers, dependency injection.
5. **M5: Presentation Screens, Widgets & DAG Skill Graph**
   - SkillBuilderScreen, DAG visualizer widget, Node Details modal, progress tracking UI.
6. **M6: Career Path Integration**
   - Connect Skill Builder Agent to main Career Path workflow & navigation.

### Phase 2: Dual Track E2E & Unit Testing Suite
- E2E Test Suite Creation: Tiers 1-4 (Feature, Boundary, Combination, Real-world).
- Verification Gates:
  - `SkillRoadmapNotifier` unit tests
  - `SkillSessionIsar` integration tests
  - `SkillBuilderScreen` widget tests
  - `flutter analyze` (0 issues)
  - `dart analyze` (0 issues)
  - `flutter test` (100% pass rate)

### Phase 3: Adversarial Hardening & Forensic Audit
- Tier 5 Adversarial testing & Forensic Audit (`teamwork_preview_auditor`) to ensure authentic implementation without facade/dummy code.
