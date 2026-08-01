# Technical Specification & Feature Inventory: Skill Builder Agent

> **Project**: CareerCraft AI (CCAI)  
> **Workspace**: `D:\Projects\CCAI\app`  
> **Author**: Technical Spec Miner  
> **Date**: 2026-08-01  
> **Status**: Comprehensive Technical Specification & Analysis  

---

## 1. Executive Summary & Core Objective

The **Skill Builder Agent** is a production-grade, AI-powered feature in CareerCraft AI designed to provide personalized, **Directed Acyclic Graph (DAG)** skill learning roadmaps. It seamlessly links with Career Path generation, enriches learning nodes using **Tavily Web Search** for real-time documentation and tutorial grounding, and relies on **Isar NoSQL** local storage for transactional state persistence across app restarts.

Key Architectural Principles:
1. **DAG Prerequisite Enforcement**: Skills follow strict dependency graphs (e.g. *Async & Isolates* must precede *Riverpod Architecture*).
2. **Zero-Friction Context Transfer**: Transfers Career DNA, target role, skill gap analysis, and pacing preferences from active Career Path sessions.
3. **Real-Time Web Grounding & Graceful Fallback**: Queries Tavily API for current Flutter/Dart/tech stack resources, falling back to static LLM knowledge if offline or search-disabled.
4. **Interactive Quiz Grounding**: Node completion requires or offers an interactive AI-driven competency check (`SkillQuizModal`).
5. **Immutable Riverpod State & Isar Persistence**: Multi-session management with full history, versioning, and state stream reactivity.

---

## 2. Features Discovered & Technical Requirements Inventory

Below is the exhaustive inventory of all discovered features, required behaviors, input/output schemas, and error handling specifications extracted from `ORIGINAL_REQUEST.md`, `docs/skill_builder_spec_sheet.md`, and the existing CCAI codebase architecture.

### Features Discovered

