# Handoff Report — UI Components & Interaction Design Audit

## 1. Observation

Direct investigation of the codebase UI and routing architecture yielded the following concrete observations:

### A. Routing & Initial Launch (`app/lib/core/router/app_router.dart`)
- Lines 19, 34–37, 45:
  ```dart
  initialLocation: '/',
  redirect: (context, state) async {
    ...
    if (hasConfig) {
      final hasRoadmap = await ref.read(hasRoadmapProvider.future);
      if (hasRoadmap && state.matchedLocation == '/') {
        return '/path';
      }
    }
    ...
  },
  routes: [
    GoRoute(path: '/', builder: (context, state) => const InterviewScreen()),
    ...
  ]
  ```
  - Observation: When configured, launching the app currently bypasses any central hub and loads `InterviewScreen` directly (if no roadmap exists) or redirects immediately to `/path` (`CareerPathScreen`) if a roadmap exists.
  - Observation: Routes for `/home`, `/deep-research`, `/archive`, and `/path/archive` do not currently exist in `app_router.dart`.

### B. Existing Screen Implementations & Theme Systems
- **Theme Tokens (`app/lib/core/theme/app_theme.dart`)**:
  - Defines light/dark theme tokens with JetBrains Mono font: `lightAccent` (`0xFF16A34A`), `darkAccent` (`0xFF22C55E`), `lightSurface`, `darkSurface`, `lightBg`, `darkBg`.
  - Extension `CcaiThemeExtension` provides helper getters: `fgMuted`, `fgSubtle`, `accent`, `fgFaint`, `bubbleUserBg`, `bubbleUserFg`.
- **`InterviewScreen` (`app/lib/features/career_path/presentation/interview_screen.dart`)**:
  - Lines 86–125: Scaffold AppBar contains title (`CCAI • INTERVIEW`), live indicator, and settings IconButton.
  - Lines 148–227: Chat message list with `<thought>` parser integration (`_CollapsibleThoughtWidget`) and `LeetShifterText` for loading state.
  - Lines 257–372: Contextual forms (`_CriticalDetailsForm`, Research policy selector radio list, "Generate My Path ↵" button).
  - Lacks: Sidebar toggle icon, multi-session switching, or session forking button (🔀).
- **`CareerPathScreen` (`app/lib/features/career_path/presentation/career_path_screen.dart`)**:
  - Lines 21–51: AppBar (`CCAI • MY PATH`), actions for Job Hunter (`/job-hunter`), Change Pace dialog, Settings.
  - Lines 108–181: ListView rendering roadmap stages and `_RoadmapNodeCard` list.
  - Lacks: Sidebar toggle icon, forking button (🔀), and localized version history timeline display at the end of the generated path.
- **`NodeDetailsScreen` (`app/lib/features/career_path/presentation/node_details_screen.dart`)**:
  - Lines 51–60: AppBar sub-path route `/path/node/:nodeId`.
  - Lines 156–430: Detailed sections: Deep dive parsed via `ResearchReport` into `ExpansionTile` cards, checklist items (`CheckboxListTile`), resource search query tooltips, skill chips, and explicit "MARK AS COMPLETE" confirmation dialog.
- **`JobHunterHubScreen` (`app/lib/features/job_hunter/presentation/screens/job_hunter_hub_screen.dart`)**:
  - Lines 28–42: AppBar with title `Job Hunter Agent Hub` and action button to `JobSwiperScreen`.
  - Lacks: Sidebar toggle button integration.

### C. Session & Version Data Persistence (`app/lib/features/career_path/data/local/isar_storage_repository.dart`)
- Lines 21, 46, 62, 81:
  - DNA, Roadmap, Chat History, and Pacing Preferences are persisted as singletons (`id = 1` or fast hashed single instances).
  - `saveChatState` overwrites `ChatHistoryIsar` at `id = 1`.
  - There is currently no multi-session entity or forking lineage tracking.

---

## 2. Logic Chain

1. **HomeScreen Central Hub Requirement**:
   - *Observation*: `app_router.dart` currently forces user flow directly to `/` (`InterviewScreen`) or `/path`.
   - *Reasoning*: To establish `HomeScreen` as the central hub, `app_router.dart` must map `/` (and `/home`) to `HomeScreen` when `hasConfig` is true. `HomeScreen` must present three clear feature cards (Career Path Generator, Job Hunter Agent, Deep Research Agent) plus a Global Archive section link card at the bottom.

2. **Slim Chat History Sidebar & Glitch Preview Overlay Requirement**:
   - *Observation*: None of the existing feature screens (`InterviewScreen`, `CareerPathScreen`, `JobHunterHubScreen`) have a sidebar or multi-session navigation drawer.
   - *Reasoning*: A hidden-by-default `SlimChatSidebar` (~64px vertical rail/drawer) needs to be created in `app/lib/core/widgets/slim_chat_sidebar.dart`. Toggled via a top-left icon in the `AppBar` across feature screens, it displays session icons color-coded by feature (Green = Career Path, Blue = Job Hunter, Purple = Deep Research) and a `+` (New Session) button.
   - *Glitch & Blur Overlay*: A long-press gesture (`onLongPressStart`) on a session icon triggers `GlitchPreviewOverlay` (`app/lib/core/widgets/glitch_preview_overlay.dart`). Using `BackdropFilter(blur: 5.0)` and a `CustomPainter` rendering animated CRT scanlines/RGB shift, it floats a `SessionPreviewTooltip` displaying session title, version tag (`v1.x`), feature type, message count, and last summary snippet.

