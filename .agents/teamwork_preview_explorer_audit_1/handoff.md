# Architecture & Integration Audit (R1) - CareerCraft AI MVP Day 4

This audit evaluates the codebase changes required to support detailed node expansion, node completion states (`LOCKED`, `UNLOCKED`, `COMPLETED`), local progress tracking, storage layer adjustments, and dependency injection/routing configuration.

---

## 1. Observation

During the read-only investigation, the following files and structural patterns were observed in the repository:

### Domain Entities
- **File**: `app/lib/features/career_path/domain/entities/roadmap_node.dart`
  - **Lines 9-10**:
    ```dart
    final bool isUnlocked;
    final bool isCompleted;
    ```
    *Observation*: Completion state is currently modeled via two disconnected boolean flags, which can lead to invalid states (e.g. `isCompleted` true but `isUnlocked` false).
  - **Lines 13-14**:
    ```dart
    // Expanded details (populated later)
    final String? deepDetail;
    final List<String> tasks;
    ```
    *Observation*: Expansion details are restricted to a single nullable String (`deepDetail`) and tasks are plain Strings (`List<String>`), preventing individual completion status tracking or resource links.
- **File**: `app/lib/features/career_path/domain/entities/career_dna.dart`
  - *Observation*: Holds target roles, proficiency levels, background skills, and completeness status. No progress tracking variables exist here, confirming that progress tracking belongs inside the `Roadmap` and `RoadmapNode` entities.
- **File**: `app/lib/features/career_path/domain/entities/roadmap_stage.dart`
  - **Lines 3-15**:
    ```dart
    class RoadmapStage {
      final String id;
      final String title;
      final String objective;
      final List<RoadmapNode> nodes;
      ...
    }
    ```
    *Observation*: Relies directly on a list of `RoadmapNode` entities. Any changes to `RoadmapNode` will propagate here.
- **File**: `app/lib/features/career_path/domain/entities/roadmap.dart`
  - **Lines 3-18**:
    ```dart
    class Roadmap {
      final String id;
      final String generatedForRole;
      final String title;
      final String summary;
      final String estimatedDuration;
      final List<RoadmapStage> stages;
      ...
    }
    ```
    *Observation*: The roadmap holds stages but lacks fields or utility functions to compute progress percentages or evaluate dependencies.

### Storage Layer
- **File**: `app/lib/features/career_path/data/local/models/roadmap_node_isar.dart`
  - **Lines 15-18**:
    ```dart
    bool? isUnlocked;
    bool? isCompleted;
    String? deepDetail;
    List<String>? tasks;
    ```
    *Observation*: Mirroring the domain model, this utilizes separate boolean fields and basic string arrays, which needs updating to support complex embedded objects.
- **File**: `app/lib/features/career_path/data/local/models/roadmap_stage_isar.dart` & `roadmap_isar.dart`
  - **Annotations**: `@collection` on `RoadmapIsar` (Line 8), `@embedded` on `RoadmapStageIsar` (Line 7) and `RoadmapNodeIsar` (Line 6).
    *Observation*: Current data architecture uses nested embedded objects. There are no relational collections (i.e. links) for stages or nodes.
