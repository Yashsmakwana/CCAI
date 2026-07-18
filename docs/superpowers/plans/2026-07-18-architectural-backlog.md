# Architectural Backlog Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Address and implement all seven architectural improvements from `architectural_backlog.md` to optimize lookups, isolate widget rebuilds, enforce schema safety, decouple repository logic, render structured research screens, and support multi-workspace databases.

**Architecture:** Use Clean Architecture boundaries. Expose calculated index mappings in State notifiers; version layouts with integers; extract repository helper algorithms into independent utility units; map LLM output schemas to structured models; and replace static database keys with dynamic ID routing.

**Tech Stack:** Dart, Flutter, Riverpod, Isar Database

## Global Constraints
- Do not use external network packages beyond those already defined in pubspec.yaml.
- Ensure all 58 existing unit and widget tests pass on every task integration.
- Strictly adhere to Clean Architecture boundary imports (Domain must not import Data or Presentation).

---

### Task 1: Roadmap Node Lookup Optimization ($O(1)$ lookups)

**Files:**
- Modify: `app/lib/features/career_path/presentation/roadmap_state.dart`
- Modify: `app/lib/features/career_path/application/roadmap_notifier.dart`
- Modify: `app/lib/features/career_path/presentation/career_path_screen.dart`
- Test: `app/test/features/career_path/roadmap_notifier_test.dart`

**Interfaces:**
- Consumes: `Roadmap` entity.
- Produces: `nodeLookup` property mapping `nodeId` to `RoadmapNode` within `RoadmapState`.