3. **In-Place Versioning & Forking UI Requirement**:
   - *Observation*: `IsarStorageRepository` overwrites chat state at `id = 1`, and screens have no version tag or forking buttons.
   - *Reasoning*:
     - *In-Place Versioning*: When personalizing a path or asking follow-up questions, state updates mutate the existing session record and increment its version counter (`v1.0` -> `v1.1` -> `v1.2`). The `SlimChatSidebar` entry remains a single item (does not duplicate).
     - *Fork UI Button (🔀)*: An `IconButton(icon: Icon(Icons.alt_route), tooltip: 'Fork Session (🔀)')` in the AppBar invokes `chatSessionNotifier.forkCurrentSession()`. This duplicates session history, Career DNA, and Roadmap state into a new isolated session record with parent lineage reference (`parentSessionId`). A new icon item is added to `SlimChatSidebar`, and focus switches to the forked branch, maintaining isolated LLM prompt context.
     - *Localized Archive Button*: Placed at the end of `CareerPathScreen` roadmap list, `LocalizedArchiveWidget` displays the in-place version timeline (`v1.0`, `v1.1`, `v1.2`) for that path with preview/restore capabilities.

4. **Global Archive Section Requirement**:
   - *Observation*: No archive screen exists to view versions across features.
   - *Reasoning*: `GlobalArchiveScreen` (`app/lib/features/archive/presentation/screens/global_archive_screen.dart`) reachable via `/archive` from `HomeScreen` displays all maintained sessions and version trees across Career Path, Job Hunter, and Deep Research, filterable by feature type.

---

## 3. Caveats

- **State Management & Isar Schema Migration**: This investigation focuses strictly on UI/UX presentation and architectural ownership boundaries. Data persistence changes (multi-session Isar collections and schema migrations) must be coordinated with the backend/domain implementers.
- **Deep Research Feature UI**: `DeepResearchScreen` currently does not exist in the codebase; a specification for its presentation widget is included in this recommendation.
- **Read-Only Scope**: No source code files in `app/lib/` were modified during this investigation.

---

## 4. Conclusion & Recommendations

### Proposed UI Architecture & Component Inventory

```
app/lib/
├── core/
│   ├── widgets/
│   │   ├── slim_chat_sidebar.dart          (NEW: Slim sidebar & session list rail)
│   │   ├── glitch_preview_overlay.dart     (NEW: Blur + CRT glitch shader & summary tooltip)
│   │   └── ccai_app_bar.dart               (NEW: Standardized app bar with toggle & fork buttons)
│   ├── session/
│   │   ├── domain/entities/chat_session.dart (NEW: Multi-session & version entity)
│   │   └── application/chat_session_notifier.dart (NEW: Riverpod session & sidebar controller)
│   └── router/
│       └── app_router.dart                 (UPDATE: Map '/' to HomeScreen, add new feature routes)
└── features/
    ├── home/presentation/screens/
    │   └── home_screen.dart                (NEW: Central hub screen with 3 cards & global archive link)
    ├── career_path/presentation/
    │   ├── interview_screen.dart           (UPDATE: Add sidebar toggle & Fork 🔀 button)
    │   ├── career_path_screen.dart          (UPDATE: Add sidebar toggle, Fork 🔀, & LocalizedArchiveWidget)
    │   └── localized_archive_widget.dart   (NEW: End-of-path localized version history timeline)
    ├── deep_research/presentation/screens/
    │   └── deep_research_screen.dart       (NEW: Deep research agent screen)
    ├── archive/presentation/screens/
    │   └── global_archive_screen.dart      (NEW: Global version archive view across app)
    └── job_hunter/presentation/screens/
        └── job_hunter_hub_screen.dart      (UPDATE: Add sidebar toggle button)
```

### Exact RepoGraph Ownership Annotations (`depends_on:`, `owns:`)

1. **`app/lib/features/home/presentation/screens/home_screen.dart`**
   ```dart
   /// @repograph
   /// version: 1
   /// node: HomeScreen
   /// type: widget
   /// depends_on:
   ///   - AppTheme
   ///   - ChatSessionNotifier
   ///   - GoRouter
   /// owns:
   ///   - HomeFeatureCard
   ///   - GlobalArchiveLinkCard
   /// @end
   ```

2. **`app/lib/core/widgets/slim_chat_sidebar.dart`**
   ```dart
   /// @repograph
   /// version: 1
   /// node: SlimChatSidebar
   /// type: widget
   /// depends_on:
   ///   - ChatSessionNotifier
   ///   - AppTheme
   /// owns:
   ///   - SessionIconItem
   ///   - GlitchPreviewOverlay
   /// @end
   ```

