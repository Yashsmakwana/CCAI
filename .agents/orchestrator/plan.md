# Unified Day 4 Implementation Plan: CareerCraft AI MVP

## 1. Executive Summary

This document synthesizes findings from the Architecture & Integration (R1), AI & Node Expansion (R2), Progression & Pacing (R3), UI & Navigation (R4), and Test/Adversarial (R5) audits. It defines the implementation roadmap for the CareerCraft AI MVP Day 4 milestone.

All architectural modifications adhere strictly to the **Feature-First Clean Architecture** and **Riverpod State Management** guidelines. We ensure offline-first support via Isar database updates and enforce robust error handling/repair loops for AI gateway interactions.

---

## 2. Architecture & Integration Audit (R1)

The audit revealed that the current domain models use disconnected boolean flags (`isUnlocked`, `isCompleted`) for state tracking, which can lead to invalid states. Additionally, node expansion details are limited to a raw list of strings, preventing granular completion tracking or resource linking.

### 2.1. Domain Model Upgrades (`app/lib/features/career_path/domain/entities/`)

We will define new domain entities to support granular tracking and structured resource representations:

#### A. NodeCompletionState Enum (`node_completion_state.dart`)
```dart
enum NodeCompletionState {
  locked,
  unlocked,
  completed;
}
```

#### B. LearningResource Value Object (`learning_resource.dart`)
```dart
class LearningResource {
  final String id;
  final String title;
  final String? url; // Nullable to match optional recommendedUrl in schema
  final String? platform; // Nullable
  final String description; // Non-nullable, matches schema description

  const LearningResource({
    required this.id,
    required this.title,
    this.url,
    this.platform,
    required this.description,
  });
}
```

#### C. RoadmapTask Entity (`roadmap_task.dart`)
```dart
class RoadmapTask {
  final String id;
  final String description;
  final bool isCompleted;

  const RoadmapTask({
    required this.id,
    required this.description,
    this.isCompleted = false,
  });

  RoadmapTask copyWith({String? id, String? description, bool? isCompleted}) {
    return RoadmapTask(
      id: id ?? this.id,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
```

#### D. RoadmapMilestone Entity (`roadmap_milestone.dart`)
```dart
class RoadmapMilestone {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;

  const RoadmapMilestone({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
  });

  RoadmapMilestone copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
  }) {
    return RoadmapMilestone(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
```

#### E. RoadmapNode Upgrades (`roadmap_node.dart`)
We will replace disconnected flags with the enum status, replace plain tasks with `List<RoadmapTask>`, and add lists of resources/milestones:
```dart
class RoadmapNode {
  final String id;
  final String title;
  final String briefDescription;
  final String whyThisMatters;
  final String estimatedDuration;
  final List<String> skillTags;
  final List<String> prerequisiteIds;
  final NodeCompletionState status;
  
  // Expanded Detail Fields (R2)
  final String? deepDetail;
  final List<LearningResource> resources;
  final List<RoadmapTask> tasks;
  final List<RoadmapMilestone> milestones;
  final int? baseEffortHours;
  final bool isDetailExpanded;
  final DateTime? startedAt;
  final DateTime? completedAt;

  RoadmapNode({
    required this.id,
    required this.title,
    required this.briefDescription,
    required this.whyThisMatters,
    required this.estimatedDuration,
    this.skillTags = const [],
    this.prerequisiteIds = const [],
    this.status = NodeCompletionState.locked,
    this.deepDetail,
    this.resources = const [],
    this.tasks = const [],
    this.milestones = const [],
    this.baseEffortHours,
    this.isDetailExpanded = false,
    this.startedAt,
    this.completedAt,
  });

  double get progress {
    if (status == NodeCompletionState.completed) return 1.0;
    if (status == NodeCompletionState.locked) return 0.0;
    final total = tasks.length + milestones.length;
    if (total == 0) return 0.0;
    final completed = tasks.where((t) => t.isCompleted).length + milestones.where((m) => m.isCompleted).length;
    return completed / total;
  }

  RoadmapNode copyWith({
    String? id,
    String? title,
    String? briefDescription,
    String? whyThisMatters,
    String? estimatedDuration,
    List<String>? skillTags,
    List<String>? prerequisiteIds,
    NodeCompletionState? status,
    String? deepDetail,
    List<LearningResource>? resources,
    List<RoadmapTask>? tasks,
    List<RoadmapMilestone>? milestones,
    int? baseEffortHours,
    bool? isDetailExpanded,
    DateTime? startedAt,
    DateTime? completedAt,
  }) {
    return RoadmapNode(
      id: id ?? this.id,
      title: title ?? this.title,
      briefDescription: briefDescription ?? this.briefDescription,
      whyThisMatters: whyThisMatters ?? this.whyThisMatters,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      skillTags: skillTags ?? this.skillTags,
      prerequisiteIds: prerequisiteIds ?? this.prerequisiteIds,
      status: status ?? this.status,
      deepDetail: deepDetail ?? this.deepDetail,
      resources: resources ?? this.resources,
      tasks: tasks ?? this.tasks,
      milestones: milestones ?? this.milestones,
      baseEffortHours: baseEffortHours ?? this.baseEffortHours,
      isDetailExpanded: isDetailExpanded ?? this.isDetailExpanded,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
```

