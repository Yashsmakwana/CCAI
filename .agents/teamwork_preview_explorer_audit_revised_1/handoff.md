# Day 4 Codebase Audit Handoff Report

## 1. Observation

During a comprehensive codebase audit of the CareerCraft AI MVP, the following exact files, structures, and behaviors were observed:

### Domain Entities & Models
* **`app/lib/features/career_path/domain/entities/roadmap_node.dart`**: Holds domain state for individual node items. Currently defines:
  ```dart
  class RoadmapNode {
    final String id;
    final String title;
    final String briefDescription;
    final String whyThisMatters;
    final String estimatedDuration;
    final List<String> skillTags;
    final List<String> prerequisiteIds;
    final bool isUnlocked;
    final bool isCompleted;
    
    // Expanded details (populated later)
    final String? deepDetail;
    final List<String> tasks;
    // ...
  }
  ```
  It lacks fields for `estimatedEffortHours`, `refinedEffortHours`, `milestones`, `taskCompletionStates`, `milestoneCompletionStates`, and search-based `resources`.
* **`app/lib/features/career_path/domain/entities/roadmap.dart`**: Defines high-level roadmap container. Currently holds `estimatedDuration` as a `String` (lines 8, 16, 25, 33).
* **`app/lib/features/career_path/domain/entities/roadmap_stage.dart`**: Simply defines linear roadmap stages grouping nodes (lines 3-15).

### AI Coach & Repositories
* **`app/lib/features/career_path/domain/repositories/ai_coach_repository.dart`**: Declares high-level skeletons (line 15) and node expansion (line 18):
  ```dart
  Future<RoadmapNode> expandNodeDetail(RoadmapNode node, CareerDNA dna);
  ```
* **`app/lib/features/career_path/data/repositories/default_ai_coach_repository.dart`**:
  * `generateRoadmapSkeleton` has a retry/repair loop implementing up to 3 attempts with chat history (lines 135-180).
  * `expandNodeDetail` (lines 194-218) does **not** have a retry/repair loop and does not perform structured validations on fields like `tasks` or verify that urls are absent.
* **`app/lib/features/career_path/data/ai/prompts/node_expansion_prompt.dart`**: Mentions outputting only `deepDetail` and `tasks` in JSON (lines 1-10).

### Cycle Detection Algorithm
* **`app/lib/features/career_path/application/generate_roadmap_use_case.dart`**: Implements DFS cycle detection in a private method `_rejectCycles` (lines 136-155):
  ```dart
  void _rejectCycles(Map<String, List<String>> prerequisites) {
    final visiting = <String>{};
    final visited = <String>{};

    void visit(String nodeId) {
      if (visited.contains(nodeId)) return;
      if (!visiting.add(nodeId)) {
        throw FormatException('Roadmap prerequisites contain a cycle.');
      }
      for (final prerequisite in prerequisites[nodeId]!) {
        visit(prerequisite);
      }
      visiting.remove(nodeId);
      visited.add(nodeId);
    }

    for (final nodeId in prerequisites.keys) {
      visit(nodeId);
    }
  }
  ```

### Local Persistence
* **`app/lib/features/career_path/data/local/models/roadmap_node_isar.dart`**: Maps `RoadmapNode` properties to Isar database fields (lines 7-50). Does not support new effort fields, milestones, resource objects, or pacing values.
* **`app/lib/features/career_path/data/local/isar_storage_repository.dart`**: Implements basic persistence operations. Does not declare methods for local storing of pacing preferences.

### UI & Navigation
* **`app/lib/features/career_path/presentation/career_path_screen.dart`**:
  * Listens to `roadmapProvider` to render the roadmap view.
  * Node items are built via `_RoadmapNodeCard` (lines 58-78) which checks `node.isUnlocked` but does not navigate or trigger bottom sheets on tap.
* **`app/lib/core/router/app_router.dart`**: Declare top-level routes `/'`, `'/settings'`, and `'/path'`. It does not currently contain a `/node-details/:nodeId` route.

### Stale AI State Bug
* **`app/lib/features/career_path/presentation/interview_controller.dart`**:
  * `_init()` loads stored DNA and chat state (lines 65-90).
  * `generateRoadmap()` executes successfully but **fails to call** `_storageRepo.saveChatState` to persist the state change to `roadmapReady` in local storage (lines 194-224).
  * As a result, when the app restarts, `_init()` initializes the `InterviewController` status based purely on `chatData['status']` (which is still stuck in `generationAvailable` or `interviewing`), causing a stale state mismatch where the user is presented with the "Generate My Path" button instead of the roadmap.

---

## 2. Logic Chain

### Domain & Repository Upgrade
1. Since the progression system relies on integer-based pacing computations (`refinedEffortHours ?? estimatedEffortHours`), the `RoadmapNode` and `RoadmapNodeIsar` objects must hold these integer attributes.
2. In order to implement the node completion invariant (all tasks + all milestones completed + explicit confirm), `RoadmapNode` needs `milestones` (List of strings) as well as parallel lists `taskCompletionStates` and `milestoneCompletionStates` (List of booleans) to track checkboxes without immediately updating database-level completion.
3. Resources must consist of structured search queries rather than URLs. Hence, a new value object `Resource` must be introduced at the domain level containing `title`, `searchQuery`, and `type`, which is then embedded within `RoadmapNode` and stored as an embedded object type `ResourceIsar` in Isar.