3. **`app/lib/core/widgets/glitch_preview_overlay.dart`**
   ```dart
   /// @repograph
   /// version: 1
   /// node: GlitchPreviewOverlay
   /// type: widget
   /// depends_on:
   ///   - AppTheme
   /// owns:
   ///   - GlitchPainter
   ///   - SessionPreviewTooltip
   /// @end
   ```

4. **`app/lib/core/session/application/chat_session_notifier.dart`**
   ```dart
   /// @repograph
   /// version: 1
   /// node: ChatSessionNotifier
   /// type: controller
   /// depends_on:
   ///   - StorageRepository
   /// owns:
   ///   - ChatSession
   /// @end
   ```

5. **`app/lib/features/archive/presentation/screens/global_archive_screen.dart`**
   ```dart
   /// @repograph
   /// version: 1
   /// node: GlobalArchiveScreen
   /// type: widget
   /// depends_on:
   ///   - ChatSessionNotifier
   ///   - AppTheme
   /// owns:
   ///   - ArchiveSessionTile
   /// @end
   ```

6. **`app/lib/features/career_path/presentation/localized_archive_widget.dart`**
   ```dart
   /// @repograph
   /// version: 1
   /// node: LocalizedArchiveWidget
   /// type: widget
   /// depends_on:
   ///   - RoadmapNotifier
   ///   - ChatSessionNotifier
   ///   - AppTheme
   /// owns:
   ///   - VersionTimelineTile
   /// @end
   ```

7. **`app/lib/features/deep_research/presentation/screens/deep_research_screen.dart`**
   ```dart
   /// @repograph
   /// version: 1
   /// node: DeepResearchScreen
   /// type: widget
   /// depends_on:
   ///   - SlimChatSidebar
   ///   - AppTheme
   ///   - GoRouter
   /// owns:
   ///   - ResearchTopicInput
   /// @end
   ```

8. **`app/lib/features/career_path/presentation/interview_screen.dart`**
   ```dart
   /// @repograph
   /// version: 2
   /// node: InterviewScreen
   /// type: widget
   /// depends_on:
   ///   - InterviewController
   ///   - SlimChatSidebar
   ///   - ChatSessionNotifier
   ///   - LeetShifterText
   /// owns:
   ///   - InterviewController
   ///   - CriticalDetailsForm
   ///   - CollapsibleThoughtWidget
   /// @end
   ```

9. **`app/lib/features/career_path/presentation/career_path_screen.dart`**
   ```dart
   /// @repograph
   /// version: 2
   /// node: CareerPathScreen
   /// type: widget
   /// depends_on:
   ///   - RoadmapNotifier
   ///   - SlimChatSidebar
   ///   - LocalizedArchiveWidget
   ///   - ChangePaceDialog
   /// owns:
   ///   - RoadmapNodeCard
   ///   - LocalizedArchiveWidget
   /// @end
   ```

10. **`app/lib/core/router/app_router.dart`**
    ```dart
    /// @repograph
    /// version: 2
    /// node: AppRouter
    /// type: configuration
    /// depends_on:
    ///   - HomeScreen
    ///   - InterviewScreen
    ///   - CareerPathScreen
    ///   - JobHunterHubScreen
    ///   - DeepResearchScreen
    ///   - GlobalArchiveScreen
    ///   - AiSettingsScreen
    ///   - OnboardingScreen
    /// owns:
    ///   - GoRouter
    /// @end
    ```

---

## 5. Verification Method

Once implemented, the following verification commands and inspection steps must be executed:

1. **Static Analysis Verification**:
   ```bash
   flutter analyze
   ```
   *Expected result*: Zero errors and zero warnings.

2. **RepoGraph Architecture & Ownership Health Policy**:
   ```bash
   dart run tool/repograph/bin/repograph.dart validate --dir app
   dart run tool/repograph/bin/repograph.dart health --dir app
   ```
   *Expected result*: 0 layer violations and 100/100 repository health score.

3. **Widget & Unit Tests**:
   ```bash
   flutter test
   ```
   *Expected result*: All tests passing, including new tests for `HomeScreen`, `SlimChatSidebar`, `GlitchPreviewOverlay`, and `LocalizedArchiveWidget`.

4. **UI Visual Invalidation & Inspection Checklist**:
   - Verify app launches to `HomeScreen` displaying 3 cards (Career Path, Job Hunter, Deep Research) and Global Archive link.
   - Verify tapping the top-left sidebar icon toggles `SlimChatSidebar`.
   - Verify long-pressing any session icon in `SlimChatSidebar` triggers `BackdropFilter` blur + CRT glitch overlay and displays `SessionPreviewTooltip`.
   - Verify tapping Fork button (🔀) creates a new isolated session icon in `SlimChatSidebar`.
   - Verify updating/personalizing a roadmap increments `v1.x` version in-place without creating extra sidebar icons.
   - Verify localized archive timeline renders at the bottom of `CareerPathScreen`.
