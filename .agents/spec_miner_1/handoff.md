# Specification Mining Report — Chat Versioning, Sidebar & Central Navigation

**Agent**: `spec_miner_1`  
**Working Directory**: `D:\Projects\CCAI\.agents\spec_miner_1\`  
**Target Project Path**: `D:\Projects\CCAI\app`  
**Date**: 2026-07-28  

---

## 1. Observation

Direct observations from project specification sources, source code files, and engineering policy documents:

1. **Specification Requests (`ORIGINAL_REQUEST.md`)**:
   - Quote from section `## Follow-up — 2026-07-28T20:21:59Z`:
     - **R1. Central HomeScreen Navigation**: "Replace the current immediate redirect to `InterviewScreen` with a new `HomeScreen` serving as the main hub. It must contain three prominent navigation options: Career Path Generator, Job Hunter, and Deep Research Agent."
     - **R2. Slim Chat History Sidebar**: "Implement a hidden-by-default, slim sidebar toggled via a top-left icon, available within each of the three feature screens. It must display a vertical list of icons representing isolated past chat sessions. Long-pressing an icon should apply a blur/glitch effect to the main screen and display a summary preview of that session."
     - **R3. In-Place Versioning & Forking**: "When a user personalizes a path, update the current path in-place without cluttering the sidebar. Provide a "Fork" UI button (🔀) to explicitly branch a chat into a new isolated session. The LLM context must remain isolated per session."
     - **R4. Version Archives**: "Implement a localized Archive button at the end of a generated path to view its specific version history, alongside a Global Archive section accessible from the HomeScreen to view all maintained versions across the app."

2. **Existing Navigation & Routing (`app/lib/core/router/app_router.dart`)**:
   - `app_router.dart:45` maps `/` directly to `const InterviewScreen()`.
   - `app_router.dart:35-37` redirects `/` to `/path` (`CareerPathScreen`) if a roadmap already exists.
   - `app_router.dart:55-57` defines `/job-hunter` mapping to `JobHunterHubScreen`.
   - No route or screen currently exists for `HomeScreen` (`/`) or `DeepResearchScreen` (`/deep-research`) or `GlobalArchiveScreen` (`/archives`).

3. **Existing Persistence & Models (`app/lib/features/career_path/data/local/isar_storage_repository.dart`)**:
   - `ChatHistoryIsar.id` (`chat_history_isar.dart:7`) is hardcoded to `id = 1`, supporting only a single single-tenant chat thread.
   - `RoadmapIsar.structuralVersion` (`roadmap.dart:11`) exists as an integer field, but past version snapshots are not stored in Isar.

4. **Engineering Policy & Constraints (`careercraft-core` & `AGENTS.md`)**:
   - Clean Architecture ordering must be strictly preserved: Presentation (`/presentation`) → Application (`/application`) → Domain (`/domain`) → Repository (`/data/repositories`) → Datasource (`/data/local`).
   - UI widgets must be render-only (no direct DB/API/prompt calls).
   - State management must use Riverpod only (`StateNotifier` / `Notifier`).
   - Every modified/created Dart component must include `@repograph` comments with `depends_on:` and `owns:` annotations.
   - Repograph validation (`dart run tool/repograph/bin/repograph.dart validate --dir app`) must yield 0 layer violations and a 100/100 health score.

---

## 2. Logic Chain

1. **Navigation Architecture Transformation (R1)**:
   - *Premise*: Currently, launching the app sends users straight into `InterviewScreen` or `CareerPathScreen`.
   - *Deduction*: A new `HomeScreen` widget must be created at `app/lib/features/home/presentation/home_screen.dart` to act as the primary app hub. `app_router.dart` must route `/` to `HomeScreen`, routing feature cards to `/interview` (Career Path), `/job-hunter` (Job Hunter), `/deep-research` (Deep Research Agent), and `/archives` (Global Version Archive).

