# Revised Day 4 Implementation Plan: CareerCraft AI MVP

## 1. Executive Summary

This document details the architecture, database schemas, pacing logic, navigation flows, and testing strategies for the Day 4 milestone of the CareerCraft AI MVP. The plan incorporates the revised specifications for AI node expansion, user pacing configuration flows, cycle-detection reuse, explicit node completion requirements, and a fix for the stale AI state on restarts.

All modifications strictly conform to **Feature-First Clean Architecture** and **Riverpod State Management** policies, ensuring high-quality offline-first support and eliminating race conditions.

---

## 2. Architecture & Integration Audit (R1)

### 2.1. Domain Layer Updates (`app/lib/features/career_path/domain/entities/`)

To support structured progression tracking, resource search, and pacing preferences, we define/upgrade the following core domain models:

#### A. NodeCompletionState Enum (`node_completion_state.dart`)
```dart
enum NodeCompletionState {
  locked,
  unlocked,
  completed;
}
```

#### B. LearningResource Value Object (`learning_resource.dart`)
Instead of referencing raw URLs that can be hallucinated by LLMs, resources use structured search queries:
```dart
class LearningResource {
  final String id;
  final String title;
  final String type; // e.g. "documentation", "article", "video", "course", "exercise", "book"
  final String searchQuery; // e.g. "official Flutter Riverpod documentation"
  final String description;

  const LearningResource({
    required this.id,
    required this.title,
    required this.type,
    required this.searchQuery,
    required this.description,
  });
}
```

#### C. RoadmapNode Upgrades (`roadmap_node.dart`)
Add fields for task/milestone lists, task/milestone progress maps, base and refined effort hours, and the node's completion status.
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

  // Expanded details
  final String? deepDetail;
  final List<LearningResource> resources;
  final List<String> tasks;
  final List<String> milestones;
  
  // Track completion of checkboxes locally
  final Map<String, bool> taskCompletionStates;      // key = task description
  final Map<String, bool> milestoneCompletionStates; // key = milestone description

  // Progress dates vs. pacing schedule dates
  final DateTime? startedAt;                  // Actual start timestamp
  final DateTime? completedAt;                // Actual completion timestamp
  final DateTime? scheduledStartDate;         // Pacing calculated start date
  final DateTime? scheduledEndDate;           // Pacing calculated end date

  // Effort measurements
  final int? estimatedEffortHours; // Held on the skeleton node (parsed from estimatedDuration)
  final int? refinedEffortHours;   // Populated on-demand during deep expansion

  const RoadmapNode({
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
    this.taskCompletionStates = const {},
    this.milestoneCompletionStates = const {},
    this.startedAt,
    this.completedAt,
    this.scheduledStartDate,
    this.scheduledEndDate,
    this.estimatedEffortHours,
    this.refinedEffortHours,
  });

  int get effectiveEffort => refinedEffortHours ?? estimatedEffortHours ?? 10;

  bool get allTasksAndMilestonesChecked {
    if (tasks.isEmpty && milestones.isEmpty) return false;
    final tasksDone = tasks.every((t) => taskCompletionStates[t] == true);
    final milestonesDone = milestones.every((m) => milestoneCompletionStates[m] == true);
    return tasksDone && milestonesDone;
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
    List<String>? tasks,
    List<String>? milestones,
    Map<String, bool>? taskCompletionStates,
    Map<String, bool>? milestoneCompletionStates,
    DateTime? startedAt,
    DateTime? completedAt,
    DateTime? scheduledStartDate,
    DateTime? scheduledEndDate,
    int? estimatedEffortHours,
    int? refinedEffortHours,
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
      taskCompletionStates: taskCompletionStates ?? this.taskCompletionStates,
      milestoneCompletionStates: milestoneCompletionStates ?? this.milestoneCompletionStates,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      scheduledStartDate: scheduledStartDate ?? this.scheduledStartDate,
      scheduledEndDate: scheduledEndDate ?? this.scheduledEndDate,
      estimatedEffortHours: estimatedEffortHours ?? this.estimatedEffortHours,
      refinedEffortHours: refinedEffortHours ?? this.refinedEffortHours,
    );
  }
}
```

#### D. PacingPreferences Value Object (`pacing_preferences.dart`)
```dart
class PacingPreferences {
  final int availableHoursPerWeek;
  final DateTime? targetDeadline;