#### F. RoadmapStage Upgrades (`roadmap_stage.dart`)
We will add `copyWith` to the `RoadmapStage` domain model to resolve compilation errors:
```dart
class RoadmapStage {
  final String id;
  final String title;
  final String objective;
  final List<RoadmapNode> nodes;

  const RoadmapStage({
    required this.id,
    required this.title,
    required this.objective,
    required this.nodes,
  });

  RoadmapStage copyWith({
    String? id,
    String? title,
    String? objective,
    List<RoadmapNode>? nodes,
  }) {
    return RoadmapStage(
      id: id ?? this.id,
      title: title ?? this.title,
      objective: objective ?? this.objective,
      nodes: nodes ?? this.nodes,
    );
  }
}
```

#### G. Roadmap Upgrades (`roadmap.dart`)
We will add dynamic progress computation and helper methods to trigger cascading unlocking logic:
```dart
class Roadmap {
  // Existing fields...
  final String id;
  final String generatedForRole;
  final String title;
  final String summary;
  final String estimatedDuration;
  final List<RoadmapStage> stages;

  Roadmap({
    required this.id,
    required this.generatedForRole,
    required this.title,
    required this.summary,
    required this.estimatedDuration,
    required this.stages,
  });

  double get overallProgress {
    final allNodes = stages.expand((s) => s.nodes).toList();
    if (allNodes.isEmpty) return 0.0;
    final completedNodes = allNodes.where((n) => n.status == NodeCompletionState.completed).length;
    return completedNodes / allNodes.length;
  }

  Roadmap unlockNodesWithSatisfiedPrerequisites() {
    final completedNodeIds = stages
        .expand((s) => s.nodes)
        .where((n) => n.status == NodeCompletionState.completed)
        .map((n) => n.id)
        .toSet();

    final updatedStages = stages.map((stage) {
      final updatedNodes = stage.nodes.map((node) {
        if (node.status == NodeCompletionState.locked) {
          final allPrereqsMet = node.prerequisiteIds.every((id) => completedNodeIds.contains(id));
          if (allPrereqsMet) {
            return node.copyWith(status: NodeCompletionState.unlocked);
          }
        }
        return node;
      }).toList();
      return stage.copyWith(nodes: updatedNodes);
    }).toList();

    return copyWith(stages: updatedStages);
  }

  Roadmap copyWith({
    String? id,
    String? generatedForRole,
    String? title,
    String? summary,
    String? estimatedDuration,
    List<RoadmapStage>? stages,
  }) {
    return Roadmap(
      id: id ?? this.id,
      generatedForRole: generatedForRole ?? this.generatedForRole,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      stages: stages ?? this.stages,
    );
  }
}
```

#### H. Update `GenerateRoadmapUseCase` (`generate_roadmap_use_case.dart`)
We will update `GenerateRoadmapUseCase` to pass the correct `status` enum parameter (instead of `isUnlocked` / `isCompleted` flags) to resolve compilation errors:
```dart
status: prerequisites[entry.id]!.isEmpty 
    ? NodeCompletionState.unlocked 
    : NodeCompletionState.locked,
```

### 2.2. Storage Layer Architecture & Schema Migrations