2. **Slim Sidebar & Interactive Overlay (R2)**:
   - *Premise*: Session history must be accessible across all 3 feature screens via a collapsible top-left icon button without cluttering the screen layout.
   - *Deduction*: A reusable `SlimHistorySidebar` wrapper widget and `SidebarNotifier` must be created. Hovering/long-pressing a session icon triggers a `BackdropFilter` visual blur (Gaussian blur sigma 5.0) and glitch animation over the main content area, displaying a floating session summary preview card.

3. **In-Place Versioning vs. Forking (R3)**:
   - *Premise*: Personalizing a path must NOT create a new session entry in the sidebar; forking MUST explicitly create a branch.
   - *Deduction*: 
     - **In-place updates**: Modify the existing `Roadmap` entity and increment `structuralVersion` in-place on the current `sessionId`.
     - **Forking (🔀)**: A "Fork" UI button calls `forkSession(parentSessionId)` on `ChatSessionNotifier`, which generates a new UUID `sessionId`, deep-copies message history up to the fork point, assigns `parentId`, persists a new `ChatSessionIsar` record, and adds a new icon to the sidebar.
     - **Context Isolation**: LLM prompt requests (`AICoachRepository.evaluateInterviewState`) scope their message history strictly to `activeSessionId`.

4. **Version Archive Catalog (R4)**:
   - *Premise*: Users need both localized history for a specific path and a global view of all archived sessions/versions.
   - *Deduction*:
     - **Localized Archive**: A `VersionHistoryButton` at the end of `CareerPathScreen` opens a modal bottom sheet listing all version snapshots (`RoadmapVersion`) for the active `roadmapId`.
     - **Global Archive**: A `GlobalArchiveScreen` accessible from `HomeScreen` displays all maintained path versions and chat branches across Career Path, Job Hunter, and Deep Research.

---

## 3. Features Discovered

| # | Category | Feature | Description | Inputs | Outputs | Error Behavior | Discovered Via |
|---|----------|---------|-------------|--------|---------|----------------|----------------|
| 1 | R1: Navigation | Central HomeScreen Hub | Main dashboard landing screen providing navigation cards to Career Path Generator, Job Hunter, Deep Research Agent, and Global Archives. | User tap on feature cards or archive button | Navigation transition to `/interview`, `/job-hunter`, `/deep-research`, or `/archives` | Gracefully handles unconfigured state by redirecting to `/onboarding` | `ORIGINAL_REQUEST.md` R1 & `app_router.dart` |
| 2 | R1: Navigation | Router Re-configuration | Update `app_router.dart` initial route `/` to `HomeScreen` and add `/deep-research` and `/archives` route mappings. | Application startup / URL navigation | Renders target screen based on `aiConfigStateProvider` | Unconfigured state redirects to `/onboarding` | `app_router.dart` inspection |
| 3 | R2: UI / Sidebar | Collapsible Slim History Sidebar | Hidden-by-default vertical sidebar toggled via top-left icon in app bar across all 3 core feature screens. | Tap on top-left sidebar toggle icon | Expands/collapses vertical icon list of past sessions | Remembers collapse state across screen transitions | `ORIGINAL_REQUEST.md` R2 |
| 4 | R2: UI / Sidebar | Long-Press Blur/Glitch Session Preview | Long-pressing a session icon applies a Gaussian blur & glitch effect overlay to the main screen, displaying a floating session summary preview card. | `onLongPressStart` on sidebar session icon | Visual blur overlay + session preview tooltip (Title, Role, Last message, Timestamp, Version) | Dismisses cleanly on `onLongPressEnd` or `onLongPressCancel` | `ORIGINAL_REQUEST.md` R2 |
| 5 | R2: UI / Sidebar | Multi-Session Switching | Tapping a sidebar session icon loads that session's state and renders its thread in the active feature screen. | Tap on sidebar session icon | Updates `activeSessionId` in Riverpod state and switches active view | Loading state shown while reading session from Isar; falls back to current if missing | Codebase investigation & state analysis |
| 6 | R3: Versioning | In-Place Path Versioning | Personalizing an existing career path updates the path in-place, incrementing `structuralVersion` without duplicating sidebar icons. | User action "Personalize Further" / path update | Updated `Roadmap` entity with `structuralVersion = version + 1` persisted under same `sessionId` | Reverts on AI or storage failure; shows error snackbar | `ORIGINAL_REQUEST.md` R3 & `roadmap.dart` |
| 7 | R3: Versioning | Explicit Session Forking (🔀) | UI button (🔀) in top app bar or chat header that explicitly branches the current session into a new isolated session thread. | Tap on "Fork" button (🔀) | New `sessionId`, duplicated conversation history up to fork point, new sidebar icon | Disabled during active AI text generation (`isLoading == true`) | `ORIGINAL_REQUEST.md` R3 |
| 8 | R3: Architecture | Per-Session LLM Context Isolation | Strict scoping of LLM message history and prompt context to the active `sessionId`. | User message send | LLM response generated strictly from active session's `chatHistory` | Switching sessions mid-generation cancels/discards pending stream | `ORIGINAL_REQUEST.md` R3 & `careercraft-core` AI-001 |
| 9 | R4: Archives | Localized Version History Modal | "Version History" button at end of `CareerPathScreen` showing timeline of past path iterations (`v1`, `v2`, `v3`) with rollback/restore capability. | Tap on "Version History" button at bottom of roadmap | Modal bottom sheet with list of version snapshots, diff summaries, and "Restore" button | Restoring a version creates a new in-place version snapshot (preserves linear history) | `ORIGINAL_REQUEST.md` R4 |
| 10 | R4: Archives | Global Archive Dashboard | Centralized screen accessible from `HomeScreen` displaying all maintained chat sessions and path versions across all features. | Tap on "Global Archive" from `HomeScreen` | Grid/list view with filter tags (Career Path, Job Hunter, Deep Research) and search bar | Empty state display when no archives exist | `ORIGINAL_REQUEST.md` R4 |

