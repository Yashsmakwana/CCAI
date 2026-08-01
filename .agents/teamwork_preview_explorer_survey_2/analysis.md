# Skill Builder Agent — Technical Specification & Data Contract Analysis

> **Agent**: Architecture Spec Explorer  
> **Workspace**: `D:\Projects\CCAI\.agents\teamwork_preview_explorer_survey_2`  
> **Target Repository**: `D:\Projects\CCAI\app`  
> **Date**: 2026-08-01  

---

## 1. Executive Architectural Overview & Rationale

The **Skill Builder Agent** is a core sub-system of CareerCraft AI (CCAI) designed to provide personalized, Directed Acyclic Graph (DAG) based skill roadmaps. It bridges macro career trajectory planning (Career Path Generator) with micro-learning mastery, real-time web-grounded resource discovery (Tavily Search), local NoSQL persistence (Isar DB), and interactive skill verification (AI Grind/Quiz).

### Core Design Rationale
1. **DAG Graph vs. Linear Lists**:
   - Technical learning is non-linear and dependency-bound. For instance, mastering *Riverpod 2.x Architecture* strictly requires foundational knowledge of *Async Dart & Isolates*.
   - A DAG structure guarantees topological sorting, ensuring prerequisites are unlocked sequentially while permitting parallel paths where topics are independent.
2. **Seamless Career Path Synergy & Context Transfer**:
   - Prevents re-entry friction by automatically inheriting target role, user proficiency, career DNA, and identified skill gaps when transitioning from the Career Path Generator into the Skill Builder Wizard.
3. **Real-Time Tavily Web Search Grounding**:
   - Technology documentation changes rapidly. Combining LLM graph synthesis with live Tavily web search yields verified, current documentation links, GitHub code repositories, and top tutorials.
4. **Isar Local Storage Multi-Session Architecture**:
   - Learning happens over weeks/months. Isar local storage provides zero-cost, high-performance offline persistence with transactional isolation, supporting session forking, archiving, and node completion state mutations.

---

## 2. Domain Entities & Data Models

All domain models reside in `lib/features/skill_builder/domain/entities/` and strictly contain immutable state without third-party serialization dependencies (decoupled from Isar/JSON annotations).

```
lib/features/skill_builder/domain/
├── entities/
│   ├── node_state.dart
│   ├── prerequisite.dart
│   ├── skill_resource.dart
│   ├── skill_node.dart
│   ├── skill_roadmap.dart
│   └── skill_session.dart
```

### 2.1 `NodeState` Enum (`node_state.dart`)
```dart
enum NodeState {
  notStarted,
  inProgress,
  completed,
  skipped;

  bool get isDone => this == NodeState.completed || this == NodeState.skipped;
}
```

### 2.2 `SkillResource` Entity (`skill_resource.dart`)
Immutable value object representing learning material associated with a node.
```dart
enum ResourceType { documentation, githubRepo, video, article, exercise }

class SkillResource {
  final String title;
  final String url;
  final ResourceType type;
  final String? snippet;
  final String source; // 'tavily' | 'ai_generated' | 'curated'

  const SkillResource({
    required this.title,
    required this.url,
    required this.type,
    this.snippet,
    this.source = 'tavily',
  });
}
```

### 2.3 `Prerequisite` & `SkillNode` Entity (`skill_node.dart`)
Represents an individual node in the DAG graph.
```dart
class SkillNode {
  final String id;
  final String title;
  final String description;
  final List<String> prerequisiteIds;
  final int estimatedHours;
  final NodeState status;
  final List<SkillResource> resources;
  final List<String> tasks;
  final Map<String, bool> taskCompletions;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final int? quizScore;

  const SkillNode({
    required this.id,
    required this.title,
    required this.description,
    this.prerequisiteIds = const [],
    this.estimatedHours = 5,
    this.status = NodeState.notStarted,
    this.resources = const [],
    this.tasks = const [],
    this.taskCompletions = const {},
    this.startedAt,
    this.completedAt,
    this.quizScore,
  });

  /// True if all prerequisite nodes have reached [completed] or [skipped] state.
  bool isUnlocked(Map<String, SkillNode> nodeMap) {
    if (prerequisiteIds.isEmpty) return true;
    return prerequisiteIds.every((id) {
      final preNode = nodeMap[id];
      return preNode != null && preNode.status.isDone;
    });
  }

  SkillNode copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? prerequisiteIds,
    int? estimatedHours,
    NodeState? status,
    List<SkillResource>? resources,
    List<String>? tasks,
    Map<String, bool>? taskCompletions,
    DateTime? startedAt,
    DateTime? completedAt,
    int? quizScore,
  }) {
    return SkillNode(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      prerequisiteIds: prerequisiteIds ?? this.prerequisiteIds,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      status: status ?? this.status,
      resources: resources ?? this.resources,
      tasks: tasks ?? this.tasks,
      taskCompletions: taskCompletions ?? this.taskCompletions,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      quizScore: quizScore ?? this.quizScore,
    );
  }
}
```