- [ ] **Step 1: Update RoadmapState to hold a node lookup map**
  Modify [roadmap_state.dart](file:///D:/Projects/CCAI/app/lib/features/career_path/presentation/roadmap_state.dart) to define a computed or final `Map<String, RoadmapNode> nodeLookup` property.
  ```dart
  // Inside RoadmapState class:
  final Map<String, RoadmapNode> nodeLookup;
  ```
  Ensure the constructor maps this field and defaults to `const {}`. Add it to `copyWith`.

- [ ] **Step 2: Calculate the lookup map during state transition**
  Modify [roadmap_notifier.dart](file:///D:/Projects/CCAI/app/lib/features/career_path/application/roadmap_notifier.dart) to populate `nodeLookup` whenever `state.roadmap` is set or updated.
  ```dart
  Map<String, RoadmapNode> _buildNodeLookup(Roadmap? roadmap) {
    if (roadmap == null) return const {};
    final lookup = <String, RoadmapNode>{};
    for (final stage in roadmap.stages) {
      for (final node in stage.nodes) {
        lookup[node.id] = node;
      }
    }
    return lookup;
  }
  ```
  Update `state = state.copyWith(roadmap: roadmap, nodeLookup: _buildNodeLookup(roadmap))` across notifier methods.

- [ ] **Step 3: Update career_path_screen.dart to select from lookup map**
  Modify `_RoadmapNodeCard` in [career_path_screen.dart](file:///D:/Projects/CCAI/app/lib/features/career_path/presentation/career_path_screen.dart) to read the node directly from the lookup:
  ```dart
  final node = ref.watch(roadmapNotifierProvider.select((s) => s.nodeLookup[nodeId]));
  ```

- [ ] **Step 4: Run tests to verify lookups**
  Run: `flutter test`
  Expected: PASS

---

### Task 2: Layout Structure Versioning

**Files:**
- Modify: `app/lib/features/career_path/domain/entities/roadmap.dart`
- Modify: `app/lib/features/career_path/data/local/models/roadmap_isar.dart`
- Modify: `app/lib/features/career_path/presentation/career_path_screen.dart`

**Interfaces:**
- Consumes: `Roadmap` entity.
- Produces: `structuralVersion` integer property on `Roadmap`.

- [ ] **Step 1: Add structuralVersion to Roadmap entity**
  Add `final int structuralVersion;` to [roadmap.dart](file:///D:/Projects/CCAI/app/lib/features/career_path/domain/entities/roadmap.dart). Include it in the constructor, `copyWith`, and serialized helpers.

- [ ] **Step 2: Add structuralVersion to RoadmapIsar data model**
  Add `int? structuralVersion;` to [roadmap_isar.dart](file:///D:/Projects/CCAI/app/lib/features/career_path/data/local/models/roadmap_isar.dart). Map it back and forth between Isar and Domain entities. Regenerate Isar schemas if necessary by running `flutter pub run build_runner build --delete-conflicting-outputs` (only if offline generator works, otherwise map safely).

- [ ] **Step 3: Update career_path_screen.dart structural selector**
  Replace the string-based concatenation selector inside `_CareerPathBody` in [career_path_screen.dart](file:///D:/Projects/CCAI/app/lib/features/career_path/presentation/career_path_screen.dart) with:
  ```dart
  final structureVersion = ref.watch(roadmapNotifierProvider.select(
    (s) => s.roadmap?.structuralVersion ?? 0,
  ));
  ```

- [ ] **Step 4: Run tests to verify structural version builds**
  Run: `flutter test`
  Expected: PASS

---

### Task 3: Entity Value-Equality Refactoring

**Files:**
- Modify: `app/lib/features/career_path/domain/entities/learning_resource.dart`
- Modify: `app/lib/features/career_path/domain/entities/pacing_preferences.dart`

**Interfaces:**
- Consumes: Domain entities.
- Produces: Overridden value-equality `operator ==` and `hashCode` implementations.

- [ ] **Step 1: Overide operator == in LearningResource**
  Modify [learning_resource.dart](file:///D:/Projects/CCAI/app/lib/features/career_path/domain/entities/learning_resource.dart) to override `operator ==` comparing `title`, `type`, `searchQuery`, and `description`. Overide `hashCode`.

- [ ] **Step 2: Overide operator == in PacingPreferences**
  Modify [pacing_preferences.dart](file:///D:/Projects/CCAI/app/lib/features/career_path/domain/entities/pacing_preferences.dart) to override `operator ==` and `hashCode` comparing speed preferences, targets, and dates.

- [ ] **Step 3: Verify tests**
  Run: `flutter test`
  Expected: PASS

---

### Task 4: Schema Migration & Validation Layer

**Files:**
- Create: `app/lib/features/career_path/data/utils/roadmap_schema_migrator.dart`
- Modify: `app/lib/features/career_path/data/repositories/default_ai_coach_repository.dart`

**Interfaces:**
- Consumes: Raw JSON map.
- Produces: Sanitized, schema-validated JSON map.

- [ ] **Step 1: Create schema migrator utility**
  Create `roadmap_schema_migrator.dart`. Add methods to normalize keys (e.g. converting `description` to `briefDescription` or migrating old property names):
  ```dart
  class RoadmapSchemaMigrator {
    static Map<String, dynamic> migrate(Map<String, dynamic> raw) {
      final migrated = Map<String, dynamic>.from(raw);
      // Example: migrate legacy detail key names
      if (migrated.containsKey('deepDetail') && !migrated.containsKey('description')) {
        migrated['description'] = migrated['deepDetail'];
      }
      return migrated;
    }
  }
  ```

- [ ] **Step 2: Integrate migrator into DefaultAICoachRepository**
  In [default_ai_coach_repository.dart](file:///D:/Projects/CCAI/app/lib/features/career_path/data/repositories/default_ai_coach_repository.dart), execute `RoadmapSchemaMigrator.migrate(data)` in the json decoding phase before running validations.

- [ ] **Step 3: Run tests**
  Run: `flutter test`
  Expected: PASS

---

### Task 5: Repository Segregation

**Files:**
- Create: `app/lib/features/career_path/data/repositories/llm_client.dart`
- Create: `app/lib/features/career_path/data/utils/llm_response_parser.dart`
- Modify: `app/lib/features/career_path/data/repositories/default_ai_coach_repository.dart`

**Interfaces:**
- Consumes: Low-level API parameters.
- Produces: Segregated helper methods.

- [ ] **Step 1: Create LlmClient class**
  Move raw text generation retry and transient retry backoff algorithms out of `DefaultAICoachRepository` into `LlmClient`.

- [ ] **Step 2: Create LlmResponseParser**
  Move regex extraction, code fence cleaning, and JSON string formatting to `LlmResponseParser`.

- [ ] **Step 3: Clean up DefaultAICoachRepository**
  Refactor `DefaultAICoachRepository` to delegate network tasks to `LlmClient` and JSON formatting to `LlmResponseParser`.

- [ ] **Step 4: Run tests**
  Run: `flutter test`
  Expected: PASS

---

### Task 6: Structured Research Reports

**Files:**
- Create: `app/lib/features/career_path/domain/entities/research_report.dart`
- Modify: `app/lib/features/career_path/data/ai/prompts/node_expansion_prompt.dart`
- Modify: `app/lib/features/career_path/presentation/node_details_screen.dart`

**Interfaces:**
- Consumes: JSON search data.
- Produces: Rich native Flutter component widgets mapping `ResearchReport` content fields.

- [ ] **Step 1: Define ResearchReport entity**
  Create `research_report.dart` mapping sections: Goal Understanding, Executive Summary, Architecture, Roadmap, Testing, UX Opportunities, Performance, Risks, and final recommendations.

- [ ] **Step 2: Update prompt to return JSON research report**
  Update `nodeExpansionSystemPrompt` to demand the structured JSON properties instead of a flat Markdown string.

- [ ] **Step 3: Render native details view**
  Modify [node_details_screen.dart](file:///D:/Projects/CCAI/app/lib/features/career_path/presentation/node_details_screen.dart) to show collapsible accordion cards using native ExpansionTile widgets for each research section.

- [ ] **Step 4: Run tests**
  Run: `flutter test`
  Expected: PASS

---

### Task 7: Multi-Workspace Database Schema

**Files:**
- Modify: `app/lib/features/career_path/data/local/isar_storage_repository.dart`

**Interfaces:**
- Consumes: Roadmap queries.
- Produces: Dynamic roadmap ID routing instead of hardcoded ID `1`.

- [ ] **Step 1: Replace hardcoded ID queries in IsarStorageRepository**
  In [isar_storage_repository.dart](file:///D:/Projects/CCAI/app/lib/features/career_path/data/local/isar_storage_repository.dart), update read/write methods to query using specific roadmap IDs rather than a static ID of `1`.

- [ ] **Step 2: Verify all tests continue to pass**
  Run: `flutter test`
  Expected: PASS