### Cycle Detection Reuse
1. The cycle-detection DFS implementation `_rejectCycles` in `GenerateRoadmapUseCase` (lines 136-155) is fully functional and correct.
2. Extracting it to a class `CycleDetector` inside `app/lib/features/career_path/domain/utils/cycle_detector.dart` makes it reusable and testable without duplicating code.
3. Once extracted, `GenerateRoadmapUseCase` will call `CycleDetector.rejectCycles(prerequisites)` instead of running its own private method, keeping the implementation DRY.

### AI Node Expansion Contract & Reliability
1. To ensure the LLM never returns URLs, we will enforce a strict JSON Schema in `nodeExpansionSystemPrompt` and define search-based resources.
2. By adding a schema validator in the data repository, if the decoded JSON contains prohibited fields such as `recommendedUrl`, a `FormatException` is thrown.
3. Wrapping `expandNodeDetail` in a validation repair loop (up to 3 retries) matching the design pattern of `generateRoadmapSkeleton` guarantees that formatting/validation errors trigger a repair dialogue using conversation history before erroring out.

### Progression & Pacing Systems
1. Pre-generation config flow requires capturing `PacingPreferences` (`availableHoursPerWeek` and `targetDeadline`) before path creation. They will be stored locally via `StorageRepository.savePacingPreferences`.
2. A "Change Pace" dialog in the roadmap screen allows updating these preferences, triggering local save and immediate, dynamic date recalculation in UI controllers without rewriting or re-requesting the roadmap graph.
3. Calendar duration calculation:
   * `effectiveEffort = refinedEffortHours ?? estimatedEffortHours`
   * `durationDays = (effectiveEffort / availableHoursPerWeek) * 7`
   * Start Date of Node: `max(completion dates of prerequisiteIds, today)`
   * Target Completion Date of Node: `startDate + Duration(days: durationDays)`

### UI Navigation
1. Routing: Adding `/node-details/:nodeId` inside `app_router.dart` as a sub-path or sibling route resolves route lookups.
2. Oppacity & lock visual polish: Wrapping `_RoadmapNodeCard` in `Opacity` with `0.5` when locked and using `Icons.lock` delivers the visual requirements.
3. Modal bottom sheet: Tapping a locked node invokes `showModalBottomSheet` displaying prerequisite names, retrieved by map-matching `prerequisiteIds` against the roadmap node list.

### Stale AI State Bug Fix
1. Stale UI state is observed because the completed status is not persisted on successful roadmap generation.
2. The most robust, smallest fix is checking if the roadmap exists in Isar storage on initialization in `InterviewController._init()`.
3. If `await _storageRepo.getRoadmap() != null`, we immediately force `status = InterviewStatus.roadmapReady`, which aligns the state with the router redirect and avoids showing the stale interview flow.

---

## 3. Caveats

* **Isar Generator**: Modifying Isar model schemas (adding `RoadmapNodeIsar` properties or adding the new collection `PacingPreferencesIsar`) requires re-running `dart run build_runner build` to regenerate the `.g.dart` files.
* **Target Deadline Edge Cases**: If the user sets a `targetDeadline` that is impossible to meet given their `availableHoursPerWeek` and total roadmap effort hours, the UI should show a non-blocking warnings banner or offer to adjust `availableHoursPerWeek`.
* **Clean Architecture Boundary**: Avoid importing Flutter UI widgets or material packages inside the domain files (`cycle_detector.dart` or `pacing_preferences.dart`).

---

## 4. Conclusion

The architecture of the CareerCraft AI MVP is fully capable of supporting the Day 4 requirements. The proposed enhancements fit naturally within the existing Feature First layout. No architectural over-engineering is needed.

### Readiness Status
`DAY_4_READINESS = GO`

### Conflict-Free Parallel Execution Mapping
To allow development of the requirements without merge conflicts, work should be divided as follows:

| Owner | Module/Task | Targeted Files |
|---|---|---|
| **Dev A** | Domain Models & Persistence | `roadmap_node.dart`, `roadmap.dart`, `roadmap_stage.dart`, `roadmap_node_isar.dart`, `roadmap_stage_isar.dart`, `roadmap_isar.dart`, `isar_storage_repository.dart`, `storage_repository.dart`, `resource.dart` (new), `pacing_preferences.dart` (new), `pacing_preferences_isar.dart` (new) |
| **Dev B** | AI Contracts & Repair Loop | `node_expansion_prompt.dart`, `default_ai_coach_repository.dart`, `ai_coach_repository.dart` |
| **Dev C** | UI, Navigation & Bug Fix | `career_path_screen.dart`, `app_router.dart`, `interview_controller.dart`, `node_details_screen.dart` (new), `change_pace_dialog.dart` (new) |

---

## 5. Verification Method

To verify the audit findings and eventual implementation:

### 1. Build and Code Generation
After making model changes, execute code generation to rebuild Isar adapter definitions:
```powershell
# Run in D:\Projects\CCAI\app
dart run build_runner build --delete-conflicting-outputs
```

### 2. Test Execution
Run the full suite of unit and integration tests to verify no regressions:
```powershell
# Run in D:\Projects\CCAI\app
flutter test
```

### 3. Core Validation Checkpoints
* Check that `GenerateRoadmapUseCase` successfully passes `roadmap_generation_test.dart` after replacing the inline `_rejectCycles` with `CycleDetector.rejectCycles`.
* Verify that the interview screen correctly redirects to the roadmap screen on restart when a roadmap exists (reproduce the stale state bug and confirm it is resolved).
