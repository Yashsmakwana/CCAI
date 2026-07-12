## 2026-07-12T22:28:03Z

Role: Track A Implementer
Working Directory: D:\Projects\CCAI\.agents\teamwork_preview_worker_track_a

Your task is to implement "Track A: Domain, Data, Storage & Cycle Detector" for the Day 4 plan of CareerCraft AI.
Please read and follow the CareerCraft core engineering policy skill: D:\Projects\CCAI\.agents\skills\careercraft-core\SKILL.md.

### Detailed Requirements for Track A:
1. Implement the enum `NodeCompletionState` in `app/lib/features/career_path/domain/entities/node_completion_state.dart`. Values: `locked`, `unlocked`, `completed`.
2. Implement the value object `LearningResource` in `app/lib/features/career_path/domain/entities/learning_resource.dart`. Fields:
   - `final String id;`
   - `final String title;`
   - `final String type;` // enum/string e.g. "documentation", "article", etc.
   - `final String searchQuery;`
   - `final String description;`
   - A const constructor with all fields required.
3. Implement `PacingPreferences` value object in `app/lib/features/career_path/domain/entities/pacing_preferences.dart`. Fields:
   - `final int availableHoursPerWeek;`
   - `final DateTime? targetDeadline;`
   - A const constructor and a `copyWith` method.
4. Upgrade `RoadmapNode` in `app/lib/features/career_path/domain/entities/roadmap_node.dart` to support tracking detailed checkpoints and pacing:
   - Replace `bool isUnlocked` and `bool isCompleted` with `NodeCompletionState status`. Note: to prevent breaking other files, preserve compatibility by exposing these getters:
     - `bool get isUnlocked => status != NodeCompletionState.locked;`
     - `bool get isCompleted => status == NodeCompletionState.completed;`
   - Add fields:
     - `final String? deepDetail;`
     - `final List<LearningResource> resources;`
     - `final List<String> tasks;`
     - `final List<String> milestones;`
     - `final Map<String, bool> taskCompletionStates;`
     - `final Map<String, bool> milestoneCompletionStates;`
     - `final DateTime? startedAt;`
     - `final DateTime? completedAt;`
     - `final DateTime? scheduledStartDate;`
     - `final DateTime? scheduledEndDate;`
     - `final int? estimatedEffortHours;`
     - `final int? refinedEffortHours;`
   - Implement getter `int get effectiveEffort => refinedEffortHours ?? estimatedEffortHours ?? 10;`
   - Implement getter `bool get allTasksAndMilestonesChecked` (if tasks and milestones are empty, return false. Otherwise, check that every task/milestone in `tasks`/`milestones` is mapped to true in `taskCompletionStates`/`milestoneCompletionStates`).
   - Implement `copyWith` and update the constructor. Ensure default values (like empty lists/maps) are set.
5. Upgrade `RoadmapStage` in `app/lib/features/career_path/domain/entities/roadmap_stage.dart` to support `copyWith` (e.g. for copying stages with updated nodes list).
6. Extract cycle-detection logic:
   - Remove/extract the `_rejectCycles` method from `app/lib/features/career_path/application/generate_roadmap_use_case.dart`.
   - Create a shared `CycleDetector` class at `app/lib/features/career_path/domain/utils/cycle_detector.dart` containing:
     ```dart
     class CycleDetector {
       static void rejectCycles(Map<String, List<String>> prerequisites) { ... }
     }
     ```
   - Update `GenerateRoadmapUseCase` to import and call `CycleDetector.rejectCycles(prerequisites)` instead of its local `_rejectCycles` method.
7. Upgrade Isar models under `app/lib/features/career_path/data/local/models/`:
   - Create `pacing_preferences_isar.dart` mapping `PacingPreferences` to an Isar collection with a fixed ID of 1 (for singleton management).
   - Update `roadmap_node_isar.dart` to include all the new fields in `RoadmapNode`, mapping `NodeCompletionState` as a String/Enum, embedding `LearningResourceIsar`, and mapping date and effort fields.
   - Update `roadmap_stage_isar.dart` and `roadmap_isar.dart` to ensure they map the updated models and entities cleanly.
   - Create embedded model `learning_resource_isar.dart` if needed.
   - Run the build generator to regenerate the `.g.dart` files:
     `dart run build_runner build --delete-conflicting-outputs` (make sure to run this command in the `app` directory).
8. Update `StorageRepository` (`app/lib/features/career_path/domain/repositories/storage_repository.dart`) and `IsarStorageRepository` (`app/lib/features/career_path/data/local/isar_storage_repository.dart`) to include:
   - `Future<void> savePacingPreferences(PacingPreferences preferences);`
   - `Future<PacingPreferences?> getPacingPreferences();`
   - Implement these functions in `IsarStorageRepository` using `PacingPreferencesIsar` collection with a fixed ID of 1.

### Mandatory Verification:
- Run the build runner inside `app/` and ensure it completes successfully.
- Verify `flutter analyze` runs without errors.
- Verify `flutter test` completes successfully.

### Output Requirements:
- Update progress in `.agents/teamwork_preview_worker_track_a/progress.md` periodically.
- Write a final handoff report to `.agents/teamwork_preview_worker_track_a/handoff.md`.
- Send a message to parent (Recipient ID: 1c5200de-e542-413d-9ab7-5fbf74f5712b) when complete, containing the path to your handoff.

### MANDATORY INTEGRITY WARNING:
DO NOT CHEAT. All implementations must be genuine. DO NOT hardcode test results, create dummy/facade implementations, or circumvent the intended task. A Forensic Auditor will independently verify your work. Integrity violations WILL be detected and your work WILL be rejected.