- **File**: `app/lib/features/career_path/data/local/isar_storage_repository.dart`
  - **Lines 31-43**:
    ```dart
    @override
    Future<void> saveRoadmap(Roadmap roadmap) async {
      final isarRoadmap = RoadmapIsar.fromEntity(roadmap);
      isarRoadmap.id = 1;
      await isar.writeTxn(() async {
        await isar.roadmapIsars.put(isarRoadmap);
      });
    }
    ```
    *Observation*: To save updates (such as updating a node's progress), the entire nested roadmap tree under ID `1` must be overwritten.

### AI Expansion Prompt
- **File**: `app/lib/features/career_path/data/ai/prompts/node_expansion_prompt.dart`
  - **Lines 5-8**:
    ```json
    {
      "deepDetail": "string",
      "tasks": ["string", "string"]
    }
    ```
    *Observation*: The prompt contract limits AI generation to deep detail descriptions and raw string tasks, which must be updated to output detailed resource links and milestones.

### Dependency Injection & Routing
- **File**: `app/lib/core/di/injection.dart`
  - **Lines 27-30**:
    ```dart
    final isar = await Isar.open(
      [CareerDnaIsarSchema, RoadmapIsarSchema, ChatHistoryIsarSchema],
      directory: dir.path,
    );
    ```
    *Observation*: Only the main collections are registered in Isar. Embedded schemas do not need to be registered explicitly because they are generated inside the parent `RoadmapIsarSchema`.
- **File**: `app/lib/core/router/app_router.dart`
  - **Lines 30-43**:
    ```dart
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const InterviewScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const AiSettingsScreen(),
      ),
      GoRoute(
        path: '/path',
        builder: (context, state) => const CareerPathScreen(),
      ),
    ],
    ```
    *Observation*: There is no route to navigate to a node details view, nor is there a route receiving parameters like `nodeId`.

---

## 2. Logic Chain

1. **State Consistency & Safety**: Modeling node progress with individual disconnected booleans (`isUnlocked` and `isCompleted`) is prone to synchronization errors and violates business rules (e.g. a node cannot be completed if it is locked). Replacing these with a `NodeCompletionState` enum ensures type safety and restricts the domain model to valid states.
2. **Granular Progress Verification**: Tracking progress requires more than checking off a node as a whole. A user needs to check off tasks and milestones, and view educational resources. Thus, tasks must be converted from strings to models containing a completion status (`RoadmapTask` with a `bool isCompleted`), and resources/milestones must be introduced as structured entities (`LearningResource`, `RoadmapMilestone`).
3. **Domain-Driven Progress Calculations**: Calculating progress (like overall progress percentage) should happen inside the Domain models to satisfy `ARCH-002: Business logic Application Layer Only / Domain layer`. By computing progress dynamically from tasks and milestones inside `RoadmapNode`, and aggregate progress in `Roadmap`, we keep UI widgets pure renderers (`UI-001/005`).
4. **Isar Model Syncing**: Isar models must reflect domain model updates. If we introduce enums and nested models (`RoadmapTask`, `LearningResource`, `RoadmapMilestone`), we must represent them in the Isar database schema.
5. **Storage Architecture Selection**:
   - *Embedded (Current Codebase)*: Simple to preserve. We just serialize the updated objects inside `RoadmapIsar`'s nested fields.
   - *Linked (Alternative)*: Converting nodes and stages to separate collections provides performance benefits (putting single items instead of whole trees), but introduces loading complexity and violates the current codebase's simplified structure.
   - *Recommendation*: For Day 4 MVP, sticking with the embedded model with recursive serialization mapping is sufficient due to small roadmap sizing (~15-20 nodes), but we must provide mappers to map nested structures to and from domain entities.
6. **GoRouter Param Routing**: To navigate from the roadmap view to a details view for a specific node, GoRouter needs a parameterized path `/path/nodes/:nodeId` or `/node-details/:nodeId`. This allows the screen to receive the exact node identifier.
7. **Riverpod Dynamic State**: Since we need state per node (loading details, checking tasks, toggle completions), we need a controller. Creating a family provider (`StateNotifierProvider.family`) keyed by `nodeId` guarantees that each node details page maintains its own state independent of other pages.

---

## 3. Caveats

- **Network Constraints**: Since this is a CODE_ONLY environment, we did not verify the network latency or AI call reliability for expanding multiple nodes simultaneously.
- **Isar versioning**: We assumed Isar `^3.1.0+1` is standard. In this version, enum fields must be annotated with `@enumerated(EnumType.string)` or `@enumerated(EnumType.ordinal)`.
- **Concurrency**: Writing to Isar requires write transactions. Toggling multiple tasks quickly could result in write transaction conflicts if not debounced or serialized in the controller.

---

## 4. Conclusion

To support Day 4 MVP requirements, the following implementation design should be applied to the codebase:

### 4.1. Domain Entities Modifications

#### Define the New Enumeration & Entities (`app/lib/features/career_path/domain/entities/`):

1. **`NodeCompletionState`** (`node_completion_state.dart`):
   ```dart
   enum NodeCompletionState {
     locked,
     unlocked,
     completed;
   }
   ```

2. **`LearningResource`** (`learning_resource.dart`):
   ```dart
   class LearningResource {
     final String id;
     final String title;
     final String url;
     final String type; // e.g. article, video, documentation
     final String platform; // e.g. YouTube, MDN, Dev.to

     const LearningResource({
       required this.id,
       required this.title,
       required this.url,
       required this.type,
       required this.platform,
     });
   }
   ```

3. **`RoadmapTask`** (`roadmap_task.dart`):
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

     RoadmapTask copyWith({
       String? id,
       String? description,
       bool? isCompleted,
     }) {
       return RoadmapTask(
         id: id ?? this.id,
         description: description ?? this.description,
         isCompleted: isCompleted ?? this.isCompleted,
       );
     }
   }
   ```

4. **`RoadmapMilestone`** (`roadmap_milestone.dart`):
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

#### Update `RoadmapNode` (`roadmap_node.dart`):
Replace flags with `NodeCompletionState status`, replace plain tasks with `List<RoadmapTask> tasks`, and add lists of `LearningResource` and `RoadmapMilestone`.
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
  
  // Expanded details & progress tracking
  final String? deepDetail;
  final List<LearningResource> resources;
  final List<RoadmapTask> tasks;
  final List<RoadmapMilestone> milestones;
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
      isDetailExpanded: isDetailExpanded ?? this.isDetailExpanded,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
```

