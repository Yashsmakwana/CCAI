## 2026-07-28T20:27:53Z

<USER_REQUEST>
You are worker_m1_1.
Working directory: D:\Projects\CCAI\.agents\worker_m1_1\

Read:
- D:\Projects\CCAI\.agents\ORIGINAL_REQUEST.md (under section "## Follow-up — 2026-07-28T20:21:59Z")
- D:\Projects\CCAI\PROJECT.md
- D:\Projects\CCAI\.agents\explorer_m1_1\handoff.md
- D:\Projects\CCAI\.agents\skills\careercraft-core\SKILL.md

MANDATORY INTEGRITY WARNING:
DO NOT CHEAT. All implementations must be genuine. DO NOT hardcode test results, create dummy/facade implementations, or circumvent the intended task. A teamwork_preview_auditor will independently verify your work. Integrity violations WILL be detected and your work WILL be rejected.

Scope & File Ownership (Exclusively owned by worker_m1_1):
1. `app/lib/features/chat_history/domain/entities/chat_session.dart`
2. `app/lib/features/chat_history/domain/entities/path_version.dart`
3. `app/lib/features/chat_history/data/models/chat_session_isar.dart`
4. `app/lib/features/chat_history/data/models/path_version_isar.dart`
5. `app/lib/features/chat_history/presentation/providers/chat_session_notifier.dart`
6. `app/lib/features/career_path/domain/repositories/storage_repository.dart`
7. `app/lib/features/career_path/data/local/isar_storage_repository.dart`
8. `app/lib/core/di/injection.dart`
9. `app/lib/features/career_path/presentation/interview_controller.dart`
10. `app/lib/features/career_path/application/roadmap_notifier.dart`

Instructions:
1. Implement `ChatSession` and `PathVersion` entities with `@repograph` headers.
2. Implement `ChatSessionIsar` and `PathVersionIsar` models with `@repograph` headers and `part 'chat_session_isar.g.dart';` / `part 'path_version_isar.g.dart';`.
3. Update `StorageRepository` interface and `IsarStorageRepository` to support multi-session CRUD, `forkSession`, session-scoped entities (`saveRoadmapForSession`, `getRoadmapForSession`), and version snapshots (`savePathVersion`, `getPathVersions`).
4. Update `injection.dart` to include `ChatSessionIsarSchema` and `PathVersionIsarSchema` in `Isar.open`.
5. Implement `ChatSessionNotifier` and `chatSessionNotifierProvider`.
6. Parameterize `InterviewController` (`interviewControllerFamilyProvider`) and `RoadmapNotifier` (`roadmapNotifierFamilyProvider`) with `sessionId` parameters to ensure per-session LLM context isolation.
7. Run code generation: `dart run build_runner build --delete-conflicting-outputs` (or `flutter pub run build_runner build --delete-conflicting-outputs`).
8. Run static analysis: `flutter analyze app` and repograph checks (`dart run tool/repograph/bin/repograph.dart validate --dir app`, `dart run tool/repograph/bin/repograph.dart health --dir app`).
9. Run tests: `flutter test app`.

Write your full execution and verification report to `D:\Projects\CCAI\.agents\worker_m1_1\handoff.md`.
</USER_REQUEST>
