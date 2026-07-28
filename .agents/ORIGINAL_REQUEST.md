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


## Follow-up — 2026-07-14T15:29:30Z

Perform the actual source code implementation of the approved UI Overhaul design spec for the CareerCraft AI MVP.

Working directory: D:\Projects\CCAI
Integrity mode: development

## Requirements

### R1. Leet Speak Character Shifter Widget
1. Create a stateful widget `LeetShifterText` inside `app/lib/features/career_path/presentation/leet_shifter_text.dart`.
2. Implements a character decryption look by shifting target characters to Leet-speak analogs (`A`->`4`, `E`->`3`, `I`->`1`/`|`, `O`->`0`, `S`->`5`/`$`, `T`->`7`/`+`) with 30% probability on an 80ms timer interval.
3. Appends an emerald green blinking block cursor `_` at the end of the text (blinking every 500ms).
4. Integrate `LeetShifterText` in place of the standard "thinking..." loading text in `InterviewScreen` when `state.isLoading` is true.

### R2. Welcome Onboarding Screen & Typewriter Animation
1. Create a stateful widget `OnboardingScreen` inside `app/lib/features/career_path/presentation/onboarding_screen.dart`.
2. Implement typewriter splash animations:
   - Intro: Type `"Welcome to CCAI"` -> pause 900ms -> erase -> pause 300ms -> type `"Let's get you started"` -> pause 1200ms -> cross-fade transition to Step 1.
   - Outro: Type `"That's all, Here you go."` -> pause 1200ms -> transition to Chat/Roadmap screen.
3. Implement step-by-step setup forms:
   - Step 1: Provider selection dropdown.
   - Step 2: Model name text input.
   - Step 3: API Key obscured text input with inline `"show"`/`"hide"` mask toggle button.
4. On step 3 finish, call `aiSettingsControllerProvider.notifier.testAndSave(apiKey)` to save settings. On success, route to outro splash, then redirect to `/`.

### R3. Router & Widget Test Configurations
1. Update `app/lib/core/router/app_router.dart` initial redirect: if `aiConfigStateProvider` is empty, redirect unconfigured states to `/onboarding`. Add `/onboarding` route mapping.
2. Update `app/test/widget_test.dart` to expect redirection to `OnboardingScreen` instead of `AiSettingsScreen` when config is null.
3. Write widget tests for `LeetShifterText` and `OnboardingScreen` to verify basic rendering.

## Acceptance Criteria

### Execution & Verification
- [ ] LeetShifterText widget compiles and animates successfully.
- [ ] OnboardingScreen splash typewriter animation runs, steps save configuration, and transitions smoothly.
- [ ] App router redirects unconfigured states to `/onboarding`.
- [ ] `dart analyze` has zero errors and warnings (excluding deprecated API warnings).
- [ ] `flutter test` completes successfully, passing all 44 tests.
- [ ] `flutter build apk --debug` builds successfully.

## Follow-up — 2026-07-17T20:58:30Z

Conduct a comprehensive, cross-functional engineering design review of the CareerCraft AI codebase.

Working directory: D:\Projects\CCAI
Integrity mode: development

## Rationale & Preferences
- Prioritize: The entire codebase (Architecture, Deep Research, State, UI/UX, and Testing)
- Tone & Severity: Aggressively critical (challenge boundaries, abstractions, and decisions)

## Requirements

### R1. Cross-Functional Critique
Perform a comprehensive audit of the CareerCraft AI codebase and output a critical critique structured into the following 14 sections:

1. Executive Summary
- Overall health of the implementation.
- Overall architecture score (1-10).
- Major strengths and major weaknesses.

2. Architecture Audit
- Audit boundaries, layering, dependency direction, coupling, cohesion, abstractions, extensibility, future scalability.
- Challenge unnecessary abstractions and identify missing abstractions.

3. Data Model Review
- Review entities, DTOs, persistence, serialization, validation, normalization, future compatibility.
- Identify duplicated models and suggest simplifications.