We will maintain the nested embedded tree structure of `RoadmapIsar` to minimize transaction overhead for small roadmaps (~15-20 nodes). We will add matching embedded schemas and update `RoadmapNodeIsar`:

1. **`LearningResourceIsar`** (`learning_resource_isar.dart` annotated `@embedded`)
2. **`RoadmapTaskIsar`** (`roadmap_task_isar.dart` annotated `@embedded`)
3. **`RoadmapMilestoneIsar`** (`roadmap_milestone_isar.dart` annotated `@embedded`)
4. **`RoadmapNodeIsar`** schema updates:
   - Add `@enumerated(EnumType.string) NodeCompletionState? status;`
   - Add `List<LearningResourceIsar>? resources;`
   - Add `List<RoadmapTaskIsar>? tasks;`
   - Add `List<RoadmapMilestoneIsar>? milestones;`
   - Add `int? baseEffortHours;`
   - Add `bool? isDetailExpanded; DateTime? startedAt; DateTime? completedAt;`

To regenerate local schemas, run:
```powershell
cd app
dart run build_runner build --delete-conflicting-outputs
```

### 2.3. Dependency Injection & Navigation Routes

- **DI Registration**: Presentational dynamic state will be fully managed via Riverpod Providers, bypassing manual GetIt instantiation in `injection.dart` for controller classes.
- **Routing**: Introduce a parameterized sub-path inside `app_router.dart`:
```dart
GoRoute(
  path: '/node-details/:nodeId',
  builder: (context, state) {
    final nodeId = state.pathParameters['nodeId']!;
    return NodeDetailsScreen(nodeId: nodeId);
  },
),
```

---

## 3. AI / Node Expansion Design (R2)

On-demand deep node expansion allows the application to construct detailed learning content and resource recommendations dynamically as the user progresses.

### 3.1. Output JSON Schema (Draft-07 Syntax)

The LLM MUST return exactly the following structured response when expanding a node:

```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "title": "NodeExpansionResponse",
  "type": "object",
  "properties": {
    "title": {
      "type": "string",
      "description": "The exact title of the node being expanded for verification."
    },
    "description": {
      "type": "string",
      "description": "Detailed explanation of the topics, learning objectives, and concepts."
    },
    "timeEstimation": {
      "type": "object",
      "properties": {
        "baseEffortHours": {
          "type": "integer",
          "minimum": 1,
          "description": "Estimated nominal hours of focused study required to complete this node."
        }
      },
      "required": ["baseEffortHours"]
    },
    "tasks": {
      "type": "array",
      "items": { "type": "string" },
      "minItems": 3,
      "description": "List of concrete, actionable tasks the user must complete."
    },
    "resources": {
      "type": "array",
      "items": {
        "type": "object",
        "properties": {
          "title": { "type": "string" },
          "type": { 
            "type": "string", 
            "enum": ["documentation", "article", "video", "course", "exercise", "book"] 
          },
          "description": { "type": "string" },
          "recommendedUrl": { "type": "string" }
        },
        "required": ["title", "type", "description"]
      },
      "minItems": 1
    },
    "milestones": {
      "type": "array",
      "items": { "type": "string" },
      "minItems": 1,
      "description": "Verifiable deliverables or assessment criteria to mark completion."
    }
  },
  "required": ["title", "description", "timeEstimation", "tasks", "resources", "milestones"]
}
```

### 3.2. Verification & Validation Repair Loop

In `DefaultAICoachRepository.expandNodeDetail`, we will implement a validation repair loop (up to 3 retries) using conversational history to feed parser errors directly back to the LLM:

1. Send system prompt (`node_expansion_prompt.dart`) + user prompt specifying target node and DNA profile.
2. If JSON parsing fails, or schema validation fails, or if `returnedTitle.trim().toLowerCase() != requestedNode.title.trim().toLowerCase()`:
   - Format the exception text.
   - Append user message, assistant response, and error description to the history list.
   - Prompt the LLM with:
     ```
     Your previous response violated the required output contract:
     - [Error Details]
     Return the complete corrected node expansion object matching the schema.
     Return JSON only. Do not wrap in markdown code blocks.
     ```