### 2.4 `SkillRoadmap` Aggregate Root (`skill_roadmap.dart`)
Aggregate root managing graph traversal, completion metric calculations, cycle detection, and topological sorting.
```dart
class SkillRoadmap {
  final String id;
  final String skillName;
  final String targetRole;
  final String summary;
  final Map<String, SkillNode> nodes;
  final int totalEstimatedHours;
  final int structuralVersion;

  const SkillRoadmap({
    required this.id,
    required this.skillName,
    required this.targetRole,
    required this.summary,
    required this.nodes,
    required this.totalEstimatedHours,
    this.structuralVersion = 1,
  });

  int get totalNodes => nodes.length;
  int get completedNodes => nodes.values.where((n) => n.status.isDone).length;
  double get progressPercentage => totalNodes == 0 ? 0.0 : (completedNodes / totalNodes);

  /// Validates graph acyclic guarantee via DFS cycle detection
  bool validateAcyclic() {
    final visited = <String, int>{}; // 0: unvisited, 1: visiting, 2: visited
    
    bool dfs(String nodeId) {
      visited[nodeId] = 1;
      final node = nodes[nodeId];
      if (node != null) {
        for (final preId in node.prerequisiteIds) {
          if (visited[preId] == 1) return false; // Cycle detected
          if (visited[preId] == 0 || visited[preId] == null) {
            if (!dfs(preId)) return false;
          }
        }
      }
      visited[nodeId] = 2;
      return true;
    }

    for (final nodeId in nodes.keys) {
      if ((visited[nodeId] ?? 0) == 0) {
        if (!dfs(nodeId)) return false;
      }
    }
    return true;
  }
}
```

### 2.5 `SkillSession` Entity (`skill_session.dart`)
```dart
class SkillSession {
  final String id;
  final String title;
  final String feature; // Always 'skill_builder'
  final String? careerPathSessionId; // Link to originating career path session
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? parentSessionId;
  final bool isArchived;

  const SkillSession({
    required this.id,
    required this.title,
    this.feature = 'skill_builder',
    this.careerPathSessionId,
    required this.createdAt,
    required this.updatedAt,
    this.parentSessionId,
    this.isArchived = false,
  });
}
```

---

## 3. Isar Local Storage Schema Requirements

Isar models live in `lib/features/skill_builder/data/models/` and utilize `@collection` and `@embedded` annotations. Fast-hashing (`_fastHash(String)`) converts String IDs to Isar 64-bit integer keys.

```
lib/features/skill_builder/data/
├── models/
│   ├── skill_session_isar.dart
│   ├── skill_roadmap_isar.dart
│   ├── skill_node_isar.dart
│   └── skill_resource_isar.dart
└── repositories/
    └── skill_builder_isar_repository.dart
```

### 3.1 `SkillResourceIsar` (`@embedded`)
```dart
import 'package:isar/isar.dart';

part 'skill_resource_isar.g.dart';

@embedded
class SkillResourceIsar {
  String? title;
  String? url;
  String? type; // Enum name string
  String? snippet;
  String? source;
}
```

