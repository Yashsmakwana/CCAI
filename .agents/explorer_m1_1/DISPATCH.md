## 2026-07-28T14:56:37Z
You are explorer_m1_1.
Working directory: D:\Projects\CCAI\.agents\explorer_m1_1\

Read:
- D:\Projects\CCAI\.agents\ORIGINAL_REQUEST.md (under section "## Follow-up — 2026-07-28T20:21:59Z")
- D:\Projects\CCAI\PROJECT.md
- D:\Projects\CCAI\.agents\skills\careercraft-core\SKILL.md

Scope: Milestone 1 — Domain, Data & State Layer for Multi-Session Chat, In-Place Versioning & Session Forking.

Your task:
Inspect `app/lib/` and detail the exact implementation specifications for:
1. `ChatSession` entity (`app/lib/features/chat_history/domain/entities/chat_session.dart`) & `PathVersion` entity (`app/lib/features/chat_history/domain/entities/path_version.dart`). Include all necessary fields (`id`, `feature`, `title`, `iconName`, `createdAt`, `updatedAt`, `messages`, `parentSessionId`, `currentVersion`, `isArchived`).
2. `ChatSessionIsar` model (`app/lib/features/chat_history/data/models/chat_session_isar.dart`) & `PathVersionIsar` model (`app/lib/features/chat_history/data/models/path_version_isar.dart`) with Isar annotations.
3. Extended `StorageRepository` interface (`app/lib/features/career_path/domain/repositories/storage_repository.dart`) and `IsarStorageRepository` (`app/lib/features/career_path/data/local/isar_storage_repository.dart`).
4. Updates to `injection.dart` (`app/lib/core/di/injection.dart`) to register Isar schemas.
5. New `ChatSessionNotifier` (`app/lib/features/chat_history/presentation/providers/chat_session_notifier.dart`) managing multi-session list, active session ID, session switching, and session forking (🔀).
6. Scoped family parameter updates for `InterviewController` (`interviewControllerFamilyProvider(String sessionId)`) and `RoadmapNotifier` (`roadmapNotifierFamilyProvider(String sessionId)`) to guarantee per-session LLM context isolation.
7. Include `@repograph` header annotations (`depends_on:`, `owns:`) for every file.

Write your detailed technical implementation design to `D:\Projects\CCAI\.agents\explorer_m1_1\handoff.md`. Do NOT edit source files directly.