  const PacingPreferences({
    required this.availableHoursPerWeek,
    this.targetDeadline,
  });

  PacingPreferences copyWith({
    int? availableHoursPerWeek,
    DateTime? targetDeadline,
  }) {
    return PacingPreferences(
      availableHoursPerWeek: availableHoursPerWeek ?? this.availableHoursPerWeek,
      targetDeadline: targetDeadline ?? this.targetDeadline,
    );
  }
}
```

### 2.2. Persistence Layer Updates

To support Isar local database storage:
1. Define `@collection` annotated top-level collection class `PacingPreferencesIsar` with a fixed ID of `1` (for singleton management).
2. Define `@embedded` annotated Isar models: `LearningResourceIsar`.
3. Add fields to `RoadmapNodeIsar` matching `RoadmapNode` upgrades (enum status mapped as String, embedded resource list, scheduled dates, etc.).
4. Update `IsarStorageRepository` and `StorageRepository` to include:
   ```dart
   Future<void> savePacingPreferences(PacingPreferences preferences);
   Future<PacingPreferences?> getPacingPreferences();
   ```

To run code generation:
```powershell
cd app
dart run build_runner build --delete-conflicting-outputs
```

---

## 3. AI / Node Expansion Design (R2)

### 3.1. Structured Output JSON Schema

When expanding a node, the AI client MUST return exactly the following JSON structure. It strictly excludes URL fields, requiring search queries:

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
      "description": "Deep-dive explanation of topics, learning objectives, and concepts."
    },
    "refinedEffortHours": {
      "type": "integer",
      "minimum": 1,
      "description": "Nominal effort hours required specifically for this node's tasks."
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
          "searchQuery": { 
            "type": "string", 
            "description": "Structured search query to find this resource (e.g. MDN or official documentation search terms). Must NOT be a URL."
          },
          "description": { "type": "string" }
        },
        "required": ["title", "type", "searchQuery", "description"]
      },
      "minItems": 1
    },
    "milestones": {
      "type": "array",
      "items": { "type": "string" },
      "minItems": 1,
      "description": "Verifiable deliverables or assessments to mark node completion."
    }
  },
  "required": [
    "title", 
    "description", 
    "refinedEffortHours", 
    "tasks", 
    "resources", 
    "milestones"
  ]
}
```

### 3.2. AI Validation and Repair Loop

In `DefaultAICoachRepository.expandNodeDetail(RoadmapNode node, CareerDNA dna)`, we implement a validation and repair loop of up to 3 retries:

1. **Invoke AI Model**: Send the expansion request using the structured system prompt (`node_expansion_prompt.dart`).
2. **Schema & URL Validation**:
   - If JSON format is invalid, or schema parameters are missing, or any string in `resources` matches a URL pattern, or the returned title does not match the node title (trimmed, case-insensitive check):
     - Catch the error, log the exception, and construct a repair query in conversational history.
     - Directive: `"The response violated the contract. Correct it: (1) Output search queries, not URLs. (2) Match the JSON schema exactly. Return JSON only."`
     - Loop up to 3 times.
3. **Fallback**: If all 3 retries fail, return a structured fallback response containing pre-constructed local template tasks and resource queries based on the node's `skillTags` to ensure a smooth, uninterrupted user experience.

---

## 4. Progression & Pacing Systems (R3)

### 4.1. Cycle Detection Logic Reuse

Rather than duplicating the DFS cycle detection logic, we extract the `_rejectCycles` method from `GenerateRoadmapUseCase` into a common class `CycleDetector`:

```dart
// app/lib/features/career_path/domain/utils/cycle_detector.dart
class CycleDetector {
  static void rejectCycles(Map<String, List<String>> prerequisites) {
    final visiting = <String>{};
    final visited = <String>{};

    void visit(String nodeId) {
      if (visited.contains(nodeId)) return;
      if (!visiting.add(nodeId)) {
        throw const FormatException('Roadmap prerequisites contain a cycle.');
      }
      final prereqs = prerequisites[nodeId] ?? const [];
      for (final prerequisite in prereqs) {
        visit(prerequisite);
      }
      visiting.remove(nodeId);
      visited.add(nodeId);
    }

    for (final nodeId in prerequisites.keys) {
      visit(nodeId);
    }
  }
}
```

