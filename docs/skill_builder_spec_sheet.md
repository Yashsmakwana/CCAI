# Skill Builder Agent — Technical Specification Sheet

> **Target Repository**: `D:\Projects\CCAI\app`  
> **Status**: Production-Grade Specification Sheet  
> **Purpose**: Definitive technical reference for multi-agent implementation of Skill Builder Agent.

---

## Executive Architectural Rationale (WHY)

1. **DAG (Directed Acyclic Graph) vs. Linear Lists**:
   - *Why*: Complex technical skills (e.g. Flutter, Distributed Systems) have hard prerequisites. A linear list fails to represent dependency ordering. A DAG ensures learners build foundational concepts before tackling dependent topics.
2. **Context-Aware Career Path Handoff**:
   - *Why*: User friction is the #1 cause of abandonment. Transferring Career DNA, target role, and gap analysis from Career Path Generator directly into Skill Builder eliminates redundant input steps.
3. **Real-Time Tavily Web Grounding**:
   - *Why*: Tech frameworks evolve fast (e.g. Flutter 3.29, Riverpod 2.5). Static LLM knowledge returns outdated links. Tavily search ensures live documentation, top GitHub repos, and recent video tutorials.
4. **Isar Persistent Multi-Session State**:
   - *Why*: Learners track progress over weeks. In-memory state gets wiped on app restart. Isar provides high-performance local NoSQL persistence with transactional safety.

---

## System Architecture & Data Flow

```mermaid
graph TD
    subgraph UI Layer
        HS[HomeScreen / Sidebar] -->|Navigate| SBS[SkillBuilderScreen]
        CP[CareerPath InterviewScreen] -->|Handoff CTA| SBW[SkillBuilderWizard]
    end

    subgraph Application & State Layer
        SBW -->|Submit Config| GSU[GenerateSkillRoadmapUseCase]
        GSU -->|Tavily Query| TPS[TavilySearchProvider]
        GSU -->|Structured Prompt| AIC[AIProviderClient]
        AIC -->|Raw JSON DAG| GSU
        GSU -->|Parsed Entity| SRN[SkillRoadmapNotifier]
        SRN -->|Mutate State| SSN[SkillSessionNotifier]
    end

    subgraph Data & Storage Layer
        SRN -->|Save Txn| ISR[IsarStorageRepository]
        ISR -->|Local Storage| ISAR[(Isar DB)]
    end
```

---

## Detailed File Implementation Matrix

| File Path (WHERE) | Implementation Target (WHAT) | Rationale & Trade-offs (WHY) |
|---|---|---|
| `lib/features/skill_builder/domain/entities/skill_node.dart` | [NEW] `SkillNode` & `SkillResource` immutable domain entities | Decouples pure business logic from Isar/JSON serialization. Enforces DAG prerequisite checks (`isUnlocked`). |
| `lib/features/skill_builder/domain/entities/skill_roadmap.dart` | [NEW] `SkillRoadmap` domain entity wrapping node map & completion metrics | Serves as the single source of truth for DAG node traversal and completion calculations. |
| `lib/features/skill_builder/data/models/skill_session_isar.dart` | [NEW] `SkillSessionIsar` collection model for Isar | Persists session metadata (`id`, `title`, `feature`, `createdAt`, `updatedAt`, `isArchived`). |
| `lib/features/skill_builder/data/models/skill_roadmap_isar.dart` | [NEW] `SkillRoadmapIsar` collection model | Stores serialized node status and completion tree in local Isar storage. |
| `lib/features/skill_builder/application/generate_skill_roadmap_use_case.dart` | [NEW] `GenerateSkillRoadmapUseCase` orchestrator | Combines AI generation + Tavily web search enrichment into a single atomic use case. |
| `lib/features/skill_builder/presentation/providers/skill_roadmap_notifier.dart` | [NEW] `SkillRoadmapNotifier` Riverpod notifier | Manages immutable state updates for node completion, DAG unlocking, and session forking. |
| `lib/features/skill_builder/presentation/screens/skill_builder_screen.dart` | [NEW] `SkillBuilderScreen` main view | Renders interactive DAG tree with glassmorphism, progress bar, node status badges, and resource drawer. |
| `lib/features/skill_builder/presentation/widgets/skill_quiz_modal.dart` | [NEW] `SkillQuizModal` widget | Interactive AI competency check before allowing node completion. |
| `lib/features/home/presentation/home_screen.dart` | [MODIFY] `_FeatureCard` list on Home Screen | Exposes Skill Builder Agent card on app landing screen. |
| `lib/features/career_path/presentation/interview_screen.dart` | [MODIFY] Roadmap completion section | Adds *"Generate Skill Path for [Role]"* CTA button forwarding active Career Path context. |
| `lib/core/router/app_router.dart` | [MODIFY] Route definitions | Adds `/skill-builder` route with smooth page transition. |

---

## AI JSON DAG Schema Contract

`AIProviderClient` will be prompted to return a strictly valid JSON matching this schema:

```json
{
  "skillName": "Flutter & Dart Architecture",
  "targetRole": "Senior Mobile Engineer",
  "nodes": [
    {
      "id": "node_1",
      "title": "Async Dart & Isolates",
      "description": "Master Future, Stream, and background isolate processing in Dart.",
      "prerequisiteIds": [],
      "estimatedHours": 8,
      "resources": [
        {
          "title": "Official Dart Concurrency Guide",
          "url": "https://dart.dev/language/concurrency",
          "type": "documentation"
        }
      ]
    },
    {
      "id": "node_2",
      "title": "Riverpod 2.x Architecture",
      "description": "Implement reactive state management using AsyncNotifierProvider.",
      "prerequisiteIds": ["node_1"],
      "estimatedHours": 12,
      "resources": [
        {
          "title": "Riverpod 2.x Official Docs",
          "url": "https://riverpod.dev",
          "type": "documentation"
        }
      ]
    }
  ]
}
```

---

## Verification & Quality Gates

Before claiming completion, the implementation MUST pass all 3 verification gates:

```bash
flutter analyze   # Gate 1: Must exit 0 with 0 issues found
dart analyze      # Gate 2: Must exit 0 with 0 issues found
flutter test      # Gate 3: Must exit 0 with 100% test pass rate
```