| # | Category | Feature | Description | Inputs | Outputs | Error Behavior | Discovered Via |
|---|----------|---------|-------------|--------|---------|----------------|----------------|
| F-01 | Synergy | Career Path Handoff | Seamless transition from completed Career Path to Skill Builder with context inheritance. | Active `CareerDNA`, target role, skill gaps, pacing prefs | Prefilled `SkillClarificationConfig` | Falls back to default wizard if `CareerDNA` is missing or null. | `ORIGINAL_REQUEST.md` (R1), `spec_sheet.md` |
| F-02 | Synergy / UI | Clarification Wizard | Multi-step input form for missing user parameters (focus skill, weekly hours, experience level, web search toggle). | Target skill, weekly budget (hrs), experience level, `enableWebSearch` bool | Validated `SkillClarificationConfig` object | Inline validation error when required fields are empty or weekly hours < 1. | `ORIGINAL_REQUEST.md` (R1), `spec_sheet.md` |
| F-03 | DAG Engine | DAG Skill Graph Generation | Synthesizes a structured DAG with strict prerequisite dependencies via `AIProviderClient`. | `SkillClarificationConfig`, optional web search evidence | Validated `SkillRoadmap` entity with `SkillNode` DAG structure | Retries prompt or falls back to basic deterministic node tree on JSON parse error. | `ORIGINAL_REQUEST.md` (R2), `spec_sheet.md` |
| F-04 | DAG Engine | Interactive Node State Mutations | Manages individual node states (`notStarted`, `inProgress`, `completed`, `skipped`, `locked`). | Node ID, Target state mutation command | Updated `SkillRoadmap` state stream, unlocked downstream dependent nodes | Prevents state transition to `completed` if prerequisites are not satisfied (`isUnlocked == false`). | `ORIGINAL_REQUEST.md` (R2), `spec_sheet.md` |
| F-05 | Assessment | Interactive Skill Grind/Quiz | Launches AI competency quiz modal on any unlocked skill node before or upon marking completed. | `SkillNode` context, target role | Quiz questions, user response evaluation, score/pass boolean | Logs error banner if AI generation fails; allows retry or manual override option. | `ORIGINAL_REQUEST.md` (R2), `spec_sheet.md` |
| F-06 | Web Grounding | Real-Time Tavily Resource Fetching | Queries live web docs, GitHub repositories, and tutorials for each node topic via `TavilySearchProvider`. | Node title, target tech query, limit (default 3-5) | `List<SkillResource>` (title, url, type, snippet) | Catches `DioException` / missing API key and returns empty resource list (graceful fallback). | `ORIGINAL_REQUEST.md` (R3), `spec_sheet.md` |
| F-07 | Web Grounding | Resilient Fallback Engine | Fallback execution when web search toggle is OFF or network/API key fails. | Prompt context, static LLM knowledge | Roadmap generated purely from model internal knowledge base | Standard `AIFailure` handling via snackbar/error container. | `ORIGINAL_REQUEST.md` (R3), `spec_sheet.md` |
| F-08 | Persistence | Isar Multi-Session Storage | Stores `SkillSessionIsar` and `SkillRoadmapIsar` in Isar local database. | `SkillSession`, `SkillRoadmap` entities | Persisted record in Isar collection | Transaction rollback on disk write error; throws database exception. | `ORIGINAL_REQUEST.md` (R4), `spec_sheet.md` |
| F-09 | Persistence | Session Management & Forking | List, switch, archive, and fork existing skill roadmap sessions. | `sessionId`, fork request | New `SkillSession` instance with copied node completion tree | Handles missing source session ID with error notification. | `ORIGINAL_REQUEST.md` (R4), `spec_sheet.md` |
| F-10 | UI / Navigation| HomeScreen Skill Card | Adds dedicated glassmorphic Skill Builder card to `HomeScreen` agent grid. | User tap event | Route navigation to `/skill-builder` | N/A | `ORIGINAL_REQUEST.md` (R5), `spec_sheet.md` |
| F-11 | UI / Navigation| Router & Navigation Integration | Defines `/skill-builder` and sub-routes in `AppRouter` with design-system navigation headers. | Route request | Screen widget tree rendering | Redirects to `/onboarding` if AI API keys are unconfigured. | `ORIGINAL_REQUEST.md` (R5), `spec_sheet.md` |
| F-12 | UI / Presentation | Visual Skill Tree View | Interactive DAG node visualizer with progress bar, dependency lines, status badges, and resource drawer. | `SkillRoadmap` state stream | Interactive visual graph layout | Highlights locked nodes; displays bottom sheet modal listing missing prerequisites when tapped. | `ORIGINAL_REQUEST.md` (R5), `spec_sheet.md` |
| F-13 | UI / Presentation | Skill Resource Drawer | Slide-out or modal drawer presenting live web resources for the selected node. | `SkillResource` list | External launcher link, resource cards | Web launch failure handled cleanly via snackbar. | `spec_sheet.md` |

---

## 3. Edge Cases & Boundary Conditions

| # | Feature | Input / Condition | Expected / Observed Behavior |
|---|---------|-------------------|-----------------------------|
| EC-01 | DAG Engine | AI response contains cyclical dependencies (e.g. A -> B -> C -> A) | `GenerateSkillRoadmapUseCase` validates DAG via `CycleDetector`. If a cycle is detected, topological ordering fails, cycle is broken or roadmap is re-prompted. |
| EC-02 | Context Handoff | User navigates from Career Path before completing any roadmap | Handoff CTA is hidden or opens wizard with blank fields for manual entry. |
| EC-03 | Web Search | Tavily API Key missing, quota exceeded (429), or network offline | `TavilySearchProvider` logs warning, returns empty resource list; use case continues using offline LLM knowledge without crashing. |
| EC-04 | Node Mutation | User attempts to force complete a node whose prerequisite nodes are `notStarted` | System rejects state mutation, retains `locked` state, and displays prerequisite modal warning. |
| EC-05 | Session Fork | User forks a session with 100% completed nodes | Forked session duplicates full node tree with completion states intact, establishing a new independent session lineage. |
| EC-06 | Persistence | App killed mid-generation while waiting for AI provider response | Isar state remains unchanged; reopening app restores previous valid session state; user can re-trigger generation. |
| EC-07 | Theme Consistency | User toggles light/dark mode during active skill quiz | All modal components re-render seamlessly consuming `Theme.of(context)` and `CcaiThemeExtension` tokens. |

---

## 4. Data Models & Interface Contracts Inventory

### 4.1 Pure Domain Entities