#### Update `Roadmap` (`roadmap.dart`):
Add dependency-unlocking and overall progress calculations:
```dart
class Roadmap {
  // Existing fields...
  
  double get overallProgress {
    final totalNodes = stages.expand((s) => s.nodes).length;
    if (totalNodes == 0) return 0.0;
    final completedNodes = stages
        .expand((s) => s.nodes)
        .where((n) => n.status == NodeCompletionState.completed)
        .length;
    return completedNodes / totalNodes;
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
      return stage.copyWith(nodes: updatedNodes); // assuming Stage copyWith added
    }).toList();

    return copyWith(stages: updatedStages);
  }
}
```

---

### 4.2. Storage Layer Modifications

#### Isar Models (`app/lib/features/career_path/data/local/models/`):

1. **Embedded Resource Model** (`learning_resource_isar.dart`):
   ```dart
   import 'package:isar/isar.dart';
   import '../../../domain/entities/learning_resource.dart';

   part 'learning_resource_isar.g.dart';

   @embedded
   class LearningResourceIsar {
     String? id;
     String? title;
     String? url;
     String? type;
     String? platform;

     static LearningResourceIsar fromEntity(LearningResource entity) {
       return LearningResourceIsar()
         ..id = entity.id
         ..title = entity.title
         ..url = entity.url
         ..type = entity.type
         ..platform = entity.platform;
     }

     LearningResource toEntity() {
       return LearningResource(
         id: id ?? '',
         title: title ?? '',
         url: url ?? '',
         type: type ?? '',
         platform: platform ?? '',
       );
     }
   }
   ```

2. **Embedded Task Model** (`roadmap_task_isar.dart`):
   ```dart
   import 'package:isar/isar.dart';
   import '../../../domain/entities/roadmap_task.dart';

   part 'roadmap_task_isar.g.dart';

   @embedded
   class RoadmapTaskIsar {
     String? id;
     String? description;
     bool? isCompleted;

     static RoadmapTaskIsar fromEntity(RoadmapTask entity) {
       return RoadmapTaskIsar()
         ..id = entity.id
         ..description = entity.description
         ..isCompleted = entity.isCompleted;
     }

     RoadmapTask toEntity() {
       return RoadmapTask(
         id: id ?? '',
         description: description ?? '',
         isCompleted: isCompleted ?? false,
       );
     }
   }
   ```