---

## 4. Edge Cases & State Invariants

| # | Feature | Input / Condition | Observed / Required Invariant Behavior |
|---|---------|-------------------|----------------------------------------|
| 1 | R3: Forking | Tap Fork button while AI response is generating (`isLoading == true`) | **State Invariant**: Fork button MUST be disabled (`onPressed: null`) while `isLoading == true` to prevent cloning partial or unparsed state. |
| 2 | R3: Versioning | In-place path update fails due to network/API error | **State Invariant**: Version increment (`structuralVersion + 1`) occurs ONLY upon successful storage write. On failure, version counter remains unchanged and previous roadmap is retained. |
| 3 | R2: Sidebar Overlay | Rapid tap or drag off icon during long-press preview | **State Invariant**: Visual blur/glitch overlay and floating preview card MUST be cleaned up on `onLongPressEnd`, `onLongPressCancel`, or widget unmount to prevent stuck overlays on screen. |
| 4 | R2: Sidebar Switching | Rapidly tapping multiple session icons in quick succession | **State Invariant**: Asynchronous load operations MUST check `mounted` and verify `sessionId` parity before updating state to prevent stale session data race conditions. |
| 5 | R3: LLM Context | Switching active session mid-chat and sending a message | **State Invariant**: LLM prompt payload MUST ONLY contain history belonging to `activeSessionId`. Context cross-contamination between sessions is strictly prohibited (Clean Arch AI-001). |
| 6 | R4: Localized Archive | Restoring an older version (e.g. `v1` while currently on `v3`) | **State Invariant**: Restoring creates a new forward version snapshot (`v4` containing `v1` content). Historical version entries `v1..v3` remain immutable in the version store. |
| 7 | R1: Navigation | Navigating to `/` when no AI config is saved | **State Invariant**: Router redirect guard intercepts navigation to `HomeScreen` (`/`) and redirects to `/onboarding` until valid API key and model config are configured. |
| 8 | R2: Multi-Feature | Toggling slim sidebar in Job Hunter or Deep Research screens | **State Invariant**: Slim history sidebar filter automatically defaults to the active feature category (e.g., showing Job Hunter sessions when in Job Hunter hub). |

---

## 5. Architectural Specifications & RepoGraph Blueprint

To maintain layout compliance and zero layer violations, all new components must follow the specification blueprint below:

### A. Data Layer (`lib/features/career_path/data/`)
- **Isar Models**:
  - `ChatSessionIsar` (`lib/features/career_path/data/local/models/chat_session_isar.dart`):
    - `@collection` with dynamic `String id` (fastHashed to Isar Id), `String featureType`, `String title`, `int currentVersion`, `List<String> messages`, `DateTime createdAt`, `DateTime updatedAt`, `String? parentId`.
  - `RoadmapVersionIsar` (`lib/features/career_path/data/local/models/roadmap_version_isar.dart`):
    - `@collection` storing `id`, `String roadmapId`, `int versionNumber`, `String snapshotJson`, `String changeSummary`, `DateTime createdAt`.

### B. Domain Layer (`lib/features/career_path/domain/`)
- **Entities**:
  - `ChatSession`: Immutable entity for session threads.
  - `RoadmapVersion`: Immutable entity for historical snapshots.
- **Repository Interface Extensions (`StorageRepository`)**:
  ```dart
  Future<List<ChatSession>> getChatSessions({String? featureType});
  Future<ChatSession?> getChatSession(String sessionId);
  Future<void> saveChatSession(ChatSession session);
  Future<ChatSession> forkChatSession(String parentSessionId);
  Future<List<RoadmapVersion>> getRoadmapVersions(String roadmapId);
  Future<void> saveRoadmapVersion(String roadmapId, Roadmap roadmap, int versionNumber);
  ```

### C. Application & Presentation Layer (`lib/features/`)
- **HomeScreen (`lib/features/home/presentation/home_screen.dart`)**:
  - Main hub widget with feature navigation cards and Global Archive button.
- **SlimHistorySidebar (`lib/features/career_path/presentation/widgets/slim_history_sidebar.dart`)**:
  - Collapsible vertical icon list with long-press blur overlay (`BackdropFilter`) & preview tooltip.
- **Session & Archive Notifiers**:
  - `chatSessionNotifierProvider`: Handles active session state, in-place versioning, forking.
  - `versionArchiveNotifierProvider`: Handles version snapshot queries & restores.

### D. RepoGraph Header Annotation Template
All new Dart files must include the `@repograph` header block:
```dart
/// @repograph
/// version: 1
/// node: <ComponentName>
/// type: <widget|controller|usecase|repository|entity|model>
/// depends_on:
///   - <DirectDependencyNode>
/// owns:
///   - <ChildComponentNode>
/// @end
```

---

## 6. Caveats

1. **Flutter/Dart Tooling Environment**:
   - `dart` command is not directly available in standard PowerShell PATH without specifying the Flutter SDK path (`D:\Programs\flutter\bin` / `cache\dart-sdk\bin`). Implementation and verification runs must invoke commands using the environment's configured Flutter SDK path.
2. **Third-Party Deep Research Feature**:
   - Deep Research Agent screen (`/deep-research`) requires UI scaffolding and mock routing integration in `app_router.dart` alongside Career Path and Job Hunter.

---

## 7. Conclusion

The specification mining for R1 (HomeScreen Navigation), R2 (Slim Chat History Sidebar), R3 (In-Place Versioning & Forking), and R4 (Version Archives) is complete. The architectural contracts, data models, state invariants, UI interactions, and verification steps are fully documented and ready for implementation.

---

## 8. Verification Method

Independent verification of layout compliance, static analysis, and repograph health must be performed using the following exact commands:

1. **Static Analysis Verification**:
   ```powershell
   flutter analyze app
   ```
   *Expectation*: Zero errors, zero warnings.

2. **RepoGraph Architecture Validation**:
   ```powershell
   dart run tool/repograph/bin/repograph.dart validate --dir app
   ```
   *Expectation*: Output contains `0` validation errors and valid graph structure.

3. **RepoGraph Repository Health Check**:
   ```powershell
   dart run tool/repograph/bin/repograph.dart health --dir app
   ```
   *Expectation*: Health score of `100/100` with 0 layer violations.

4. **Widget and Unit Test Suite Execution**:
   ```powershell
   flutter test app
   ```
   *Expectation*: 100% passing tests across test suite.