#### `SkillNode` (`lib/features/skill_builder/domain/entities/skill_node.dart`)
```dart
class SkillNode {
  final String id;
  final String title;
  final String description;
  final List<String> prerequisiteIds;
  final int estimatedHours;
  final NodeCompletionState status; // notStarted, inProgress, completed, skipped, locked
  final List<SkillResource> resources;
  final DateTime? completedAt;

  const SkillNode({
    required this.id,
    required this.title,
    required this.description,
    required this.prerequisiteIds,
    required this.estimatedHours,
    this.status = NodeCompletionState.notStarted,
    this.resources = const [],
    this.completedAt,
  });

  bool isUnlocked(Map<String, SkillNode> nodeLookup) {
    if (prerequisiteIds.isEmpty) return true;
    return prerequisiteIds.every((id) {
      final prereq = nodeLookup[id];
      return prereq != null && 
          (prereq.status == NodeCompletionState.completed || 
           prereq.status == NodeCompletionState.skipped);
    });
  }

  SkillNode copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? prerequisiteIds,
    int? estimatedHours,
    NodeCompletionState? status,
    List<SkillResource>? resources,
    DateTime? completedAt,
  });
}
```

#### `SkillResource` (`lib/features/skill_builder/domain/entities/skill_resource.dart`)
```dart
class SkillResource {
  final String title;
  final String url;
  final String type; // documentation, github, tutorial, article
  final String? snippet;

  const SkillResource({
    required this.title,
    required this.url,
    required this.type,
    this.snippet,
  });
}
```

#### `SkillRoadmap` (`lib/features/skill_builder/domain/entities/skill_roadmap.dart`)
```dart
class SkillRoadmap {
  final String id;
  final String sessionId;
  final String skillName;
  final String targetRole;
  final List<SkillNode> nodes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SkillRoadmap({
    required this.id,
    required this.sessionId,
    required this.skillName,
    required this.targetRole,
    required this.nodes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, SkillNode> get nodeLookup => {for (final n in nodes) n.id: n};

  int get totalHours => nodes.fold(0, (sum, n) => sum + n.estimatedHours);
  
  int get completedHours => nodes
      .where((n) => n.status == NodeCompletionState.completed)
      .fold(0, (sum, n) => sum + n.estimatedHours);

  double get progressPercentage {
    if (nodes.isEmpty) return 0.0;
    final completedCount = nodes.where((n) => 
        n.status == NodeCompletionState.completed || 
        n.status == NodeCompletionState.skipped).length;
    return completedCount / nodes.length;
  }
}
```

#### `SkillSession` (`lib/features/skill_builder/domain/entities/skill_session.dart`)
```dart
class SkillSession {
  final String id;
  final String title;
  final String targetSkill;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isArchived;
  final String? parentSessionId;

  const SkillSession({
    required this.id,
    required this.title,
    required this.targetSkill,
    required this.createdAt,
    required this.updatedAt,
    this.isArchived = false,
    this.parentSessionId,
  });
}
```

---

### 4.2 Isar Data Models & Serialization

#### `SkillSessionIsar` (`lib/features/skill_builder/data/models/skill_session_isar.dart`)
```dart
@collection
class SkillSessionIsar {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String sessionId;

  late String title;
  late String targetSkill;
  late DateTime createdAt;
  late DateTime updatedAt;
  late bool isArchived;
  String? parentSessionId;

  static SkillSessionIsar fromEntity(SkillSession entity, int fastHashId) {
    return SkillSessionIsar()
      ..id = fastHashId
      ..sessionId = entity.id
      ..title = entity.title
      ..targetSkill = entity.targetSkill
      ..createdAt = entity.createdAt
      ..updatedAt = entity.updatedAt
      ..isArchived = entity.isArchived
      ..parentSessionId = entity.parentSessionId;
  }

  SkillSession toEntity() {
    return SkillSession(
      id: sessionId,
      title: title,
      targetSkill: targetSkill,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isArchived: isArchived,
      parentSessionId: parentSessionId,
    );
  }
}
```