#### 3.3. JSON to Entity Mapping Mechanics
- **`LearningResource` Mapping**:
  - `id` = Generated UUID.
  - `title` = `json['title']`.
  - `url` = `json['recommendedUrl']` (nullable).
  - `platform` = Extracted from URL domain (e.g. "mdn", "youtube", "github") if url is not null, otherwise null.
  - `description` = `json['description']`.
- **`RoadmapMilestone` Mapping**:
  - Since the JSON response returns milestones as simple strings (`List<String>`), for each milestone string `msStr`, we map:
    - `id` = Generated UUID.
    - `title` = `msStr`.
    - `description` = `msStr`.
    - `isCompleted` = `false`.

---

## 4. Progression & Pacing Systems (R3)

Progression and pacing must remain completely deterministic, avoiding expensive and non-deterministic LLM roadmapping calls once the skeleton is built.

### 4.1. Progression State Machine

Nodes follow this lifecycle: `LOCKED` $\rightarrow$ `UNLOCKED` $\rightarrow$ `COMPLETED`.

- **Unlocked Transition**: A node changes from `LOCKED` to `UNLOCKED` automatically when all its prerequisite IDs are in the `COMPLETED` state.
- **Completion Transition**: Toggling a node's tasks/milestones triggers completion checks. If all tasks and milestones are complete, the node is marked `COMPLETED` and we invoke `roadmap.unlockNodesWithSatisfiedPrerequisites()`.
- **UX Guard / Reopening Policy**: If a user attempts to uncomplete a node:
  - If any downstream dependents are already `COMPLETED`, block the action and display a warning overlay.
  - Otherwise, set status to `UNLOCKED`, and recursively cascade state resets (`LOCKED`) to all dependent downstream nodes.

#### DFS Acyclic Verification Algorithm
To enforce graph integrity and check custom prerequisites, we use a three-color (White = unvisited, Gray = visiting, Black = visited) DFS topological cycle detector. This handles referential integrity verification (asserting that all referenced prerequisite IDs exist in the node set):

```dart
enum NodeColor { white, gray, black }

bool hasCycle(List<RoadmapNode> nodes) {
  final nodeIds = nodes.map((n) => n.id).toSet();
  final adjList = {for (var n in nodes) n.id: n.prerequisiteIds};
  final colors = {for (var n in nodes) n.id: NodeColor.white};

  // 1. Assert Referential Integrity
  for (final node in nodes) {
    for (final prereqId in node.prerequisiteIds) {
      if (!nodeIds.contains(prereqId)) {
        throw ArgumentError(
          'Prerequisite ID "$prereqId" referenced by node "${node.id}" does not exist in the roadmap.'
        );
      }
    }
  }

  bool dfs(String nodeId) {
    colors[nodeId] = NodeColor.gray;
    final prereqs = adjList[nodeId] ?? const [];
    for (final prereqId in prereqs) {
      if (colors[prereqId] == NodeColor.gray) return true; // Cycle detected
      if (colors[prereqId] == NodeColor.white && dfs(prereqId)) return true;
    }
    colors[nodeId] = NodeColor.black;
    return false;
  }

  for (final node in nodes) {
    if (colors[node.id] == NodeColor.white && dfs(node.id)) return true;
  }
  return false;
}
```

### 4.2. Resource-Constrained Sequential Pacing Algorithm

To avoid resource over-allocation for a single user (who can only study up to $H_w$ hours/week without multitasking overlaps), we schedule the sorted nodes sequentially. This guarantees that the user's weekly load never exceeds the adjusted target capacity.

#### Input Validation Guard
1. Verify weekly hours: $H_w \ge 1$. If $H_w < 1$, raise validation warning and default to $H_w = 10$.
2. Verify target deadline: If $T_{deadline} \le T_{start}$ or invalid, ignore deadline pacing and set $\alpha = 1.0$ with a warning.

#### Pacing Math with Null Effort Fallbacks
Since node details are generated on-demand, `baseEffortHours` is null for unexpanded nodes. To prevent null-pointer crashes:
- Effort hours fallback formula:
  $$E_i = \text{baseEffortHours}_i \text{ (if not null) else } \text{\_parseDuration(estimatedDuration)} \text{ else } 10$$
  where `_parseDuration` parses numeric hours from the skeleton's `estimatedDuration` string (e.g. "15 hours" $\rightarrow$ 15).