### 4.2. Pacing Preferences Flow & Storage

1. **Pre-generation Screen Configuration**: In the UI, the user is prompted to set `PacingPreferences` (`availableHoursPerWeek` and optionally `targetDeadline`) BEFORE clicking "Generate My Path".
2. **Input Validation Guard**: The UI and application code must enforce `availableHoursPerWeek >= 1`.
3. **Persistence**: These preferences are saved locally via `StorageRepository.savePacingPreferences(preferences)`.
4. **Change Pace Dialog**: An adjustable dialog is provided on the roadmap view, permitting users to modify these values on-the-fly. Saving updates the database and triggers Use Case recalculation.

### 4.3. Clean Architecture Pacing Calculation (`CalculateRoadmapPacingUseCase`)

In compliance with **ARCH-002** (business logic Application Layer only), all scheduling, topological sorting, and date calculations are handled by `CalculateRoadmapPacingUseCase` in `app/lib/features/career_path/application/`:

```dart
class CalculateRoadmapPacingUseCase {
  final StorageRepository _storageRepo;

  CalculateRoadmapPacingUseCase(this._storageRepo);

  Future<Roadmap> execute(Roadmap roadmap, PacingPreferences preferences) async {
    final nodes = roadmap.stages.expand((s) => s.nodes).toList();
    
    // 1. Referential integrity and cycle detection
    final nodeIds = nodes.map((n) => n.id).toSet();
    final prerequisites = <String, List<String>>{};
    for (final node in nodes) {
      for (final reqId in node.prerequisiteIds) {
        if (!nodeIds.contains(reqId)) {
          throw ArgumentError('Prerequisite ID "$reqId" referenced by node "${node.id}" does not exist.');
        }
      }
      prerequisites[node.id] = node.prerequisiteIds;
    }
    CycleDetector.rejectCycles(prerequisites);

    // 2. Topological Sort (Linear sequence)
    final sortedIds = _topologicalSort(prerequisites);

    // 3. Sequential Scheduling calculations
    final hoursPerWeek = preferences.availableHoursPerWeek >= 1 ? preferences.availableHoursPerWeek : 10;
    final today = DateTime.now();
    
    final scheduledStartDateMap = <String, DateTime>{};
    final scheduledEndDateMap = <String, DateTime>{};

    for (final nodeId in sortedIds) {
      final node = nodes.firstWhere((n) => n.id == nodeId);
      
      if (node.status == NodeCompletionState.completed) {
        // If completed, its scheduling boundaries align with actual work bounds
        scheduledStartDateMap[nodeId] = node.startedAt ?? today;
        scheduledEndDateMap[nodeId] = node.completedAt ?? today;
      } else {
        // Find start date based on completion dates of completed prereqs AND scheduled ends of incomplete prereqs
        var calculatedStart = today;
        for (final reqId in node.prerequisiteIds) {
          final reqNode = nodes.firstWhere((n) => n.id == reqId);
          DateTime prereqEndDate;
          if (reqNode.status == NodeCompletionState.completed) {
            prereqEndDate = reqNode.completedAt ?? today;
          } else {
            prereqEndDate = scheduledEndDateMap[reqId] ?? today;
          }
          if (prereqEndDate.isAfter(calculatedStart)) {
            calculatedStart = prereqEndDate;
          }
        }
        
        final durationDays = (node.effectiveEffort / hoursPerWeek) * 7.0;
        final calculatedEnd = calculatedStart.add(Duration(days: durationDays.round()));
        
        scheduledStartDateMap[nodeId] = calculatedStart;
        scheduledEndDateMap[nodeId] = calculatedEnd;
      }
    }

    // 4. Map schedules back to Roadmap stages
    final updatedStages = roadmap.stages.map((stage) {
      final updatedNodes = stage.nodes.map((node) {
        return node.copyWith(
          scheduledStartDate: scheduledStartDateMap[node.id],
          scheduledEndDate: scheduledEndDateMap[node.id],
        );
      }).toList();
      return stage.copyWith(nodes: updatedNodes);
    }).toList();

    final updatedRoadmap = roadmap.copyWith(stages: updatedStages);
    await _storageRepo.saveRoadmap(updatedRoadmap);
    return updatedRoadmap;
  }

  List<String> _topologicalSort(Map<String, List<String>> prerequisites) {
    final visited = <String>{};
    final order = <String>[];

    void visit(String nodeId) {
      if (visited.contains(nodeId)) return;
      for (final prereq in prerequisites[nodeId] ?? const []) {
        visit(prereq);
      }
      visited.add(nodeId);
      order.add(nodeId);
    }

    for (final id in prerequisites.keys) {
      visit(id);
    }
    return order;
  }
}
```