### 3.2 `SkillNodeIsar` (`@embedded`)
```dart
import 'package:isar/isar.dart';
import 'skill_resource_isar.dart';

part 'skill_node_isar.g.dart';

@embedded
class SkillNodeIsar {
  String? nodeId;
  String? title;
  String? description;
  List<String>? prerequisiteIds;
  int? estimatedHours;
  String? status; // 'notStarted' | 'inProgress' | 'completed' | 'skipped'
  List<SkillResourceIsar>? resources;
  List<String>? tasks;
  List<String>? taskCompletionKeys;
  List<bool>? taskCompletionValues;
  DateTime? startedAt;
  DateTime? completedAt;
  int? quizScore;
}
```

### 3.3 `SkillRoadmapIsar` (`@collection`)
```dart
import 'package:isar/isar.dart';
import 'skill_node_isar.dart';

part 'skill_roadmap_isar.g.dart';

@collection
class SkillRoadmapIsar {
  Id id = Isar.minId; // Key derived via _fastHash(sessionId)

  String? roadmapId;
  String? skillName;
  String? targetRole;
  String? summary;
  int? totalEstimatedHours;
  int? structuralVersion;
  List<SkillNodeIsar>? nodes;
}
```

### 3.4 `SkillSessionIsar` (`@collection`)
```dart
import 'package:isar/isar.dart';

part 'skill_session_isar.g.dart';

@collection
class SkillSessionIsar {
  Id id = Isar.minId; // Key derived via _fastHash(sessionId)

  String? sessionId;
  String? title;
  String? feature;
  String? careerPathSessionId;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? parentSessionId;
  bool isArchived = false;
}
```

### 3.5 Storage Operations Contract (`IsarStorageRepository` Extension)
- `saveSkillSession(SkillSession session)`: Saves session with `writeTxn`.
- `getSkillSessions()`: Retrieves all non-archived skill builder sessions sorted by `updatedAt` descending.
- `saveSkillRoadmapForSession(String sessionId, SkillRoadmap roadmap)`: Persists roadmap mapped to `_fastHash(sessionId)`.
- `getSkillRoadmapForSession(String sessionId)`: Fetches stored roadmap entity for given session ID.
- `forkSkillSession(String sourceSessionId)`: Creates a new session copy, copying roadmap DAG state and metadata.

---

## 4. Tavily Web Search Provider & Grounding Requirements

Real-time resource discovery relies on `TavilySearchProvider` situated in `lib/features/career_path/data/repositories/tavily_search_provider.dart` (reused across CCAI).

### 4.1 Client & Endpoint Contract
- **HTTP Client**: `Dio` configured via `core/network/dio_client.dart`.
- **API Endpoint**: `POST https://api.tavily.com/search`
- **Authentication**: `Authorization: Bearer <TAVILY_API_KEY>` or API key in body parameter `'api_key': apiKey`.
- **API Key Resolution Order**:
  1. `Platform.environment['TAVILY_API_KEY']`
  2. `SecureCredentialStore.getApiKey('tavily')`

### 4.2 Request Payload Format
```json
{
  "api_key": "tvly-xxxxxxxxxxxx",
  "query": "Flutter Async Isolates official guide documentation tutorial",
  "max_results": 5,
  "search_depth": "basic",
  "include_raw_content": false
}
```

### 4.3 Response Payload Parsing
```json
{
  "results": [
    {
      "title": "Dart Concurrency and Isolates",
      "url": "https://dart.dev/language/concurrency",
      "content": "Dart executes code in a single thread of execution called an isolate...",
      "score": 0.98
    }
  ]
}
```

### 4.4 Real-Time Resource Enrichment Flow (`GenerateSkillRoadmapUseCase`)
1. User requests roadmap generation with parameters: `targetRole`, `skillFocus`, `weeklyHours`, `isWebSearchEnabled`.
2. `AIProviderClient` is invoked with structured JSON prompt returning initial DAG structure (`skillName`, `nodes` with `id`, `title`, `description`, `prerequisiteIds`).
3. If `isWebSearchEnabled == true` and Tavily API key is available:
   - For each node, `TavilySearchProvider.search("$targetRole $nodeTitle documentation tutorial github", limit: 3)` is executed in parallel/batches.
   - Returned results are parsed into `SkillResource` items with `source: 'tavily'`.