3. **Embedded Milestone Model** (`roadmap_milestone_isar.dart`):
   ```dart
   import 'package:isar/isar.dart';
   import '../../../domain/entities/roadmap_milestone.dart';

   part 'roadmap_milestone_isar.g.dart';

   @embedded
   class RoadmapMilestoneIsar {
     String? id;
     String? title;
     String? description;
     bool? isCompleted;

     static RoadmapMilestoneIsar fromEntity(RoadmapMilestone entity) {
       return RoadmapMilestoneIsar()
         ..id = entity.id
         ..title = entity.title
         ..description = entity.description
         ..isCompleted = entity.isCompleted;
     }

     RoadmapMilestone toEntity() {
       return RoadmapMilestone(
         id: id ?? '',
         title: title ?? '',
         description: description ?? '',
         isCompleted: isCompleted ?? false,
       );
     }
   }
   ```

4. **Update `RoadmapNodeIsar`** (`roadmap_node_isar.dart`):
   ```dart
   import 'package:isar/isar.dart';
   import '../../../domain/entities/roadmap_node.dart';
   import '../../../domain/entities/node_completion_state.dart';
   import 'learning_resource_isar.dart';
   import 'roadmap_task_isar.dart';
   import 'roadmap_milestone_isar.dart';

   part 'roadmap_node_isar.g.dart';

   @embedded
   class RoadmapNodeIsar {
     String? nodeId;
     String? title;
     String? briefDescription;
     String? whyThisMatters;
     String? estimatedDuration;
     List<String>? skillTags;
     List<String>? prerequisiteIds;
     
     @enumerated(EnumType.string)
     NodeCompletionState? status;

     String? deepDetail;
     List<LearningResourceIsar>? resources;
     List<RoadmapTaskIsar>? tasks;
     List<RoadmapMilestoneIsar>? milestones;
     bool? isDetailExpanded;
     DateTime? startedAt;
     DateTime? completedAt;

     static RoadmapNodeIsar fromEntity(RoadmapNode entity) {
       return RoadmapNodeIsar()
         ..nodeId = entity.id
         ..title = entity.title
         ..briefDescription = entity.briefDescription
         ..whyThisMatters = entity.whyThisMatters
         ..estimatedDuration = entity.estimatedDuration
         ..skillTags = entity.skillTags
         ..prerequisiteIds = entity.prerequisiteIds
         ..status = entity.status
         ..deepDetail = entity.deepDetail
         ..resources = entity.resources.map(LearningResourceIsar.fromEntity).toList()
         ..tasks = entity.tasks.map(RoadmapTaskIsar.fromEntity).toList()
         ..milestones = entity.milestones.map(RoadmapMilestoneIsar.fromEntity).toList()
         ..isDetailExpanded = entity.isDetailExpanded
         ..startedAt = entity.startedAt
         ..completedAt = entity.completedAt;
     }

     RoadmapNode toEntity() {
       return RoadmapNode(
         id: nodeId ?? '',
         title: title ?? '',
         briefDescription: briefDescription ?? '',
         whyThisMatters: whyThisMatters ?? '',
         estimatedDuration: estimatedDuration ?? '',
         skillTags: skillTags ?? [],
         prerequisiteIds: prerequisiteIds ?? [],
         status: status ?? NodeCompletionState.locked,
         deepDetail: deepDetail,
         resources: resources?.map((r) => r.toEntity()).toList() ?? [],
         tasks: tasks?.map((t) => t.toEntity()).toList() ?? [],
         milestones: milestones?.map((m) => m.toEntity()).toList() ?? [],
         isDetailExpanded: isDetailExpanded ?? false,
         startedAt: startedAt,
         completedAt: completedAt,
       );
     }
   }
   ```

#### Build Runner Generation:
Run this command in terminal under `D:\Projects\CCAI\app`:
```powershell
dart run build_runner build --delete-conflicting-outputs
```

