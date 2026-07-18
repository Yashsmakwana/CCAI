# Technical Changelog: CareerCraft AI (CCAI)

This document provides a detailed, developer-grade breakdown of the architectural, data, state-management, and performance engineering changes executed across the CareerCraft AI project lifecycle.

---

## 1. Day 1 & Day 2: Architecture & Foundation
*Goal: Construct the Clean Architecture layout, local database schema, and initial AI client abstraction.*

### Architectural Architecture & Boundaries
*   **Separation of Concerns:** Organized the codebase into feature-first structures (`career_path`, `settings`) containing standard layer isolation:
    *   `domain`: Abstract repository definitions (`StorageRepository`, `AICoachRepository`), model entities (`Roadmap`, `RoadmapNode`, `CareerDNA`), and provider client interfaces (`AIProviderClient`).
    *   `data`: Concrete implementations of database and network clients (`IsarStorageRepository`, `DefaultAICoachRepository`, `OpenRouterAIProviderClient`).
    *   `presentation`: Notifier states, routing guards, and UI view controllers.
*   **Encrypted Storage:** Integrated `flutter_secure_storage` to form a secure key-value repository (`SecureCredentialStore` implementing `AICredentialStore`) to store Gemini/OpenRouter keys.

### Local Database Schema (Isar)
*   **Collection Mapping:** Defined Isar collections using `@collection` annotations. Maps are stored via relational mappings and custom serialized structures:
    *   `RoadmapIsar`: Serves as the database model mirroring the `Roadmap` domain entity. Stored using a fixed ID `1` to represent a single-user local state.
    *   `ChatHistoryIsar`: Holds prompt responses and messages. Delimited history was stored inside a flat list of strings.

---

## 2. Day 3 & Day 4: Logic & Progression Systems
*Goal: Implement state machine rules for career progress tracking, prerequisite verification, and pacing estimation.*

### Prerequisite Cycle Detection
*   **Algorithm:** Implemented `CycleDetector` utilizing a Depth-First Search (DFS) graph-traversal cycle-detection algorithm with recursion stack tracking (`visited` and `recStack` sets).
*   **Validation Rule:** Any attempt to save or generate a roadmap containing circular prerequisites (e.g., Node A depends on B, which depends on A) is immediately caught at the domain boundary, throwing a `FormatException` and rejecting persistency.

### Pacing & Scheduling Engine
*   **Core Use-Case:** Created `CalculateRoadmapPacingUseCase` to programmatically project targets:
    ```dart
    DateTime calculate(RoadmapNode node, PacingPreferences pacing, Map<String, RoadmapNode> allNodes)
    ```
*   **Pacing Speeds:** Implemented speed coefficients mapping to effort hours (e.g., `Fast` coefficient, `Normal` coefficient). Scheduled start/end dates are projected sequentially by traversing the prerequisite DAG (Directed Acyclic Graph).
*   **Actual vs. Estimate Tracking:** Completed nodes map starting/ending parameters to physical timestamps (`startedAt`, `completedAt`), and subsequent dates recalculate relative to actual completion durations.

### Structured Response Parsing & Repair Loop
*   **Robust JSON Extraction:** Built a parser using regular expressions to extract JSON blocks from raw Markdown strings returned by LLMs (e.g. stripping ````json ... ```` fences).
*   **Self-Correction Loop:** Implemented a recursive self-repair cycle in `DefaultAICoachRepository`. If validation fails due to missing keys or schema errors, the client sends a correction prompt including the JSON parsing exception to the LLM. The system retries up to 3 times before failing.

---

## 3. Day 5 & Phase 1: Stability & Data Layer Fixes
*Goal: Eliminate runtime crash vulnerabilities, silent failures, and complete settings functionality.*

### Safe JSON Chat Serialization
*   **Vulnerability:** Chat history was previously persisted by joining data with a pipe delimiter (`role|content`). If a message content naturally contained the pipe character, parsing split it incorrectly. If a message lacked a pipe completely (e.g., due to empty inputs or payload anomalies), `msg.split('|').sublist(1)` immediately threw a fatal `RangeError` (Invalid value: Not in range 0..1), causing the controller initialization to crash.
*   **Fix:** Replaced custom pipe joining with standard JSON serialization:
    ```dart
    // Save
    final serializedHistory = history.map((msg) => jsonEncode(msg)).toList();
    // Load
    final decodedHistory = isarHistory.messages!.map((msg) => jsonDecode(msg) as Map<String, dynamic>).toList();
    ```

### Exception Propagation & Error Boundaries
*   **Vulnerability:** The data layer was catching all network, parsing, and credential errors within `DefaultAICoachRepository.expandNodeDetail` and silently returning fallback mock data.
*   **Fix:** Removed catch-all outer `catch (_)` swallowing. The repository now allows `DioException`, `FormatException`, and connection failures to bubble up. The presentation notifier catches these exceptions at the state layer and populates `RoadmapState.error`, rendering error banner indicators to the user.

