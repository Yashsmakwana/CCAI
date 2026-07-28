# Architecture & State Investigation Report: Multi-Session Chat, Versioning, Forking & Navigation

**Agent**: `explorer_arch_1`  
**Date**: 2026-07-28  
**Working Directory**: `D:\Projects\CCAI\.agents\explorer_arch_1\`  
**Target Project**: CareerCraft AI (`app/lib/`)  

---

## 1. Observation

Direct observations from examining the codebase files in `app/lib/`:

### 1.1 App Routing & Entry Point
- **`app/lib/main.dart`** (lines 28–34):
  ```dart
  final router = ref.watch(routerProvider);
  return MaterialApp.router(
    title: 'CCAI',
    theme: AppTheme.lightTheme,
    darkTheme: AppTheme.darkTheme,
    themeMode: ThemeMode.system,
    routerConfig: router,
  );
  ```
- **`app/lib/core/router/app_router.dart`** (lines 18–43, 44–71):
  - `initialLocation: '/'`
  - Current `/` route mapping (line 45):
    ```dart
    GoRoute(path: '/', builder: (context, state) => const InterviewScreen()),
    ```
  - Current `redirect` logic (lines 26–38):
    ```dart
    final hasConfig = await ref.read(aiConfigStateProvider.future);
    if (!hasConfig && !isSettings && !isOnboarding && !isJobHunter) {
      return '/onboarding';
    }
    if (hasConfig && isOnboarding) {
      return '/';
    }
    if (hasConfig) {
      final hasRoadmap = await ref.read(hasRoadmapProvider.future);
      if (hasRoadmap && state.matchedLocation == '/') {
        return '/path';
      }
    }
    ```

### 1.2 Current State Controllers & Providers
- **`app/lib/features/career_path/presentation/interview_controller.dart`** (lines 56–113, 257–263):
  - `InterviewController` inherits from `StateNotifier<InterviewState>`.
  - State holds single-session `chatHistory` (`List<Map<String, String>>`) and `CareerDNA`.
  - `interviewControllerProvider` is a single `autoDispose` provider without parameters (`sessionId`).
- **`app/lib/features/career_path/application/roadmap_notifier.dart`** (lines 71–104, 258–265):
  - `RoadmapNotifier` manages `RoadmapState` wrapping a single `Roadmap?` loaded via `_storageRepo.getRoadmap()`.
- **`app/lib/core/di/injection.dart`** (lines 65–73):
  - `aiConfigStateProvider`: `FutureProvider<bool>` checking `AIConfigRepository` and `AICredentialStore`.

### 1.3 Isar Persistence Models & Repository
- **`app/lib/features/career_path/data/local/models/chat_history_isar.dart`** (lines 6–11):
  ```dart
  @collection
  class ChatHistoryIsar {
    Id id = 1;
    List<String>? messages;
    String status = 'interviewing';
  }
  ```
- **`app/lib/features/career_path/data/local/models/career_dna_isar.dart`** (line 8): `Id id = 1;`
- **`app/lib/features/career_path/data/local/models/roadmap_isar.dart`** (lines 10–20):
  - Contains `roadmapId`, `generatedForRole`, `title`, `summary`, `estimatedDuration`, `stages`, `researchPolicy`, `structuralVersion`.
- **`app/lib/features/career_path/data/local/isar_storage_repository.dart`** (lines 18–31, 60–76):
  - Hardcodes `id = 1` for `CareerDnaIsar` and `ChatHistoryIsar`.
  - `getRoadmap()` returns `isarRoadmaps.last.toEntity()`.
  - This single-ID design restricts the application to a single global chat history and single active roadmap.

### 1.4 Architectural Header Annotations (@repograph)
- Verified existing `@repograph` header convention in files like `app/lib/features/job_hunter/presentation/screens/job_hunter_hub_screen.dart` (lines 6–16):
  ```dart
  /// @repograph
  /// version: 1
  /// node: JobHunterHubScreen
  /// type: widget
  /// depends_on:
  ///   - JobHunterNotifier
  ///   - JobSwiperScreen
  /// owns:
  ///   - JobHunterNotifier
  ///   - JobSwiperScreen
  /// @end
  ```

---

## 2. Logic Chain

1. **Routing Transformation (HomeScreen Launch)**:
   - *Observation*: `app_router.dart:45` maps `'/'` to `InterviewScreen()`, and `app_router.dart:36` redirects `'/'` to `'/path'` if a roadmap exists.
   - *Deduction*: To launch `HomeScreen` as the primary hub:
     a) Map `'/'` to `const HomeScreen()`.
     b) Remove the automatic redirect `if (hasRoadmap && state.matchedLocation == '/') return '/path';`.
     c) Map feature routes explicitly: `/interview` (Career Path Generator), `/job-hunter` (Job Hunter), `/deep-research` (Deep Research Agent), `/path` (Roadmap View), `/archives` (Global Archive).
     d) Retain/adjust `aiConfigStateProvider` check so unconfigured states route to `/onboarding` when attempting to access AI features.

2. **Multi-Session & Session Isolation Modeling**:
   - *Observation*: `ChatHistoryIsar` uses fixed `id = 1` and `InterviewController` is a single unparameterized provider.
   - *Deduction*: Multi-session chat history requires replacing single-record storage with a `ChatSession` domain entity and `ChatSessionIsar` collection indexed by a unique `sessionId` UUID.
   - *Deduction*: `InterviewController` must be converted to a `family` provider (`interviewControllerFamilyProvider(String sessionId)`), ensuring that LLM prompt building in `AICoachRepository` receives only the messages bound to the specific `sessionId`. Context isolation is achieved by keying state and repository queries by `sessionId`.

3. **In-Place Path Versioning**:
   - *Observation*: `Roadmap` entity contains `structuralVersion` (default 1).
   - *Deduction*: When personalizing a path (adjusting pacing, expanding nodes, or refining DNA in-place), update the path entity and set `structuralVersion = currentVersion + 1`. Save a version snapshot record (`PathVersionIsar`) tied to `sessionId`.
   - *Deduction*: The sidebar icon represents the `ChatSession` (`sessionId`). Because in-place updates mutate the existing session record rather than creating a new `ChatSession`, the sidebar list of session icons remains unchanged without duplication.

4. **Session Forking**:
   - *Observation*: Requirement R3 requires a Fork UI button (🔀) to branch a chat into a new isolated session.
   - *Deduction*: Tapping Fork invokes `ChatSessionNotifier.forkSession(sourceSessionId)`. This creates a new `ChatSession` with `newSessionId = UUID()`, `parentSessionId = sourceSessionId`, deep-copied `messages` and `CareerDNA`, and `currentVersion = 1`. Saving this new session adds a new entry to `ChatSessionIsar`, causing Riverpod to emit an updated session list and display a **new icon** in `SlimChatHistorySidebar`.

5. **Version Archiving (Local & Global)**:
   - *Observation*: Requirement R4 calls for a Local Archive button on generated paths and a Global Archive on `HomeScreen`.
   - *Deduction*: Model `PathVersion` / `PathVersionIsar` with fields `versionId`, `sessionId`, `versionNumber`, `timestamp`, `title`, `summary`, `roadmapJson`, `dnaJson`, `changeSummary`.
   - *Local Archive*: Filter `PathVersionIsar` by `sessionId == activeSessionId`. Render in `PathVersionHistoryModal` triggered from `CareerPathScreen`.
   - *Global Archive*: Query all `PathVersionIsar` across all sessions/features. Render in `GlobalArchiveScreen` accessible from `HomeScreen`.

---

## 3. Caveats

- **Isar Migration / Schema Generation**: Introducing `ChatSessionIsar` and `PathVersionIsar` requires running `dart run build_runner build --delete-conflicting-outputs`. Existing local database files with `ChatHistoryIsar` (`id = 1`) should be cleared via `IsarStorageRepository.clearAll()` or migrated gracefully.
- **Deep Research Agent Feature**: Deep Research Agent is designated as the 3rd feature on `HomeScreen`. A lightweight `DeepResearchScreen` placeholder must be created to satisfy navigation completeness.
- **Read-Only Scope**: This report contains architectural designs and file mapping specifications only. No source files were modified during this investigation.

---

## 4. Conclusion & Recommendations

### 4.1 Recommended Data Model Architecture

#### A. `ChatSession` (Domain Entity)
```dart
class ChatSession {
  final String id; // UUID
  final String feature; // 'career_path' | 'job_hunter' | 'deep_research'
  final String title;
  final String iconName;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String status;
  final List<Map<String, String>> messages;
  final String? parentSessionId;
  final int currentVersion;
  final bool isArchived;
}
```

#### B. `PathVersion` (Domain Entity)
```dart
class PathVersion {
  final String versionId;
  final String sessionId;
  final int versionNumber;
  final DateTime timestamp;
  final String role;
  final String title;
  final String summary;
  final String roadmapJson;
  final String dnaJson;
  final String changeSummary;
}
```

#### C. `ChatSessionIsar` & `PathVersionIsar` (Isar Persistence)
- `ChatSessionIsar`: Collection stored in Isar with `@Index(unique: true) String? sessionId;`.
- `PathVersionIsar`: Collection stored in Isar with `@Index() String? sessionId;` and `@Index() int versionNumber;`.

---

### 4.2 File Ownership & Modification Plan

#### A. Existing Files to Modify

| File Path | Modification Summary | RepoGraph Ownership Annotation |
|-----------|----------------------|--------------------------------|
| `app/lib/core/router/app_router.dart` | Update initial location to `/` (`HomeScreen`). Remove auto-redirect to `/path`. Add routes `/interview`, `/job-hunter`, `/deep-research`, `/archives`. | `node: app_router`<br>`type: router`<br>`depends_on: [HomeScreen, InterviewScreen, CareerPathScreen, JobHunterHubScreen, DeepResearchScreen, OnboardingScreen, AiSettingsScreen, GlobalArchiveScreen]`<br>`owns: [routerProvider, hasRoadmapProvider]` |
| `app/lib/core/di/injection.dart` | Add `ChatSessionIsarSchema` and `PathVersionIsarSchema` to `Isar.open`. Register repositories and providers. | `node: injection`<br>`type: core`<br>`depends_on: [ChatSessionIsar, PathVersionIsar, CareerDnaIsar, RoadmapIsar, IsarStorageRepository]`<br>`owns: [getIt, storageRepositoryProvider, chatSessionRepositoryProvider]` |
| `app/lib/features/career_path/domain/repositories/storage_repository.dart` | Extend contract for multi-session CRUD, session forking, path version saving, and version queries. | `node: StorageRepository`<br>`type: interface`<br>`depends_on: [CareerDNA, Roadmap, ChatSession, PathVersion]`<br>`owns: [StorageRepository]` |
| `app/lib/features/career_path/data/local/isar_storage_repository.dart` | Implement multi-session `ChatSessionIsar` and `PathVersionIsar` persistence methods. Replace fixed `id = 1` logic. | `node: IsarStorageRepository`<br>`type: repository`<br>`depends_on: [StorageRepository, ChatSessionIsar, PathVersionIsar, CareerDnaIsar, RoadmapIsar]`<br>`owns: [IsarStorageRepository]` |
| `app/lib/features/career_path/presentation/interview_controller.dart` | Scope `InterviewController` by `sessionId` parameter (`interviewControllerFamilyProvider`). Support in-place updates and forking. | `node: InterviewController`<br>`type: controller`<br>`depends_on: [AICoachRepository, StorageRepository, GenerateRoadmapUseCase, InterviewCompletionPolicy]`<br>`owns: [InterviewState, interviewControllerFamilyProvider]` |
| `app/lib/features/career_path/application/roadmap_notifier.dart` | Scope `RoadmapNotifier` by `sessionId`. On in-place path personalization, save `PathVersion` and increment `structuralVersion`. | `node: RoadmapNotifier`<br>`type: controller`<br>`depends_on: [StorageRepository, AICoachRepository, CalculateRoadmapPacingUseCase]`<br>`owns: [RoadmapState, roadmapNotifierFamilyProvider]` |
| `app/lib/features/career_path/presentation/interview_screen.dart` | Integrate `SlimChatHistorySidebar` with top-left icon toggle, `ForkSessionButton` (🔀), and `GlitchPreviewOverlay`. | `node: InterviewScreen`<br>`type: widget`<br>`depends_on: [InterviewController, SlimChatHistorySidebar, ForkSessionButton, GlitchPreviewOverlay]`<br>`owns: [InterviewScreen]` |
| `app/lib/features/career_path/presentation/career_path_screen.dart` | Integrate `SlimChatHistorySidebar`, `ForkSessionButton` (🔀), and Localized `PathVersionHistoryModal` button. | `node: CareerPathScreen`<br>`type: widget`<br>`depends_on: [RoadmapNotifier, SlimChatHistorySidebar, ForkSessionButton, PathVersionHistoryModal]`<br>`owns: [CareerPathScreen]` |
| `app/lib/features/job_hunter/presentation/screens/job_hunter_hub_screen.dart` | Integrate `SlimChatHistorySidebar` for session management within Job Hunter feature. | `node: JobHunterHubScreen`<br>`type: widget`<br>`depends_on: [JobHunterNotifier, SlimChatHistorySidebar]`<br>`owns: [JobHunterHubScreen]` |

#### B. New Files to Create

| File Path | Role & Purpose | RepoGraph Ownership Annotation |
|-----------|----------------|--------------------------------|
| `app/lib/features/home/presentation/screens/home_screen.dart` | Central hub screen with cards for Career Path Generator, Job Hunter, Deep Research Agent, and Global Archive navigation. | `node: HomeScreen`<br>`type: widget`<br>`depends_on: [GoRouter, aiConfigStateProvider, ChatSessionNotifier]`<br>`owns: [HomeScreen]` |
| `app/lib/features/chat_history/domain/entities/chat_session.dart` | Core domain entity for isolated multi-session chat history. | `node: ChatSession`<br>`type: entity`<br>`depends_on: []`<br>`owns: [ChatSession]` |
| `app/lib/features/chat_history/domain/entities/path_version.dart` | Core domain entity for path version history snapshots. | `node: PathVersion`<br>`type: entity`<br>`depends_on: []`<br>`owns: [PathVersion]` |
| `app/lib/features/chat_history/data/models/chat_session_isar.dart` | Isar collection model for persistent session storage. | `node: ChatSessionIsar`<br>`type: model`<br>`depends_on: [ChatSession]`<br>`owns: [ChatSessionIsar]` |
| `app/lib/features/chat_history/data/models/path_version_isar.dart` | Isar collection model for persistent path version snapshots. | `node: PathVersionIsar`<br>`type: model`<br>`depends_on: [PathVersion]`<br>`owns: [PathVersionIsar]` |
| `app/lib/features/chat_history/presentation/providers/chat_session_notifier.dart` | Riverpod StateNotifier for managing active session list, switching, forking, and archiving. | `node: ChatSessionNotifier`<br>`type: controller`<br>`depends_on: [StorageRepository]`<br>`owns: [ChatSessionState, chatSessionNotifierProvider]` |
| `app/lib/features/chat_history/presentation/widgets/slim_chat_history_sidebar.dart` | Hidden-by-default, slim sidebar toggled via top-left icon. Displays session icon list with long-press preview tooltip. | `node: SlimChatHistorySidebar`<br>`type: widget`<br>`depends_on: [ChatSessionNotifier, GlitchPreviewOverlay]`<br>`owns: [SlimChatHistorySidebar]` |
| `app/lib/features/chat_history/presentation/widgets/glitch_preview_overlay.dart` | Custom blur + glitch effect overlay with floating summary preview card on session long-press. | `node: GlitchPreviewOverlay`<br>`type: widget`<br>`depends_on: [ChatSession]`<br>`owns: [GlitchPreviewOverlay]` |
| `app/lib/features/chat_history/presentation/widgets/fork_session_button.dart` | Action button (🔀) triggering explicit session forking into a new isolated session. | `node: ForkSessionButton`<br>`type: widget`<br>`depends_on: [ChatSessionNotifier]`<br>`owns: [ForkSessionButton]` |
| `app/lib/features/archive/presentation/screens/global_archive_screen.dart` | UI screen accessible from `HomeScreen` displaying all path versions maintained across all sessions. | `node: GlobalArchiveScreen`<br>`type: widget`<br>`depends_on: [ChatSessionNotifier, PathVersionHistoryModal]`<br>`owns: [GlobalArchiveScreen]` |
| `app/lib/features/archive/presentation/widgets/path_version_history_modal.dart` | Bottom sheet / modal widget displaying local version history for a path (`sessionId`). | `node: PathVersionHistoryModal`<br>`type: widget`<br>`depends_on: [PathVersion]`<br>`owns: [PathVersionHistoryModal]` |
| `app/lib/features/deep_research/presentation/screens/deep_research_screen.dart` | Deep Research Agent hub screen integrated with `SlimChatHistorySidebar`. | `node: DeepResearchScreen`<br>`type: widget`<br>`depends_on: [SlimChatHistorySidebar]`<br>`owns: [DeepResearchScreen]` |

---

## 5. Verification Method

1. **RepoGraph Architecture & Health Verification**:
   ```powershell
   dart run tool/repograph/bin/repograph.dart validate --dir app
   dart run tool/repograph/bin/repograph.dart health --dir app
   ```
   *Expected Result*: 0 layer violations, 100/100 health score.

2. **Static Analysis**:
   ```powershell
   flutter analyze
   ```
   *Expected Result*: 0 issues.

3. **Isar Code Generation Verification**:
   ```powershell
   dart run build_runner build --delete-conflicting-outputs
   ```
   *Expected Result*: Successful generation of `chat_session_isar.g.dart` and `path_version_isar.g.dart`.

4. **Invalidation Conditions**:
   - Hardcoded `id = 1` remains in `IsarStorageRepository` for chat history.
   - Initial location `/` does not open `HomeScreen`.
   - Personalizing a path generates duplicate icons in the slim sidebar instead of incrementing `structuralVersion` in-place.
   - Tapping Fork (🔀) fails to instantiate a new `sessionId` with isolated LLM message history.