4. Modularity Review
- Evaluate whether modules have single responsibility, low coupling, high cohesion, clear ownership. Identify modules to split/merge.

5. API Review
- Review public APIs for naming, consistency, ergonomics, future extensibility. Recommend cleaner interfaces.

6. UI / UX Review
- Audit hierarchy, spacing, typography, consistency, affordance, accessibility, empty states, loading states, error handling, responsiveness.
- Suggest opportunities for micro-animations, transitions, perceived performance, and interaction polish.

7. Performance Review
- Identify unnecessary rebuilds, inefficient state updates, redundant allocations, blocking operations, expensive rendering, and caching opportunities.

8. Testing Review
- Review testing strategy and recommend unit tests, widget tests, integration tests, CI improvements, and developer feedback improvements.

9. Maintainability Review
- Identify technical debt, duplicated logic, brittle code, hidden complexity, unclear ownership, and future maintenance risks.

10. Security & Reliability Review
- Review input validation, null safety, error handling, retry strategies, edge cases, and resilience.

11. Developer Experience Review
- Review folder organization, discoverability, documentation, onboarding, debugging, tooling, and workflows.

12. Challenge Assumptions
- Assume the implementation is wrong. Identify hidden assumptions, architectural risks, scaling problems, design smells, over-engineering, and under-engineering.

13. Refactoring Opportunities
- Rank opportunities by impact and effort, using priorities: Critical, High, Medium, Low.

14. Action Plan
- Produce a prioritized implementation roadmap. For each item include: reason, expected benefit, estimated effort, and risk.

## Acceptance Criteria

### Coverage & Verification
- [ ] The generated audit report covers all 14 requested sections in full.
- [ ] The critique cites specific files in the workspace directory (e.g. repositories, models, presentation screens) with concrete code evidence rather than generic advice.
- [ ] All recommendations are ranked by priority (Critical, High, Medium, Low) and mapped to execution complexity and architectural risk.

## Follow-up — 2026-07-28T20:21:59Z

Implement a centralized HomeScreen with navigation to three core features, a unified slim chat history sidebar with glitch-preview tooltips, and isolated in-place chat versioning (with archiving and UI forking) for the CareerCraft AI Flutter application.

Working directory: D:\Projects\CCAI
Integrity mode: development

## Requirements

### R1. Central HomeScreen Navigation
Replace the current immediate redirect to `InterviewScreen` with a new `HomeScreen` serving as the main hub. It must contain three prominent navigation options: Career Path Generator, Job Hunter, and Deep Research Agent.

### R2. Slim Chat History Sidebar
Implement a hidden-by-default, slim sidebar toggled via a top-left icon, available within each of the three feature screens. It must display a vertical list of icons representing isolated past chat sessions. Long-pressing an icon should apply a blur/glitch effect to the main screen and display a summary preview of that session.

### R3. In-Place Versioning & Forking
When a user personalizes a path, update the current path in-place without cluttering the sidebar. Provide a "Fork" UI button (🔀) to explicitly branch a chat into a new isolated session. The LLM context must remain isolated per session.

### R4. Version Archives
Implement a localized Archive button at the end of a generated path to view its specific version history, alongside a Global Archive section accessible from the HomeScreen to view all maintained versions across the app.

## Acceptance Criteria

### UI & Navigation Verification
- [ ] The app launches to the `HomeScreen` instead of immediately starting a career path chat.
- [ ] The slim sidebar toggles correctly and displays session icons.
- [ ] Long-pressing a sidebar icon triggers the glitch overlay and preview tooltip.

### State & Architecture Verification
- [ ] Forking duplicates a session in the state manager (Riverpod) and adds a new icon to the sidebar.
- [ ] Updating a path increments its version in-place without duplicating the sidebar icon.
- [ ] The app compiles cleanly and passes static analysis (`dart analyze`).




