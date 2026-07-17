# Architectural Backlog & Future Evolution Plan

Based on the latest architectural review, this document outlines the future design backlog of CareerCraft AI. These items represent the next level of technical scaling, lookup efficiency, and structural safety.

---

## 1. Roadmap Node Lookup Optimization ($O(1)$ instead of $O(n)$)
*   **Current State:** Every `_RoadmapNodeCard` performs a nested scan over all stages and nodes to locate its domain properties:
    ```dart
    for (final stage in stages)
      for (final node in stage.nodes)
        if (node.id == nodeId) return node;
    ```
    For large roadmaps, this results in an $O(n)$ search complexity per card during rendering.
*   **Target State:** Expose a pre-calculated index map inside `RoadmapState` (updated exactly once during state generation/update in the notifier):
    ```dart
    final Map<String, RoadmapNode> nodeLookup;
    ```
    Cards will select directly from this map using:
    ```dart
    final node = ref.watch(roadmapNotifierProvider.select((s) => s.nodeLookup[nodeId]));
    ```
    This reduces lookup complexity to a deterministic **$O(1)$** lookup.

---

## 2. Layout Structure Versioning
*   **Current State:** Rebuild isolation of the parent screen utilizes string concatenation serialization (`stageTitle:objective:id,id,id`) to check for structural changes.
*   **Target State:** Introduce a `structuralVersion` integer field in the `Roadmap` entity. Increment this counter only when stages are added/removed, node counts change, or pacing modifies the list topology.
*   The parent screen will isolate rebuilds by watching this integer key:
    ```dart
    final structureVersion = ref.watch(roadmapNotifierProvider.select((s) => s.roadmap?.structuralVersion ?? 0));
    ```
    This removes string allocation overhead, reducing layout comparison to a fast integer equality check.

---

## 3. Boilerplate Equality Migration (Freezed / Equatable)
*   **Current State:** Classes like `RoadmapNode` use manually written `operator ==` and `hashCode` overrides.
*   **Target State:** Integrate `Freezed` code generation annotations or extend `Equatable` across all domain entities. This enforces robust value-equality checks without the risk of manual mismatch errors when new fields are added.

---

## 4. Schema Migration & Validation Layer
*   **Current State:** If local schemas or LLM JSON outputs change slightly, parsing immediately falls back to the repair loop or fails.
*   **Target State:** Establish an explicit migration pipeline before the LLM repair logic is invoked:
    ```
    Raw JSON -> Version Check -> Schema Migration -> JSON Schema Validator -> Domain Builder
    ```
    If an old schema version is loaded from local db, execute programmatic migrations (e.g. mapping legacy parameters) before marking formatting as corrupted.

---

## 5. Repository Segregation
*   **Current State:** `DefaultAICoachRepository` handles network requests, retries, regex extraction, validation checks, and LLM repair orchestrations.
*   **Target State:** Segregate the repository layer into focused single-responsibility services:
    *   `AIClient`: Wraps raw HTTP endpoints and implements transient retry/backoff policies.
    *   `LlmResponseParser`: Extracts and sanitizes JSON blocks from raw LLM strings.
    *   `RoadmapValidator`: Executes domain/schema rules verification.
    *   `LlmRepairEngine`: Orchestrates correction prompts and recursive correction loops.

---

## 6. Structured Research Reports
*   **Current State:** Deep research results return markdown strings rendered inside a generic `MarkdownBody` widget.
*   **Target State:** Shift the LLM response schema from flat markdown to a fully structured JSON domain object:
    ```json
    {
      "goalUnderstanding": "...",
      "recommendedArchitecture": "...",
      "implementationRoadmap": [ ... ],
      "testingPipeline": "..."
    }
    ```
    Map this structure into a `ResearchReport` domain entity and render it using customized, native Flutter widgets. This unlocks rich UX features like collapsible stages, tags filter, text searching, and copy-to-clipboard blocks.

---

## 7. Multi-Workspace Database Schema
*   **Current State:** Isar collections use a hardcoded ID `1` to persist user configs, assuming a single local path.
*   **Target State:** Support concurrent multi-workspace tracking by refactoring schemas to use `workspaceId` as a composite key. Replace ID `1` queries with localized dynamic queries based on active routing contexts.
