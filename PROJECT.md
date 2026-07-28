# Project: CareerCraft AI - Central HomeScreen, Slim Sidebar, Forking & Archives

## Architecture
Clean Architecture with Riverpod state management and Isar local persistence:
- **Presentation Layer** (`app/lib/features/*/presentation/` & `app/lib/core/widgets/`): UI Widgets, Screens, Custom Overlays, App Bar Controls.
- **Application Layer** (`app/lib/features/*/application/`): Riverpod Notifiers (`ChatSessionNotifier`, `interviewControllerFamilyProvider`, `roadmapNotifierFamilyProvider`).
- **Domain Layer** (`app/lib/features/*/domain/`): Entities (`ChatSession`, `PathVersion`), Repository Interfaces (`StorageRepository`).
- **Data Layer** (`app/lib/features/*/data/`): Isar Models (`ChatSessionIsar`, `PathVersionIsar`), `IsarStorageRepository` implementation.

Data Flow:
- User actions -> UI Component -> Riverpod Notifier -> StorageRepository / Isar -> State Update -> UI Re-render.

## Feature Inventory
| # | Feature | Description | Milestone | Source |
|---|---------|-------------|-----------|--------|
| 1 | R1: HomeScreen Landing Hub | Central hub replacing direct redirect to interview screen, with 3 feature cards (Career Path, Job Hunter, Deep Research) and Global Archive link. | M2 | survey |
| 2 | R1: App Router Reconfiguration | Update `app_router.dart` initial route to `HomeScreen`, remove auto-redirect to `/path`, add feature routes (`/interview`, `/job-hunter`, `/deep-research`, `/archives`). | M2 | survey |
| 3 | R2: Slim History Sidebar Widget | Hidden-by-default, slim sidebar (~64px vertical rail) toggled via top-left icon across feature screens, displaying vertical session icons. | M3 | survey |
| 4 | R2: Long-Press Blur/Glitch Overlay | Blur (`BackdropFilter`) + CRT glitch overlay + summary preview tooltip on long-pressing sidebar session icon. | M3 | survey |
| 5 | R2: Multi-Session Switching | Switch active session state and thread in active feature screen upon tapping sidebar session icon. | M3 | survey |
| 6 | R3: In-Place Versioning Logic & Data | Update existing roadmap/path in-place, incrementing `structuralVersion` without duplicating sidebar icons. | M1 | survey |
| 7 | R3: Explicit Session Forking (🔀) | UI button (🔀) that branches session into new isolated session thread with `parentSessionId` and new sidebar icon. | M4 | survey |
| 8 | R3: Per-Session LLM Context Isolation | Scope `InterviewController` & `RoadmapNotifier` with `sessionId` family parameters so LLM prompt context is strictly isolated per session. | M1 | survey |
| 9 | R4: Localized Version History Modal | Localized Archive button at end of generated path to view timeline of past path versions (`v1`, `v2`, `v3`) with preview/restore capability. | M4 | survey |
| 10 | R4: Global Archive Dashboard | Centralized screen accessible from `HomeScreen` displaying all maintained chat sessions and path versions across all features. | M4 | survey |

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| M1 | Domain, Data & State Layer | `ChatSession`, `PathVersion` entities, Isar models (`ChatSessionIsar`, `PathVersionIsar`), `StorageRepository` methods, family providers for `InterviewController` & `RoadmapNotifier` | none | PLANNED |
| M2 | Central HomeScreen & App Router | `HomeScreen` hub widget, 3 feature cards, `DeepResearchScreen` scaffold, `app_router.dart` reconfiguration | M1 | PLANNED |
| M3 | Slim Chat History Sidebar & Glitch Preview | `SlimChatHistorySidebar` widget, top-left toggle, vertical session icons, `GlitchPreviewOverlay` with `BackdropFilter` blur & preview tooltip | M1 | PLANNED |
| M4 | In-Place Versioning, Fork UI & Archives | `ForkSessionButton` (🔀), `LocalizedArchiveWidget`, `GlobalArchiveScreen`, version snapshot save/restore UI | M1, M2, M3 | PLANNED |
| M5 | E2E Integration & Verification | Full static analysis (`dart analyze`), RepoGraph health verification (`repograph validate & health`), test suite | M1-M4 | PLANNED |

## Interface Contracts

### ChatSession Entity & Notifier Contract
```dart
class ChatSession {
  final String id;
  final String feature; // 'career_path' | 'job_hunter' | 'deep_research'
  final String title;
  final String iconName;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Map<String, String>> messages;
  final String? parentSessionId;
  final int currentVersion;
  final bool isArchived;
}

abstract class StorageRepository {
  Future<List<ChatSession>> getChatSessions({String? feature});
  Future<ChatSession?> getChatSession(String id);
  Future<void> saveChatSession(ChatSession session);
  Future<ChatSession> forkSession(String sourceSessionId);
  Future<List<PathVersion>> getPathVersions(String sessionId);
  Future<void> savePathVersion(PathVersion version);
}
```

## Code Layout
- `app/lib/features/home/presentation/screens/home_screen.dart`
- `app/lib/features/chat_history/domain/entities/chat_session.dart`
- `app/lib/features/chat_history/domain/entities/path_version.dart`
- `app/lib/features/chat_history/data/models/chat_session_isar.dart`
- `app/lib/features/chat_history/data/models/path_version_isar.dart`
- `app/lib/features/chat_history/presentation/providers/chat_session_notifier.dart`
- `app/lib/features/chat_history/presentation/widgets/slim_chat_history_sidebar.dart`
- `app/lib/features/chat_history/presentation/widgets/glitch_preview_overlay.dart`
- `app/lib/features/chat_history/presentation/widgets/fork_session_button.dart`
- `app/lib/features/archive/presentation/screens/global_archive_screen.dart`
- `app/lib/features/archive/presentation/widgets/path_version_history_modal.dart`
- `app/lib/features/deep_research/presentation/screens/deep_research_screen.dart`
- `app/lib/core/router/app_router.dart`
- `app/lib/core/di/injection.dart`
- `app/lib/features/career_path/domain/repositories/storage_repository.dart`
- `app/lib/features/career_path/data/local/isar_storage_repository.dart`
- `app/lib/features/career_path/presentation/interview_controller.dart`
- `app/lib/features/career_path/application/roadmap_notifier.dart`
- `app/lib/features/career_path/presentation/interview_screen.dart`
- `app/lib/features/career_path/presentation/career_path_screen.dart`
- `app/lib/features/job_hunter/presentation/screens/job_hunter_hub_screen.dart`
