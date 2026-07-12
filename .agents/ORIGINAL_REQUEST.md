# Original User Request

## Initial Request — 2026-07-12T21:57:14Z

Perform a comprehensive codebase audit and produce a unified Day 4 implementation plan for the CareerCraft AI MVP without editing files.

Working directory: D:\Projects\CCAI
Integrity mode: development

## Requirements

### R1. Architecture / Integration Audit
Inspect current domain models, controllers, repositories, DI, routing, and persistence to design the minimal architecture for Day 4 without over-engineering.

### R2. AI / Node Expansion Design
Inspect the existing AI client and `AICoachRepository` to specify the structured contract for on-demand deep node expansion. Design retry/repair integration with the existing reliability pipeline.

### R3. Progression / Pacing System
Design deterministicCompletion states (LOCKED, UNLOCKED, COMPLETED). Integrate pacing inputs (`availableHoursPerWeek` and optional `targetDeadline`) to deterministically compute node durations without full roadmap regeneration.

### R4. UI / Interaction Flows
Inspect `CareerPathScreen` and routing. Design interaction models (tap unlocked → detail, tap locked → prerequisite info, complete node → state update).

### R5. Test / Adversarial Review
Review tests, race conditions, stale AI states, and integration risks. Address the stale AI error visible on the interview screen after restarting.

## Acceptance Criteria

### Audit & Plan Integration
- [ ] Integration of distinct findings from Architecture, AI, Progression, UI, and Test roles.
- [ ] Clean domain model changes, JSON contracts, and pacing algorithms documented.
- [ ] Recommended parallel execution file-ownership mappings.
- [ ] Exact, smallest fix for the stale AI error on restart.
- [ ] Final readiness declaration: `DAY_4_READINESS = GO | GO_WITH_CONDITIONS | NO_GO`.

## Follow-up — 2026-07-12T16:41:12Z

Perform a comprehensive codebase audit and produce a revised Day 4 implementation plan for the CareerCraft AI MVP without editing files.

Working directory: D:\Projects\CCAI
Integrity mode: development

## Requirements

### R1. Architecture / Integration Audit
Inspect current domain models, controllers, repositories, DI, routing, and persistence to design the minimal architecture for Day 4 without over-engineering.

### R2. AI / Node Expansion Design (Revised Contract)
Inspect the existing AI client and `AICoachRepository`. Specify the structured contract for on-demand deep node expansion.
- **URL Safeguard**: The LLM must NOT return any hallucinated `recommendedUrl` fields. Instead, it must generate a structured `searchQuery` string for every recommended resource (e.g. `"official Flutter Riverpod documentation"`).
- **Validation**: Implement a validation repair loop (up to 3 retries) using conversational history to correct JSON format/schema validation errors.

### R3. Progression & Pacing Systems (With Invariants & Calculations)
- **Pacing Flow & Preferences**: Define a concrete flow where users configure `PacingPreferences` (`availableHoursPerWeek` and optional `targetDeadline`) BEFORE tapping "Generate My Path", and allow adjustments from the roadmap view via a "Change Pace" dialog. Save these settings locally.
- **Topological & Cycle Checks**: Inspect `GenerateRoadmapUseCase` and reuse/extract its existing cycle-detection algorithm (`_rejectCycles`) instead of duplicating code.
- **Calculations & Fallbacks**: The roadmap skeleton nodes must hold `estimatedEffortHours` (integer) directly. The expanded node holds `refinedEffortHours` (integer) on-demand. The pacing calculations must use the structured helper: `effectiveEffort = refinedEffortHours ?? estimatedEffortHours`.
- **Node Completion Invariant**: Nodes must NOT automatically mark themselves as completed just because all check boxes are ticked. Completion requires:
  - All tasks completed
  - AND all milestones completed
  - AND the user explicitly confirms completion via a "Mark as Complete" action button.

### R4. UI / Interaction Flows
Inspect `CareerPathScreen` and routing. Design interaction models:
- Tap unlocked/completed -> Navigate to details sub-path `/node-details/:nodeId` (with checkbox toggles and "Mark as Complete" button).
- Tap locked -> Show modal bottom sheet stating prerequisite dependencies.
- Dim locked cards to `0.5` opacity with custom lock icons.

### R5. Test / Adversarial Review
Review tests, race conditions, stale AI states, and integration risks. Correct the stale AI error visible on the interview screen after restarts by verifying stored roadmap instances and incomplete history.

## Acceptance Criteria

### Audit & Plan Integration
- [ ] Integration of revised findings from Architecture, AI, Progression, UI, and Test roles.
- [ ] Pacing preferences persistence and UI flow designs included.
- [ ] Safe AI resource schemas (using search queries rather than URLs) specified.
- [ ] Exact reuse of the existing DFS cycle-detector logic described.
- [ ] Explicit user confirmation of node completion implemented in the progression algorithm.
- [ ] Recommended parallel execution file-ownership mappings.
- [ ] Exact, smallest fix for the stale AI error on restart.
- [ ] Final readiness declaration: `DAY_4_READINESS = GO | GO_WITH_CONDITIONS | NO_GO`.

## Follow-up — 2026-07-12T16:51:21Z

Perform the actual source code implementation of the approved Day 4 plan for the CareerCraft AI MVP.

Working directory: D:\Projects\CCAI
Integrity mode: development

## Requirements

### R1. Track A: Domain, Data, Storage & Cycle Detector
1. Implement the enum `NodeCompletionState` (`locked`, `unlocked`, `completed`).
2. Implement the value object `LearningResource` (`id`, `title`, `type`, `searchQuery`, `description`) to replace recommended URLs.
3. Implement `PacingPreferences` (`availableHoursPerWeek`, `targetDeadline`).
4. Upgrade `RoadmapNode` and `Roadmap` domain entities with structured completion maps, effort fields, and unlocking helpers.
5. Extract the existing cycle-detection algorithm (`_rejectCycles`) from `GenerateRoadmapUseCase` into a shared `CycleDetector` class at `lib/features/career_path/domain/utils/cycle_detector.dart`.
6. Update Isar models (`LearningResourceIsar`, `RoadmapNodeIsar`, `PacingPreferencesIsar`) and run build generator:
   `dart run build_runner build --delete-conflicting-outputs`

### R2. Track B: AI Contracts & Pacing Use Case
1. Define the prompt schema in `lib/features/career_path/data/ai/prompts/node_expansion_prompt.dart` that enforces search queries instead of URLs.
2. Implement the 3-attempt validation and repair loop inside `DefaultAICoachRepository.expandNodeDetail` with template fallback on exhaust.
3. Implement topological sort scheduling and intensity calculations in `CalculateRoadmapPacingUseCase`.

### R3. Track C: UI, Routes & Controller Bugfix
1. Update `InterviewController._init()` to resolve stale AI state on restarts and wrap in `mounted` check guards.
2. Add router sub-path mapping for `/node-details/:nodeId` in `app_router.dart`.
3. Implement card tap logic (tap unlocked/completed -> navigate, tap locked -> bottom sheet explanation) and styled locked cards at `0.5` opacity.
4. Implement the interactive `NodeDetailsScreen` (rendering lists, checkbox checklists, and a "Mark as Complete" confirmation button).
5. Implement `RoadmapNotifier` and `roadmapNotifierProvider` for unified state management.

## Acceptance Criteria

### Execution & Verification
- [ ] Source files edited correctly.
- [ ] No regression of existing features.
- [ ] Build runner generated code successfully.
- [ ] `flutter analyze` runs with zero issues.
- [ ] `flutter test` completes with 100% passing tests.
- [ ] `flutter build apk --debug` builds successfully.