4. **Resilient Fallback Policy**:
   - If Tavily API call fails (network timeout, rate limit 429, missing key, invalid response), log warning using `appLogger.w('Tavily search failed for node: $title')`.
   - Gracefully fallback to static LLM-provided links or standard fallback documentation URLs without aborting roadmap creation.

---

## 5. Riverpod State Notifiers & Architecture

State management follows Clean Architecture with Riverpod, split into `SkillSessionNotifier` and `SkillRoadmapNotifier`.

```
lib/features/skill_builder/application/
├── generate_skill_roadmap_use_case.dart
├── skill_session_notifier.dart
└── skill_roadmap_notifier.dart
```

### 5.1 `SkillSessionState` & `SkillSessionNotifier`
Manages session creation, listing, switching, forking, and archiving.

```dart
class SkillSessionState {
  final List<SkillSession> sessions;
  final SkillSession? activeSession;
  final bool isLoading;
  final String? error;

  const SkillSessionState({
    this.sessions = const [],
    this.activeSession,
    this.isLoading = false,
    this.error,
  });
}

class SkillSessionNotifier extends StateNotifier<SkillSessionState> {
  final IsarStorageRepository _repo;

  SkillSessionNotifier(this._repo) : super(const SkillSessionState());

  Future<void> loadSessions() async { ... }
  Future<SkillSession> createSession({required String title, String? careerPathSessionId}) async { ... }
  Future<void> selectSession(String sessionId) async { ... }
  Future<void> forkSession(String sessionId) async { ... }
  Future<void> archiveSession(String sessionId) async { ... }
}
```

### 5.2 `SkillRoadmapState` & `SkillRoadmapNotifier`
Manages DAG graph state, node completion mutations, interactive unlocking, and quiz completion.

```dart
class SkillRoadmapState {
  final SkillRoadmap? roadmap;
  final String? selectedNodeId;
  final bool isLoading;
  final String? error;

  const SkillRoadmapState({
    this.roadmap,
    this.selectedNodeId,
    this.isLoading = false,
    this.error,
  });

  SkillNode? get selectedNode => 
    roadmap != null && selectedNodeId != null ? roadmap!.nodes[selectedNodeId] : null;
}

class SkillRoadmapNotifier extends StateNotifier<SkillRoadmapState> {
  final GenerateSkillRoadmapUseCase _generateUseCase;
  final IsarStorageRepository _repo;
  final String sessionId;

  SkillRoadmapNotifier(this._generateUseCase, this._repo, this.sessionId)
      : super(const SkillRoadmapState());

  /// Loads roadmap for active session from Isar
  Future<void> loadRoadmap() async { ... }

  /// Generates new roadmap via AI + Tavily enrichment
  Future<void> generateRoadmap({
    required String targetRole,
    required String skillFocus,
    required int weeklyHours,
    required String experienceLevel,
    required bool isWebSearchEnabled,
    String? careerPathSessionId,
  }) async { ... }

  /// Updates node status and automatically re-evaluates DAG dependency unlocking
  Future<void> updateNodeStatus(String nodeId, NodeState newStatus) async {
    if (state.roadmap == null) return;
    final currentMap = Map<String, SkillNode>.from(state.roadmap!.nodes);
    final targetNode = currentMap[nodeId];
    if (targetNode == null) return;

    final updatedNode = targetNode.copyWith(
      status: newStatus,
      completedAt: newStatus == NodeState.completed ? DateTime.now() : null,
    );
    currentMap[nodeId] = updatedNode;

    final updatedRoadmap = SkillRoadmap(
      id: state.roadmap!.id,
      skillName: state.roadmap!.skillName,
      targetRole: state.roadmap!.targetRole,
      summary: state.roadmap!.summary,
      nodes: currentMap,
      totalEstimatedHours: state.roadmap!.totalEstimatedHours,
      structuralVersion: state.roadmap!.structuralVersion + 1,
    );

    state = SkillRoadmapState(roadmap: updatedRoadmap, selectedNodeId: nodeId);
    await _repo.saveSkillRoadmapForSession(sessionId, updatedRoadmap);
  }

  /// Evaluates AI competency quiz score; marks node completed if score >= 80
  Future<bool> completeNodeWithQuiz(String nodeId, int score) async {
    if (score >= 80) {
      await updateNodeStatus(nodeId, NodeState.completed);
      return true;
    }
    return false;
  }
}
```