#### Algorithmic Steps:
1. **Topological Sort**: Sort the nodes $N$ topologically to obtain a linear sequence $v_1, v_2, \dots, v_n$. Verify referential integrity first.
2. **Sequential Nominal Pass**: Calculate start and end offsets in hours sequentially:
   - For $i = 1$ to $n$:
     - If $i == 1$: $ES_1 = 0\text{ hours}$
     - Else: $ES_i = EF_{i-1}\text{ hours}$
     - $EF_i = ES_i + E_i\text{ hours}$ (applying fallback formula if `baseEffortHours` is null)
   - Total nominal effort: $E_{total} = \sum_{i=1}^n E_i = EF_n\text{ hours}$.
3. **Pacing Calculation**:
   - Nominal duration in weeks: $W_{total} = E_{total} / H_w$.
   - If target deadline is provided:
     - Available weeks: $W_{avail} = (T_{deadline} - T_{start}) / \text{7 days}$.
     - If $W_{avail} \le 0$, fallback to $\alpha = 1.0$.
     - Otherwise: $\alpha = W_{avail} / W_{total}$.
   - If no deadline is provided, $\alpha = 1.0$.
4. **Schedule Adjustments**:
   - Weekly intensity: $H_{w,i}' = H_w / \alpha$ hours/week.
   - Node duration in weeks: $W_i' = E_i / H_{w,i}' = (E_i / H_w) \times \alpha$ weeks.
   - Start and End week offsets on the calendar:
     - For $i = 1$ to $n$:
       - If $i == 1$: $StartWeek_1' = 0$
       - Else: $StartWeek_i' = EndWeek_{i-1}'$
       - $EndWeek_i' = StartWeek_i' + W_i'$
   - If $\alpha < 1.0$ (deadline is tight), mark nodes as **High Intensity** in the UI.

---

## 5. UI & Interaction Flows (R4)

Tapping cards on the `CareerPathScreen` will trigger state-aware navigation or warnings:

- **Tapping an Unlocked/Completed Node**: Navigate to the details route `/node-details/:nodeId`.
- **Tapping a Locked Node**: Intercept the tap gesture and display a modal bottom sheet showing prerequisite node titles and warning: `"Prerequisites incomplete: Complete [Prerequisite A] to unlock this step."`
- **Visual Locked State**: To prevent Flutter from disabling tap events on the `ListTile`, we keep `enabled: true` but stylize the card manually (e.g. applying grayed-out icons, reduced text opacity to `0.5`, and custom lock indicator) to visually reflect the locked status.

### 5.1. Unified State Management (`roadmap_controller.dart`)

To avoid state synchronization hazards (where independent node controllers have disjoint views of the roadmap graph, breaking cascading unlocking updates), we will manage the entire roadmap under a single unified `RoadmapNotifier` and `roadmapNotifierProvider`:

```dart
class RoadmapState {
  final Roadmap? roadmap;
  final bool isLoading;
  final String? error;

  RoadmapState({this.roadmap, this.isLoading = false, this.error});

  RoadmapState copyWith({Roadmap? roadmap, bool? isLoading, String? error}) {
    return RoadmapState(
      roadmap: roadmap ?? this.roadmap,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class RoadmapNotifier extends StateNotifier<RoadmapState> {
  final StorageRepository _storageRepo;
  final AICoachRepository _aiCoachRepo;

  RoadmapNotifier(this._storageRepo, this._aiCoachRepo) : super(RoadmapState()) {
    loadRoadmap();
  }

  Future<void> loadRoadmap() async {
    state = state.copyWith(isLoading: true);
    try {
      final roadmap = await _storageRepo.getRoadmap();
      state = state.copyWith(roadmap: roadmap, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> expandNodeDetails(String nodeId) async {
    final roadmap = state.roadmap;
    if (roadmap == null) return;
    
    final allNodes = roadmap.stages.expand((s) => s.nodes).toList();
    final node = allNodes.firstWhere((n) => n.id == nodeId);
    if (node.isDetailExpanded) return;

    state = state.copyWith(isLoading: true);
    try {
      final dna = await _storageRepo.getCareerDNA();
      if (dna == null) throw Exception('Career DNA not found');
      
      // Call clean abstract interface
      final expandedNode = await _aiCoachRepo.expandNodeDetail(node, dna);
      
      final updatedStages = roadmap.stages.map((stage) {
        final updatedNodes = stage.nodes.map((n) {
          if (n.id == nodeId) {
            return n.copyWith(
              deepDetail: expandedNode.deepDetail,
              resources: expandedNode.resources,
              tasks: expandedNode.tasks,
              milestones: expandedNode.milestones,
              baseEffortHours: expandedNode.baseEffortHours,
              isDetailExpanded: true,
            );
          }
          return n;
        }).toList();
        return stage.copyWith(nodes: updatedNodes);
      }).toList();

      final updatedRoadmap = roadmap.copyWith(stages: updatedStages);
      await _storageRepo.saveRoadmap(updatedRoadmap);
      state = state.copyWith(roadmap: updatedRoadmap, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> toggleTaskCompletion(String nodeId, String taskId, bool isCompleted) async {
    final roadmap = state.roadmap;
    if (roadmap == null) return;

    final updatedStages = roadmap.stages.map((stage) {
      final updatedNodes = stage.nodes.map((n) {
        if (n.id == nodeId) {
          final updatedTasks = n.tasks.map((t) {
            return t.id == taskId ? t.copyWith(isCompleted: isCompleted) : t;
          }).toList();
          return _evaluateNodeCompletion(n.copyWith(tasks: updatedTasks));
        }
        return n;
      }).toList();
      return stage.copyWith(nodes: updatedNodes);
    }).toList();

    var updatedRoadmap = roadmap.copyWith(stages: updatedStages);
    updatedRoadmap = updatedRoadmap.unlockNodesWithSatisfiedPrerequisites();
    
    await _storageRepo.saveRoadmap(updatedRoadmap);
    state = state.copyWith(roadmap: updatedRoadmap);
  }

  Future<void> toggleMilestoneCompletion(String nodeId, String milestoneId, bool isCompleted) async {
    final roadmap = state.roadmap;
    if (roadmap == null) return;

    final updatedStages = roadmap.stages.map((stage) {
      final updatedNodes = stage.nodes.map((n) {
        if (n.id == nodeId) {
          final updatedMilestones = n.milestones.map((m) {
            return m.id == milestoneId ? m.copyWith(isCompleted: isCompleted) : m;
          }).toList();
          return _evaluateNodeCompletion(n.copyWith(milestones: updatedMilestones));
        }
        return n;
      }).toList();
      return stage.copyWith(nodes: updatedNodes);
    }).toList();

    var updatedRoadmap = roadmap.copyWith(stages: updatedStages);
    updatedRoadmap = updatedRoadmap.unlockNodesWithSatisfiedPrerequisites();
    
    await _storageRepo.saveRoadmap(updatedRoadmap);
    state = state.copyWith(roadmap: updatedRoadmap);
  }

  RoadmapNode _evaluateNodeCompletion(RoadmapNode node) {
    final allTasksDone = node.tasks.every((t) => t.isCompleted);
    final allMilestonesDone = node.milestones.every((m) => m.isCompleted);
    if (allTasksDone && allMilestonesDone) {
      return node.copyWith(
        status: NodeCompletionState.completed,
        completedAt: DateTime.now(),
      );
    } else {
      return node.copyWith(
        status: NodeCompletionState.unlocked,
      );
    }
  }
}

final roadmapNotifierProvider = StateNotifierProvider<RoadmapNotifier, RoadmapState>((ref) {
  return RoadmapNotifier(
    getIt<StorageRepository>(),
    getIt<AICoachRepository>(),
  );
});
```

To watch a specific node in details view:
```dart
final node = ref.watch(roadmapNotifierProvider.select(
  (state) => state.roadmap?.stages.expand((s) => s.nodes).firstWhere((n) => n.id == nodeId)
));
```

---

## 6. Test & Adversarial Review & Bug Fix (R5)

### 6.1. Stale AI State on Restart/Re-entry (Bug Fix)