### Search Settings API Field
*   **Fix:** Added a text form field in the Settings screen to update the Tavily API key inside `SecureCredentialStore` under the key `'tavily'`. This enables production users to configure and execute deep search queries dynamically.

---

## 4. Phase 2: Architectural Alignment & UI Polish
*Goal: Refactor dependency injections, resolve coupling violations, and integrate markdown support.*

### Native Riverpod Dependency Injection
*   **Problem:** Notifiers were requesting dependencies from a global `getIt` registry directly inside Riverpod providers (e.g. `getIt<StorageRepository>()`). This mixed locator patterns with Riverpod, bypassing provider overriding and complicating test mocking.
*   **Fix:** Exposed GetIt singletons as native Riverpod providers:
    ```dart
    final storageRepositoryProvider = Provider<StorageRepository>((ref) => getIt<StorageRepository>());
    final aiConfigRepositoryProvider = Provider<AIConfigRepository>((ref) => getIt<AIConfigRepository>());
    ```
*   Notifiers and use-case providers now resolve their dependencies via `ref.watch(provider)`. In test files, dependencies are cleanly mocked using Riverpod's native container overrides:
    ```dart
    ProviderContainer(overrides: [
      storageRepositoryProvider.overrideWithValue(MockStorageRepository()),
    ])
    ```

### Onboarding Decoupling
*   **Modularity Leak:** The onboarding screen in the `career_path` feature imported the settings controller (`aiSettingsControllerProvider`) to save configured keys, violating feature separation boundaries.
*   **Fix:** Created `CredentialSaver` inside `core/ai/application` to handle connection testing and saving. Moved onboarding validation and API checks to local state variables (`_isLoading`, `_selectedProvider`, `_error`). Moved `aiConfigStateProvider` to the core injection layer so both onboarding and settings check configuration state without cross-feature imports.

### Markdown Integration
*   **Fix:** Replaced standard `Text` widgets in the node detail view with `MarkdownBody` to render formatted titles, lists, and code blocks returned by deep research prompts.

---

## 5. Phase 3: Performance Hardening
*Goal: Prevent CPU overhead from animations and isolate rebuild cycles on roadmap interaction.*

### Typewriter Animation Isolation
*   **Problem:** The typewriter intro/outro splash sequence ran a periodic timer every 50ms calling `setState` on `OnboardingScreen`. Rebuilding the entire screen (including form states, form fields, and dropdown styles) 20 times a second caused high CPU overhead.
*   **Fix:** Extracted all animation states, timers, and text buffers into self-contained stateful views (`TypewriterIntroView` and `TypewriterOutroView`). Typewriter updates now rebuild only these specific leaf widgets. The parent screen is notified once via an `onFinished` callback.

### Isolated Card Rebuilds
*   **Problem:** Checking/unchecking tasks rebuilt the entire `CareerPathScreen` because it listened to the overall `roadmapNotifierProvider` state.
*   **Fix:**
    1.  **Value-Equality Overrides:** Implemented value-based comparison overrides in `RoadmapNode` class:
        ```dart
        @override
        bool operator ==(Object other) => identical(this, other) || ...;
        ```
    2.  **Structural Selection Key:** Updated the parent body list `_CareerPathBody` to watch only a structural selector key representing stage titles and node IDs:
        ```dart
        ref.watch(roadmapNotifierProvider.select((s) => s.roadmap == null
            ? ''
            : s.roadmap!.stages
                .map((st) => '${st.title}:${st.objective}:${st.nodes.map((n) => n.id).join(',')}')
                .join('|')));
        ```
    3.  **Selector-Based Cards:** Refactored stage cards to take `nodeId` instead of the node object and watch only their specific node using a Riverpod selector:
        ```dart
        final node = ref.watch(roadmapNotifierProvider.select((s) {
          if (s.roadmap == null) return null;
          for (final stage in s.roadmap!.stages) {
            for (final n in stage.nodes) {
              if (n.id == nodeId) return n;
            }
          }
          return null;
        }));
        ```
    *   **Result:** Rebuilding is isolated to the specific mutated card. Unaffected cards are not rebuilt because value-equality (`operator ==`) on unmodified nodes returns `true`.

---

## 6. Phase 4: Tavily Search Integration & Dynamic Query Generation
*Goal: Fix API request payload mismatch and implement LLM-driven advanced search queries.*

### Changed
*   **Tavily Request Authentication:** Fixed the authentication protocol mismatch in `TavilySearchProvider`. Replaced sending `api_key` in the request body with sending standard `Authorization: Bearer <key>` headers, allowing searches to complete successfully.
*   **Dynamic Advanced Query Generation:** Refactored `DefaultAICoachRepository.expandNodeDetail` to generate up to 3 highly tailored, advanced search query strings using the LLM with `search_query_prompt.dart` system directives before calling the Tavily Search API. 
*   **Resilient Fallback Routing:** Established a safe fallback loop: if dynamic query generation fails (due to connection or parse issues), the system automatically defaults to static query templates, preserving robustness.

