# Original User Request

## 2026-08-01T20:09:23Z

<USER_REQUEST>
Build a production-grade **Skill Builder Agent** in CareerCraft AI (CCAI) that provides personalized, DAG-based skill learning roadmaps, seamlessly linked with Career Path generation, powered by Tavily Web Search for real-time resource grounding, and backed by Isar local storage persistence.

Working directory: D:\Projects\CCAI\app
Integrity mode: development

## Technical Reference & Specs
Refer to D:\Projects\CCAI\docs\skill_builder_spec_sheet.md for complete data contracts, file layout, and architecture rationale.

## Requirements

### R1. Seamless Career Path <-> Skill Builder Synergy
- **Career Path Handoff**: Upon completion of a Career Path roadmap, display a prominent CTA: *"Generate Targeted Skill Path for [Role]"*.
- **Context Transfer**: Inherit Career DNA, target role, skill gaps, and pacing preferences from the active Career Path session so the user doesn't re-type known data.
- **Clarification Wizard**: A streamlined multi-step form that only asks missing parameters (target skill/role focus, weekly hour budget, experience level, and real-time web search toggle).

### R2. DAG-Based Skill Graph & Adaptive Pacing Engine
- **Directed Acyclic Graph (DAG)**: Model skill roadmaps with explicit prerequisite dependencies (e.g., *Async & Isolates* required before *Riverpod Architecture*).
- **Interactive Node States**: Nodes support states (`notStarted`, `inProgress`, `completed`, `skipped`). Completing a node unlocks dependent downstream nodes.
- **Interactive Skill Grind/Quiz**: Allow users to trigger a quick AI quiz/interview on any skill node to test mastery before marking completed.

### R3. Tavily Web Search Grounding & Deep Resource Discovery
- **Real-Time Resource Fetching**: Integrate `TavilySearchProvider` to query live web documentation, top GitHub repos, official guides, and tutorials for each skill node.
- **Resilient Fallback**: Gracefully degrade to offline model knowledge if web search is disabled or network fails.

### R4. Isar Local Storage Persistence & Multi-Session Architecture
- **Isar Models & Schema**: Define `SkillSessionIsar` and `SkillRoadmapIsar` models supporting session creation, listing, switching, forking, archiving, and node state mutations.
- **Riverpod State Management**: Create `SkillSessionNotifier` and `SkillRoadmapNotifier` providing immutable state streams for UI components.

### R5. Modern Web/Desktop UI & Navigation
- **Home Screen Integration**: Add a dedicated, glassmorphic **Skill Builder** card on `HomeScreen` and sidebar entry in `ChatSidebar`.
- **Visual Skill Tree Presentation**: Render interactive DAG nodes with progress bars, resource links, prerequisite indicators, and completion badges.
- **Theme Consistency**: Strictly consume `AppTheme` colors (`accent`, `surface`, `border`, `fgMuted`) and `GoogleFonts.jetBrainsMono`.

## Acceptance Criteria

### 1. Architectural & Code Quality
- [ ] `flutter analyze` passes with 0 issues
- [ ] `dart analyze` passes with 0 issues
- [ ] Code follows CCAI's layer separation (`domain/entities`, `data/models`, `application/notifiers`, `presentation/screens`)

### 2. Feature & Functional Verification
- [ ] Navigating from a completed Career Path carries over context cleanly to Skill Builder.
- [ ] Generating a Skill Path with Tavily search enabled populates real-time learning resources.
- [ ] Completing a prerequisite node unlocks downstream dependent nodes in the DAG UI.
- [ ] Roadmaps persist across app restarts using Isar storage.

### 3. Automated Test Suite
- [ ] `flutter test` passes 100% with unit tests for `SkillRoadmapNotifier`, `SkillSessionIsar`, and widget tests for `SkillBuilderScreen`.

</USER_REQUEST>