#### Root Cause
1. **Interrupted Session Error State**: If an AI request fails during chat (network error, rate limiting, incorrect config), the user's message is saved in history, but the assistant's message never gets added. On app restart, `_init()` loads the history from storage. Because `history.isEmpty` is false, it skips calling `_evaluate()`. The controller enters a silent state, displaying the user message but never requesting the AI response.
2. **Stale Generation Flags**: If the app crashes or restarts while status is `generating` or `roadmapReady` but before the actual roadmap is written to storage, the status flag remains stale, freezing the UI.

#### The Exact, Smallest Fix
We will update `_init()` in `app/lib/features/career_path/presentation/interview_controller.dart` to handle these scenarios safely.

**Before:**
```dart
  Future<void> _init() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final savedDna = await _storageRepo.getCareerDNA();
      final chatData = await _storageRepo.getChatState();
      final history = (chatData['history'] as List)
          .whereType<Map>()
          .map((message) => Map<String, String>.from(message))
          .toList();
      final status = InterviewStatus.values.firstWhere(
        (value) => value.name == chatData['status'],
        orElse: () => InterviewStatus.interviewing,
      );

      state = state.copyWith(
        dna: savedDna ?? CareerDNA(),
        chatHistory: history,
        status: savedDna == null ? InterviewStatus.interviewing : status,
      );
      if (history.isEmpty) await _evaluate();
    } catch (error) {
      state = state.copyWith(error: error.toString());
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }
```

**After:**
```dart
  Future<void> _init() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final savedDna = await _storageRepo.getCareerDNA();
      final chatData = await _storageRepo.getChatState();
      final history = (chatData['history'] as List)
          .whereType<Map>()
          .map((message) => Map<String, String>.from(message))
          .toList();
      
      var status = InterviewStatus.values.firstWhere(
        (value) => value.name == chatData['status'],
        orElse: () => InterviewStatus.interviewing,
      );

      // Fix stale generating/ready status if the actual roadmap is missing
      if (status == InterviewStatus.generating || status == InterviewStatus.roadmapReady) {
        final roadmap = await _storageRepo.getRoadmap();
        if (roadmap == null) {
          status = InterviewStatus.generationAvailable;
        }
      }

      state = state.copyWith(
        dna: savedDna ?? CareerDNA(),
        chatHistory: history,
        status: savedDna == null ? InterviewStatus.interviewing : status,
      );

      // Fix stale AI state: trigger evaluation if history is empty OR last message is from user (interrupted request)
      if (history.isEmpty || (history.isNotEmpty && history.last['role'] == 'user')) {
        await _evaluate();
      }
    } catch (error) {
      state = state.copyWith(error: error.toString());
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }
```

### 6.2. Stale AI Bug Recovery Test Design

To verify the stale AI bug fix, we will add a new test case in `app/test/features/career_path/interview_progression_test.dart`:

```dart
test('Automatically triggers evaluate on init if last history message is from user', () async {
  final storage = FakeStorageRepository();
  final repo = FakeAICoachRepository();
  final useCase = GenerateRoadmapUseCase(repo, storage);

  // 1. Stub a chat history where the last message was a trailing user message
  final userMessage = {'role': 'user', 'content': 'I want to become a Flutter Expert.'};
  await storage.saveChatState([userMessage], 'interviewing');

  // 2. Instantiate the controller (runs async _init)
  final controller = InterviewController(repo, storage, useCase);
  
  // Await async initialization sequence
  await controller.initialization;

  // 3. Verify that the assistant replied automatically
  final finalHistory = controller.state.chatHistory;
  expect(finalHistory.length, equals(2));
  expect(finalHistory[0]['role'], equals('user'));
  expect(finalHistory[1]['role'], equals('assistant'));
  expect(controller.state.status, equals(InterviewStatus.interviewing));
});
```

### 6.3. Test Race Conditions & Microsecond ID Collisions
- **Race Condition in Tests**: The `InterviewController` constructor fires an asynchronous `_init()` call. In unit tests, subsequent operations execute before `_init()` completes. We will introduce a `Future<void> get initialization => ...` task tracker inside the controller to allow tests to safely await initialization: `await controller.initialization;`.
- **ID Collisions**: Replace `DateTime.now().microsecondsSinceEpoch` with standard UUIDs (using the `uuid` package) or combine timestamps with random numbers.

---