#### `SkillRoadmapIsar` (`lib/features/skill_builder/data/models/skill_roadmap_isar.dart`)
```dart
@collection
class SkillRoadmapIsar {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String roadmapId;

  late String sessionId;
  late String skillName;
  late String targetRole;
  late String nodesJson; // JSON serialized List<SkillNode>
  late DateTime createdAt;
  late DateTime updatedAt;

  static SkillRoadmapIsar fromEntity(SkillRoadmap entity, int fastHashId) {
    return SkillRoadmapIsar()
      ..id = fastHashId
      ..roadmapId = entity.id
      ..sessionId = entity.sessionId
      ..skillName = entity.skillName
      ..targetRole = entity.targetRole
      ..nodesJson = jsonEncode(entity.nodes.map((n) => n.toJson()).toList())
      ..createdAt = entity.createdAt
      ..updatedAt = entity.updatedAt;
  }

  SkillRoadmap toEntity() {
    final List decoded = jsonDecode(nodesJson);
    final nodes = decoded.map((e) => SkillNode.fromJson(e as Map<String, dynamic>)).toList();
    return SkillRoadmap(
      id: roadmapId,
      sessionId: sessionId,
      skillName: skillName,
      targetRole: targetRole,
      nodes: nodes,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
```

---

### 4.3 AI JSON Schema Contract

Prompt to `AIProviderClient`:
```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "type": "object",
  "required": ["skillName", "targetRole", "nodes"],
  "properties": {
    "skillName": { "type": "string" },
    "targetRole": { "type": "string" },
    "nodes": {
      "type": "array",
      "items": {
        "type": "object",
        "required": ["id", "title", "description", "prerequisiteIds", "estimatedHours", "resources"],
        "properties": {
          "id": { "type": "string" },
          "title": { "type": "string" },
          "description": { "type": "string" },
          "prerequisiteIds": {
            "type": "array",
            "items": { "type": "string" }
          },
          "estimatedHours": { "type": "integer" },
          "resources": {
            "type": "array",
            "items": {
              "type": "object",
              "required": ["title", "url", "type"],
              "properties": {
                "title": { "type": "string" },
                "url": { "type": "string" },
                "type": { "type": "string" },
                "snippet": { "type": "string" }
              }
            }
          }
        }
      }
    }
  }
}
```

---

## 5. State Mutations & Application Flow

### 5.1 `SkillRoadmapNotifier` State Machine

```dart
class SkillRoadmapState {
  final SkillRoadmap? roadmap;
  final bool isLoading;
  final String? error;
  final String? activeNodeId;

  const SkillRoadmapState({
    this.roadmap,
    this.isLoading = false,
    this.error,
    this.activeNodeId,
  });
}
```

Mutations & Actions:
1. `loadRoadmap(String sessionId)`: Fetches roadmap for `sessionId` from `IsarStorageRepository`.
2. `generateRoadmap(SkillClarificationConfig config)`: Calls `GenerateSkillRoadmapUseCase`, updates state, persists to Isar.
3. `updateNodeStatus(String nodeId, NodeCompletionState status)`:
   - Checks if `isUnlocked(nodeLookup)` is true for target status = `completed`.
   - Mutates node state in `SkillRoadmap.nodes`.
   - Re-evaluates downstream node unlocked statuses.
   - Saves updated roadmap to Isar.
4. `forkSession()`: Creates duplicate session & roadmap with new session ID.

---

## 6. Layer-by-Layer Architectural Mapping

```
lib/features/skill_builder/
├── domain/
│   ├── entities/
│   │   ├── skill_node.dart
│   │   ├── skill_resource.dart
│   │   ├── skill_roadmap.dart
│   │   └── skill_session.dart
│   └── services/
│       └── dag_validator.dart
├── data/
│   ├── models/
│   │   ├── skill_session_isar.dart
│   │   ├── skill_session_isar.g.dart
│   │   ├── skill_roadmap_isar.dart
│   │   └── skill_roadmap_isar.g.dart
│   ├── prompts/
│   │   └── skill_roadmap_prompt.dart
│   └── repositories/
│       └── skill_builder_repository.dart
├── application/
│   ├── generate_skill_roadmap_use_case.dart
│   └── skill_session_notifier.dart
├── presentation/
│   ├── providers/
│   │   └── skill_roadmap_notifier.dart
│   ├── screens/
│   │   ├── skill_builder_screen.dart
│   │   └── skill_builder_wizard_screen.dart
│   └── widgets/
│       ├── skill_tree_view.dart
│       ├── skill_node_card.dart
│       ├── skill_resource_drawer.dart
│       └── skill_quiz_modal.dart
```