### 4.4. Node Completion Invariant & UX Reopening Guard

Nodes must **never** auto-complete when checklists are finished. Node completion requires:
1. `allTasksAndMilestonesChecked` is true (all checkbox states are marked completed).
2. AND the user explicitly clicks the "Mark as Complete" button on the screen.
3. Upon clicking, the node status is updated to `NodeCompletionState.completed` and `completedAt = DateTime.now()`. This triggers recursive cascading unlocking of downstream dependent nodes.

#### UX Reopening Guard:
- If the user attempts to uncheck a completed task/milestone:
  - If any downstream nodes are already marked `completed`, block the action and display a warning toast: `"Cannot reopen: Downstream nodes are already completed."`
  - Otherwise, revert status to `unlocked`, clear `completedAt`, and recursively set dependent downstream nodes back to `locked` state.
  - **Checklist Retention**: The checkboxes (represented in `taskCompletionStates` and `milestoneCompletionStates`) in locked downstream nodes MUST remain checked so that user progress is preserved if the path is unlocked again later.

---

## 5. UI & Interaction Flows (R4)

### 5.1. UI Flow Transitions
* **Unlocked/Completed Nodes**: Clicking a card navigates to `/node-details/:nodeId`.
* **Locked Nodes**: Clicking shows a Modal Bottom Sheet detailing prerequisite dependencies:
  - *"Prerequisites incomplete: Complete [Prerequisite A Title] to unlock this step."*
* **Locked Styling**: Locked cards are rendered with `0.5` opacity and display a clear custom lock icon.

### 5.2. Router Integration
Add the details sub-route in `app_router.dart`:
```dart
GoRoute(
  path: '/node-details/:nodeId',
  builder: (context, state) {
    final nodeId = state.pathParameters['nodeId']!;
    return NodeDetailsScreen(nodeId: nodeId);
  },
)
```

---

## 6. Test & Adversarial Review & Bug Fix (R5)

### 6.1. Stale AI State on Restart Fix

The stale AI state occurs because:
1. `generateRoadmap()` does not persist the updated `InterviewStatus.roadmapReady` state in local storage when generation completes.
2. In `InterviewController._init()`, the app starts and loads `chatData['status']` (which is still stuck on `generationAvailable`), prompting the user to regenerate instead of showing the path.

#### The Exact, Smallest Fix:
In `InterviewController._init()`, check if a valid roadmap exists in storage. If it does, override the status to `roadmapReady`. Also, if the chat history is interrupted (the last message is a user message), trigger `_evaluate()` to recover the AI response.

#### Riverpod Dispose Guard:
To prevent `StateError: Cannot use provider after it was disposed` crashes (common with `autoDispose` controllers), the controller must check if `mounted` is true before updating state in all async methods (`_init()`, `sendMessage()`, and `_evaluate()`).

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

      // Fix: Override status if a roadmap has already been generated
      final roadmap = await _storageRepo.getRoadmap();
      if (roadmap != null) {
        status = InterviewStatus.roadmapReady;
      }

      if (!mounted) return; // Dispose check
      
      state = state.copyWith(
        dna: savedDna ?? CareerDNA(),
        chatHistory: history,
        status: savedDna == null ? InterviewStatus.interviewing : status,
      );

      // Force evaluate if history was interrupted mid-flow
      if (status == InterviewStatus.interviewing &&
          (history.isEmpty || (history.isNotEmpty && history.last['role'] == 'user'))) {
        await _evaluate();
      }
    } catch (error) {
      if (mounted) {
        state = state.copyWith(error: error.toString());
      }
    } finally {
      if (mounted) {
        state = state.copyWith(isLoading: false);
      }
    }
  }
