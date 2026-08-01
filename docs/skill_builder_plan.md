# Implementation Plan — Skill Builder Agent

> **Target Repository**: `D:\Projects\CCAI\app`  
> **Goal**: Add a production-grade **Skill Builder Agent** module offering personalized, DAG-based skill learning roadmaps, seamlessly linked with Career Path generation, backed by Tavily Web Search grounding, and stored in Isar local persistence.

---

## User Review Required

> [!IMPORTANT]
> - **Career Path <-> Skill Builder Link**: Generating a Career Path will now surface a direct CTA button to generate a corresponding Skill Path. Context (Career DNA, target role, skill gaps) is automatically forwarded.
> - **DAG Prerequisite Graph**: Skill nodes strictly enforce directed prerequisite dependencies (e.g. *Async Dart* must be completed before *Riverpod Architecture*).
> - **Isar Models**: Introduces two new Isar models (`SkillSessionIsar` & `SkillRoadmapIsar`) in `lib/features/skill_builder/data/models/`.

---

## Architecture & Component Breakdown

```mermaid
graph TD
    CP[Career Path Feature] -->|Handoff Context| SBW[Skill Builder Wizard]
    SBW -->|Tavily Deep Search| TPS[TavilySearchProvider]
    SBW -->|Prompt Generation| AIC[AIProviderClient]
    AIC -->|JSON DAG Schema| SBN[SkillRoadmapNotifier]
    SBN -->|Persist| ISR[IsarStorageRepository]
    SBN -->|UI Stream| SBS[SkillBuilderScreen]
```

---

## Proposed Changes

### Component 1: Domain Entities & Models
#### [NEW] `lib/features/skill_builder/domain/entities/skill_node.dart`
- Models individual skill nodes with `id`, `title`, `description`, `prerequisiteIds`, `status` (`notStarted`, `inProgress`, `completed`, `skipped`), and `resources` (`url`, `title`, `type`).

#### [NEW] `lib/features/skill_builder/domain/entities/skill_roadmap.dart`
- Wraps the full DAG graph with nodes, completion percentage, target skill/role, and weekly hour budget.

#### [NEW] `lib/features/skill_builder/data/models/skill_session_isar.dart`
- Isar collection schema for persisting skill sessions, timestamping, archiving, and active session tracking.

---

### Component 2: Application Notifiers & Use Cases
#### [NEW] `lib/features/skill_builder/application/generate_skill_roadmap_use_case.dart`
- Invokes `AIProviderClient` + `TavilySearchProvider` to construct a validated JSON DAG skill roadmap.

#### [NEW] `lib/features/skill_builder/presentation/providers/skill_roadmap_notifier.dart`
- Manages DAG node completion state mutations, node locking/unlocking logic, session forking, and Isar sync.

---

### Component 3: Presentation Screens & Widgets
#### [NEW] `lib/features/skill_builder/presentation/screens/skill_builder_screen.dart`
- Renders the interactive DAG skill tree with node status icons, prerequisite connectors, progress bar, and resource drawer.

#### [NEW] `lib/features/skill_builder/presentation/widgets/skill_quiz_modal.dart`
- Interactive AI quiz modal to verify skill node mastery before unlocking downstream nodes.

#### [MODIFY] `lib/features/home/presentation/home_screen.dart`
- Adds a glassmorphic **Skill Builder Agent** feature card leading to `/skill-builder`.

#### [MODIFY] `lib/features/career_path/presentation/interview_screen.dart`
- Adds the *"Generate Skill Path for this Career Goal"* CTA button upon roadmap completion.

---

## Verification Plan

### Automated Verification
```bash
flutter analyze   # Target: 0 issues
dart analyze      # Target: 0 issues
flutter test      # Target: 100% pass (97 existing + new skill builder unit/widget tests)
```

### Manual Verification
1. Navigate to `/skill-builder` from Home Screen.
2. Complete Career Path -> verify CTA forwards target role and skill gaps cleanly.
3. Mark a prerequisite skill node as completed -> verify downstream nodes automatically unlock.
4. Restart app -> verify skill roadmap state persists from Isar storage.