---

## 6. UI Components, Visualization & Handoff Requirements

```
lib/features/skill_builder/presentation/
├── screens/
│   ├── skill_builder_screen.dart
│   └── skill_builder_wizard_screen.dart
└── widgets/
    ├── skill_dag_view.dart
    ├── skill_node_card.dart
    ├── node_details_modal.dart
    └── skill_quiz_modal.dart
```

### 6.1 Home Screen & Sidebar Navigation Integration (R5)
- **`HomeScreen` Card**: Render glassmorphic `Skill Builder` card in `features/home/presentation/home_screen.dart`.
- **`ChatSidebar` Entry**: Add Skill Builder navigation item to sidebar drawer.
- **`AppRouter` Route**: Register `/skill-builder` route with smooth transition.

### 6.2 Career Path Handoff Wizard (R1)
- **Handoff Trigger**: In `features/career_path/presentation/interview_screen.dart` and `career_path_screen.dart`, display prominent CTA button:
  ```dart
  ElevatedButton.icon(
    icon: const Icon(Icons.account_tree_outlined),
    label: Text('Generate Targeted Skill Path for $targetRole'),
    onPressed: () {
      context.push('/skill-builder/wizard', extra: {
        'targetRole': targetRole,
        'careerPathSessionId': activeSessionId,
        'careerDna': activeCareerDna,
      });
    },
  );
  ```
- **Clarification Wizard Steps**:
  1. **Role & Skill Target**: Inherited from Career DNA (e.g. "Senior Flutter Architect - Riverpod & Custom RenderObjects").
  2. **Pacing & Budget**: Weekly hour slider (e.g. 5 to 30 hrs/week) & Experience level selector.
  3. **Search Grounding Toggle**: Switch for Tavily real-time search grounding.
  4. **Submit CTA**: Initiates `generateRoadmap()` with full context.

### 6.3 Interactive DAG Visualizer Widget (`skill_dag_view.dart`)
- **Topological Layout Engine**: Renders nodes organized by depth level (Stage 0: roots with `prerequisiteIds.isEmpty`, Stage 1: level 1 dependents, etc.).
- **Visual Node States**:
  - `locked`: Muted border, lock icon, opacity 0.5.
  - `notStarted`: Accent border, unlock icon, "Start" badge.
  - `inProgress`: Glowing border animation, blue badge, "In Progress".
  - `completed`: Bright green border, checkmark icon, green badge.
  - `skipped`: Muted dashed border, skip icon.
- **Connecting Edges**: Standard custom painter drawing directional arrows between prerequisite nodes and child nodes.
- **Progress Header**: Top bar showing overall completion progress percentage (e.g., `35% Complete - 4 of 12 Nodes Mastered`).

### 6.4 Node Details Modal & Skill Grind/Quiz (`node_details_modal.dart` & `skill_quiz_modal.dart`)
- **Node Details Sheet**:
  - Title, description, estimated effort hours, prerequisite status badges.
  - **Learning Resources Section**: List of web resource cards with `LaunchUrl` action, showing source tag (`Tavily Grounded`).
  - **Tasks Checklist**: Interactive checkboxes updating task completion states.
  - **Action Button**: *"Take Skill Grind Quiz"* or *"Mark Node as Completed"*.
- **Skill Grind / Quiz Modal**:
  - Modal pops up presenting 3-5 competency questions generated by AI.
  - Options: Multiple choice / scenario assessment.
  - On submission: Calculates score. If score >= 80%, updates node status to `completed`, triggers DAG re-evaluation, persists to Isar, and displays congratulations confetti badge.

---

## 7. Verification Gates & Standards

Implementations must pass the following mandatory non-negotiable quality checks:

```bash
flutter analyze   # Gate 1: 0 issues found
dart analyze      # Gate 2: 0 issues found
flutter test      # Gate 3: 100% test pass rate for all unit & widget tests
```