```

### 6.2. Stale AI Bug Regression Test Design

We add the following regression test cases in `app/test/features/career_path/interview_progression_test.dart`:

```dart
test('stale AI state fix: loads roadmapReady when a roadmap exists on restart', () async {
  // 1. Arrange: save a completed DNA, a roadmap, and chat history with status 'generationAvailable'
  final dna = CareerDNA(
    targetRole: 'Flutter Architect',
    currentProficiency: 'Senior',
    backgroundSkills: ['Dart', 'Riverpod'],
    isComplete: true,
  );
  final roadmap = Roadmap(
    id: 'roadmap-1',
    generatedForRole: 'Flutter Architect',
    title: 'Architect Path',
    summary: 'Plan',
    estimatedDuration: '3 months',
    stages: [],
  );
  
  await fakeStorage.saveCareerDNA(dna);
  await fakeStorage.saveRoadmap(roadmap);
  await fakeStorage.saveChatState(
    [{'role': 'user', 'content': 'Yes, build it.'}, {'role': 'assistant', 'content': 'Done.'}],
    InterviewStatus.generationAvailable.name, // Saved status is NOT roadmapReady
  );

  // 2. Act: Initialize container and controller
  final container = createContainer();
  await Future.delayed(Duration.zero); // Let _init execute

  // 3. Assert: Verify the controller overrides status to roadmapReady
  final state = container.read(interviewControllerProvider);
  expect(state.status, InterviewStatus.roadmapReady);
});

test('interrupted flow: triggers evaluate if history ends with user message on restart', () async {
  // 1. Arrange: save DNA and history ending with user message (e.g. crash before reply)
  final dna = CareerDNA(targetRole: 'Dev');
  await fakeStorage.saveCareerDNA(dna);
  await fakeStorage.saveChatState(
    [{'role': 'user', 'content': 'My background is in React.'}],
    InterviewStatus.interviewing.name,
  );

  // Configure mock AI response
  mockAiRepo.nextResult = InterviewEvaluationResult(
    assistantResponse: 'Understood. Tell me more.',
    updatedCareerDNA: dna,
    identifiedInformationGaps: [],
    nextQuestion: 'Any Dart experience?',
    sufficientForRoadmap: false,
    completionReason: '',
  );

  // 2. Act: Initialize controller
  final container = createContainer();
  await Future.delayed(Duration.zero); // Wait for _init and evaluate to complete

  // 3. Assert: Verify _evaluate was called and assistant message is populated
  final state = container.read(interviewControllerProvider);
  expect(state.chatHistory.last['role'], 'assistant');
  expect(state.chatHistory.last['content'], contains('Understood. Tell me more.'));
});
```

---

## 7. Parallel Execution & File-Ownership Mappings

Work can be split among three developer tracks with zero overlap:

| Track | Scope | Target Files |
|---|---|---|
| **Track A** | Models, Persistence & Cycle Detector | `roadmap_node.dart`, `roadmap.dart`, `roadmap_stage.dart`, `pacing_preferences.dart` (new), `cycle_detector.dart` (new), `roadmap_node_isar.dart`, `roadmap_stage_isar.dart`, `roadmap_isar.dart`, `pacing_preferences_isar.dart` (new), `isar_storage_repository.dart` |
| **Track B** | AI Contracts, Repair Loop & Use Case | `node_expansion_prompt.dart`, `default_ai_coach_repository.dart`, `ai_coach_repository.dart`, `calculate_roadmap_pacing_use_case.dart` (new) |
| **Track C** | UI, Navigation & Controller Bugfix | `career_path_screen.dart`, `node_details_screen.dart` (new), `change_pace_dialog.dart` (new), `app_router.dart`, `interview_controller.dart` |

---

## 8. Final Readiness Declaration

`DAY_4_READINESS = GO`

### Rationale:
- Clear separation of concerns mapping directly to Clean Architecture layers.
- Dry enforcement via shared `CycleDetector` class.
- Strict schema safety rules eliminating URL hallucinations in resource listings.
- Proper checkbox state management combined with explicit user confirmation for node completion.
- Exact and minimal fix for the stale AI restart bug, keeping states consistent with local database records.