---

### 4.3. Dependency Injection & Routing Modifications

#### Route Configuration (`app/lib/core/router/app_router.dart`):
Add the new route for the node details screen:
```dart
GoRoute(
  path: '/node-details/:nodeId',
  builder: (context, state) {
    final nodeId = state.pathParameters['nodeId']!;
    return NodeDetailsScreen(nodeId: nodeId);
  },
),
```

#### Riverpod Controller (`node_progress_controller.dart`):
Create a `StateNotifierProvider.family` that handles loading data, fetching AI-coach node expansion on demand, checking tasks off, and saving to storage.
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/storage_repository.dart';
import '../../domain/repositories/ai_coach_repository.dart';
import '../../domain/entities/roadmap_node.dart';
import '../../domain/entities/node_completion_state.dart';

class NodeProgressState {
  final RoadmapNode? node;
  final bool isLoading;
  final String? error;

  NodeProgressState({this.node, this.isLoading = false, this.error});

  NodeProgressState copyWith({RoadmapNode? node, bool? isLoading, String? error}) {
    return NodeProgressState(
      node: node ?? this.node,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class NodeProgressController extends StateNotifier<NodeProgressState> {
  final StorageRepository _storageRepo;
  final AICoachRepository _aiCoachRepo;
  final String _nodeId;

  NodeProgressController(this._storageRepo, this._aiCoachRepo, this._nodeId)
      : super(NodeProgressState()) {
    _loadNode();
  }

  Future<void> _loadNode() async {
    state = state.copyWith(isLoading: true);
    final roadmap = await _storageRepo.getRoadmap();
    if (roadmap == null) {
      state = state.copyWith(isLoading: false, error: 'Roadmap not found.');
      return;
    }
    final node = roadmap.stages
        .expand((s) => s.nodes)
        .firstWhere((n) => n.id == _nodeId);
    
    state = state.copyWith(node: node, isLoading: false);
    
    // Automatically trigger node expansion if not already expanded
    if (!node.isDetailExpanded && node.status != NodeCompletionState.locked) {
      await expandNodeDetails();
    }
  }

  Future<void> expandNodeDetails() async {
    if (state.node == null || state.node!.isDetailExpanded) return;
    state = state.copyWith(isLoading: true);
    try {
      final expandedData = await _aiCoachRepo.expandRoadmapNode(state.node!);
      
      // Update roadmap structure in storage
      final roadmap = await _storageRepo.getRoadmap();
      if (roadmap != null) {
        final updatedStages = roadmap.stages.map((stage) {
          final updatedNodes = stage.nodes.map((n) {
            if (n.id == _nodeId) {
              return n.copyWith(
                deepDetail: expandedData.deepDetail,
                resources: expandedData.resources,
                tasks: expandedData.tasks,
                milestones: expandedData.milestones,
                isDetailExpanded: true,
              );
            }
            return n;
          }).toList();
          return stage.copyWith(nodes: updatedNodes);
        }).toList();

        final updatedRoadmap = roadmap.copyWith(stages: updatedStages);
        await _storageRepo.saveRoadmap(updatedRoadmap);
        state = state.copyWith(
          node: updatedRoadmap.stages.expand((s) => s.nodes).firstWhere((n) => n.id == _nodeId),
          isLoading: false,
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> toggleTaskCompletion(String taskId, bool isCompleted) async {
    final node = state.node;
    if (node == null) return;
    
    final updatedTasks = node.tasks.map((task) {
      if (task.id == taskId) {
        return task.copyWith(isCompleted: isCompleted);
      }
      return task;
    }).toList();
    
    await _updateNodeInStorage(node.copyWith(tasks: updatedTasks));
  }

  Future<void> toggleMilestoneCompletion(String milestoneId, bool isCompleted) async {
    final node = state.node;
    if (node == null) return;

    final updatedMilestones = node.milestones.map((ms) {
      if (ms.id == milestoneId) {
        return ms.copyWith(isCompleted: isCompleted);
      }
      return ms;
    }).toList();

    await _updateNodeInStorage(node.copyWith(milestones: updatedMilestones));
  }

  Future<void> _updateNodeInStorage(RoadmapNode updatedNode) async {
    final roadmap = await _storageRepo.getRoadmap();
    if (roadmap == null) return;

    // Check if the node is fully completed (all tasks/milestones checked off)
    final allTasksDone = updatedNode.tasks.every((t) => t.isCompleted);
    final allMilestonesDone = updatedNode.milestones.every((m) => m.isCompleted);
    
    var nodeToSave = updatedNode;
    if (allTasksDone && allMilestonesDone) {
      nodeToSave = updatedNode.copyWith(
        status: NodeCompletionState.completed,
        completedAt: DateTime.now(),
      );
    } else {
      nodeToSave = updatedNode.copyWith(
        status: NodeCompletionState.unlocked, // Keep unlocked
      );
    }

    final updatedStages = roadmap.stages.map((stage) {
      final updatedNodes = stage.nodes.map((n) {
        return n.id == _nodeId ? nodeToSave : n;
      }).toList();
      return stage.copyWith(nodes: updatedNodes);
    }).toList();

    var updatedRoadmap = roadmap.copyWith(stages: updatedStages);
    // Automatically trigger down-stream dependency unlocking
    updatedRoadmap = updatedRoadmap.unlockNodesWithSatisfiedPrerequisites();
    
    await _storageRepo.saveRoadmap(updatedRoadmap);
    state = state.copyWith(
      node: updatedRoadmap.stages.expand((s) => s.nodes).firstWhere((n) => n.id == _nodeId),
    );
  }
}

final nodeProgressControllerProvider = StateNotifierProvider.family<NodeProgressController, NodeProgressState, String>((ref, nodeId) {
  return NodeProgressController(
    getIt<StorageRepository>(),
    getIt<AICoachRepository>(),
    nodeId,
  );
});
```

#### DI Setup (`app/lib/core/di/injection.dart`):
1. In standard configurations, Riverpod handles the creation and lifetime of controllers (such as `nodeProgressControllerProvider`), meaning no updates are needed in `injection.dart` for the presentation controller itself.
2. If `AICoachRepository` introduces a new Use Case specifically for node expansion (e.g. `ExpandRoadmapNodeUseCase`), we must register it:
   ```dart
   getIt.registerLazySingleton<ExpandRoadmapNodeUseCase>(() => ExpandRoadmapNodeUseCase(getIt(), getIt()));
   ```

---

## 5. Verification Method

To verify the correct execution and compilation of these modifications once implemented:

1. **Schema Generation Compilation Check**:
   Run the build runner to verify Isar compiles without model annotation errors:
   ```powershell
   cd app
   dart run build_runner build --delete-conflicting-outputs
   ```
   *Expected outcome*: Terminal logs indicate `Succeeded after ...` with files `learning_resource_isar.g.dart`, `roadmap_task_isar.g.dart`, `roadmap_milestone_isar.g.dart`, and `roadmap_node_isar.g.dart` generated successfully.

2. **Integration Verification via Unit Tests**:
   Create a test file `app/test/features/career_path/progress_tracking_test.dart` containing tests for unlocking logic and status computation:
   - Verify that completing all tasks of a node correctly transitions status to `NodeCompletionState.completed`.
   - Verify that downstream nodes remain `locked` until `roadmap.unlockNodesWithSatisfiedPrerequisites()` runs.
   - Run tests:
     ```powershell
     flutter test test/features/career_path/progress_tracking_test.dart
     ```
     *Expected outcome*: All assertions pass, validating the state machine.

3. **Schema Verification via Log Output**:
   Run the application in debugging mode on a device/emulator. Open Isar Inspector (automatically linked via logging at application launch) to verify the new collections/fields are displayed inside the Isar DB and that the nested fields (`resources`, `tasks`, `milestones`) are correctly populated.