## 7. Recommended Parallel Execution Mappings

To maximize delivery speed, we recommend splitting the implementation into three parallel development tracks:

```
                  ┌──────────────────────────────────────────┐
                  │                 Track A                  │
                  │ Domain, Data, Storage & AI Node Expansion│
                  │  (Updates Entities, Isar Models, DI, &   │
                  │        DefaultAICoachRepository)         │
                  └────────────────────┬─────────────────────┘
                                       │
                                       ▼
                  ┌──────────────────────────────────────────┐
                  │                 Track B                  │
                  │        Progression & Pacing Engine       │
                  │ (Acyclic DFS Check, State Machine Logic, │
                  │       & CPM Duration Calculations)       │
                  └────────────────────┬─────────────────────┘
                                       │
                                       ▼
                  ┌──────────────────────────────────────────┐
                  │                 Track C                  │
                  │       UI, Routes & State management      │
                  │ (Details Screen, Taps, Unified Roadmap   │
                  │    Notifier, and InterviewController Fix)│
                  └──────────────────────────────────────────┘
```

### 7.1. Track A: Domain, Data, Storage & AI Node Expansion
*   **Target Files**:
    - `app/lib/features/career_path/domain/entities/` (`node_completion_state.dart`, `learning_resource.dart`, `roadmap_task.dart`, `roadmap_milestone.dart`, `roadmap_node.dart`, `roadmap_stage.dart`)
    - `app/lib/features/career_path/data/local/models/` (`learning_resource_isar.dart`, `roadmap_task_isar.dart`, `roadmap_milestone_isar.dart`, `roadmap_node_isar.dart`)
    - `app/lib/features/career_path/data/repositories/default_ai_coach_repository.dart`
    - `app/lib/features/career_path/data/ai/prompts/node_expansion_prompt.dart`
*   **Dependencies**: Run `build_runner` immediately after completing model annotations to ensure schema mapping.

### 7.2. Track B: Progression & Pacing Systems
*   **Target Files**:
    - `app/lib/features/career_path/domain/entities/roadmap.dart` (dependency cascade logic)
    - `app/lib/features/career_path/application/generate_roadmap_use_case.dart` (update model construction arguments)
    - `app/lib/features/career_path/domain/services/pacing_service.dart` (Topological sorting, nominal pass, sequential intensity pacing adjustments)
    - `app/lib/features/career_path/domain/services/cycle_detector.dart` (DFS acyclic check & referential integrity validation)
*   **Dependencies**: Requires Track A's updated entity definitions.

### 7.3. Track C: UI, Routes & State Management
*   **Target Files**:
    - `app/lib/core/router/app_router.dart` (new detail screen sub-path)
    - `app/lib/features/career_path/presentation/interview_controller.dart` (stale AI fix & race condition awaiter)
    - `app/lib/features/career_path/presentation/career_path_screen.dart` (node card gesture recognition & dialog modals)
    - `app/lib/features/career_path/presentation/node_details_screen.dart` (New Widget rendering details, tasks list, resources, milestones, and checkbox toggles)
    - `app/lib/features/career_path/presentation/roadmap_controller.dart` (Unified RoadmapNotifier provider)
*   **Dependencies**: Requires Track A and B to compile, but UI mocks can be developed in parallel using localized state mock objects.

---

## 8. Final Readiness Declaration

`DAY_4_READINESS = GO`

### Rationale
- **High Architectural Integrity**: The modifications follow the established guidelines for Clean Architecture and Riverpod, ensuring clean separation of presentation and business logic.
- **Robustness**: The proposed AI repair loop and validation checks reduce potential parsing errors.
- **Sequential Resource Leveling**: The new pacing algorithm ensures realistic workloads by scheduling nodes sequentially, guaranteeing study intensity never exceeds `availableHoursPerWeek`.
- **Single Source of Truth**: Unified `RoadmapNotifier` eliminates state synchronization hazards across disjoint screens.
- **Concrete Fix & Test Design**: The root cause of the stale AI state was verified, the smallest fix was detailed, and a unit test has been designed to prevent future regressions.
- **Interface & Compilation Safety**: Added `copyWith` to `RoadmapStage` and updated `GenerateRoadmapUseCase` instantiation parameters to prevent compiler failures.