---

## 7. Explicit Dependencies Matrix

| Component | Depends On | Scope / Lifecycle | Purpose |
|---|---|---|---|
| `GenerateSkillRoadmapUseCase` | `AIProviderClient`, `TavilySearchProvider`, `IsarStorageRepository` | Lazy Singleton | Orchestrates prompt generation, web search enrichment, and storage |
| `SkillRoadmapNotifier` | `GenerateSkillRoadmapUseCase`, `IsarStorageRepository` | StateNotifier / Notifier | Reactive UI state stream for DAG roadmap |
| `SkillSessionNotifier` | `IsarStorageRepository` | StateNotifier / Notifier | Multi-session manager |
| `SkillBuilderScreen` | `SkillRoadmapNotifier`, `AppTheme`, `GoRouter` | Presentation ConsumerWidget | Main DAG tree UI render |
| `HomeScreen` (Modify) | `GoRouter`, `_FeatureCard` | Presentation Widget | Skill Builder launch card |
| `InterviewScreen` (Modify) | `GoRouter`, `InterviewController` | Presentation Widget | Career Path -> Skill Builder Handoff CTA |
| `AppRouter` (Modify) | `GoRouter`, `SkillBuilderScreen` | Global Router Provider | Adds `/skill-builder` route |

---

## 8. Exhaustive Test Scenario Blueprint

### 8.1 Unit Tests (`test/features/skill_builder/unit/`)
1. **`skill_node_test.dart`**:
   - Verify `isUnlocked` returns true when `prerequisiteIds` is empty.
   - Verify `isUnlocked` returns false when prerequisite nodes are `notStarted` or `inProgress`.
   - Verify `isUnlocked` returns true when all prerequisite nodes are `completed` or `skipped`.
2. **`skill_roadmap_test.dart`**:
   - Verify `progressPercentage` calculation with 0, partial, and 100% completion.
   - Verify `totalHours` and `completedHours` aggregations.
3. **`generate_skill_roadmap_use_case_test.dart`**:
   - Mock `AIProviderClient` and `TavilySearchProvider`.
   - Test roadmap generation with web search enabled (Tavily returned items appended to resources).
   - Test roadmap generation when web search fails (graceful fallback to static resources).
   - Test cycle detection handling when LLM returns cyclic prerequisites.
4. **`skill_roadmap_notifier_test.dart`**:
   - Test `loadRoadmap` populates state correctly.
   - Test `updateNodeStatus` unlocks downstream nodes automatically.
   - Test `updateNodeStatus` fails gracefully when trying to complete a locked node.

### 8.2 Integration Tests (`test/features/skill_builder/integration/`)
1. **`skill_isar_storage_test.dart`**:
   - Open in-memory Isar instance with `SkillSessionIsarSchema` and `SkillRoadmapIsarSchema`.
   - Save and read `SkillSession` and `SkillRoadmap`.
   - Test session deletion, archiving, and forking transactions.

### 8.3 Widget Tests (`test/features/skill_builder/presentation/`)
1. **`skill_builder_screen_test.dart`**:
   - Render `SkillBuilderScreen` with mock roadmap state.
   - Verify progress bar percentage displays accurately.
   - Tap locked node -> verify prerequisite bottom sheet appears.
   - Tap unlocked node -> verify detail modal / quiz modal opens.
2. **`skill_builder_wizard_test.dart`**:
   - Fill out wizard form parameters and submit -> verify `GenerateSkillRoadmapUseCase` called with correct config.
3. **`career_path_handoff_widget_test.dart`**:
   - Render completed `InterviewScreen` / `CareerPathScreen` -> verify *"Generate Targeted Skill Path for [Role]"* CTA button is rendered and navigates to `/skill-builder`.

---

## 9. Verification & Quality Gates

The implementation must strictly comply with CCAI Quality Gates:
```bash
flutter analyze   # 0 warnings / 0 errors
dart analyze      # 0 warnings / 0 errors
flutter test      # 100% tests passing
```
