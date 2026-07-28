# Review & Adversarial Audit Report: Milestone 1 (Domain, Data & State Layer)

**Reviewer**: reviewer_m1_2
**Date**: 2026-07-28
**Scope**: Milestone 1 (Domain, Data & State Layer)
**Target Branch/Commit**: worker_m1_1 delivery

---

## 1. Observation

A detailed, line-by-line static analysis and architectural review was conducted on the Milestone 1 deliverables produced by `worker_m1_1`:

1. **Domain & Data Layer Files Inspected**:
   - `app/lib/features/chat_history/domain/entities/chat_session.dart`
   - `app/lib/features/chat_history/domain/entities/path_version.dart`
   - `app/lib/features/chat_history/data/models/chat_session_isar.dart`
   - `app/lib/features/chat_history/data/models/path_version_isar.dart`
   - `app/lib/features/career_path/domain/repositories/storage_repository.dart`
   - `app/lib/features/career_path/data/local/isar_storage_repository.dart`
   - `app/lib/core/di/injection.dart`

2. **State Layer & Provider Files Inspected**:
   - `app/lib/features/chat_history/presentation/providers/chat_session_notifier.dart`
   - `app/lib/features/career_path/presentation/interview_controller.dart`
   - `app/lib/features/career_path/application/roadmap_notifier.dart`

3. **Test Suite & Helpers Inspected**:
   - `app/test/helpers/fake_storage_repository.dart`
   - `app/test/features/chat_history/chat_session_test.dart`

---

## 2. Logic Chain

From analyzing the implementation of session storage, family providers, and session forking, the following reasoning steps establish why context isolation and version snapshot integrity are compromised:

1. **Fallback Leakage in IsarStorageRepository**:
   `IsarStorageRepository.getRoadmapForSession(sessionId)` attempts to read `isar.roadmapIsars.get(_fastHash(sessionId))`. When a new session (e.g. `session_job_hunter` or `session_1700000000`) is queried, no entry exists under `_fastHash(sessionId)` yet, returning `null`. The implementation then executes `?? await getRoadmap()`, which fetches `isar.roadmapIsars.where().findAll().last.toEntity()`. As a result, a newly created session immediately inherits the roadmap of whichever session was saved last in Isar. Similarly, `getCareerDNAForSession` falls back to `await getCareerDNA()` (the legacy single-session CareerDNA).

2. **Legacy History Contamination in InterviewController**:
   `InterviewController._init()` evaluates:
   ```dart
   final history = chatSession != null && chatSession.messages.isNotEmpty
       ? chatSession.messages
       : ((legacyChatState['history'] as List?)...);
   ```
   When a new `ChatSession` is instantiated with an empty list (`messages: []`), `chatSession.messages.isNotEmpty` evaluates to `false`. `InterviewController` then populates its initial `chatHistory` with `legacyChatState['history']` (the messages from the default single-session interview). Furthermore, if `chatSession` is `null`, `status` also falls back to `legacyChatState['status']`.

3. **Global Fallback Mutation in RoadmapNotifier**:
   In `RoadmapNotifier`, operations modifying node states (`expandNode`, `toggleTask`, `toggleMilestone`, `markNodeCompleted`, `applyPacing`) execute both `saveRoadmapForSession(sessionId, updatedRoadmap)` AND `saveRoadmap(updatedRoadmap)`. `saveRoadmap` overwrites the global legacy roadmap stored under `_fastHash(roadmap.id)`. Because `getRoadmapForSession` falls back to `getRoadmap()`, mutating nodes in one session mutates the fallback roadmap returned to all newly created sessions.

4. **Forking Disconnect from Version Snapshots**:
   `IsarStorageRepository.forkSession` creates a new `ChatSession` with `currentVersion = sourceSession.currentVersion`, and copies `messages`, `roadmap`, and `careerDNA`. However, it does not copy or create any `PathVersion` history records for the new session ID. When `getPathVersions(newSessionId)` is called, it returns `[]`, causing the forked session's version history to be lost.

---

## 3. Review Findings & Verdict

**Verdict**: **REQUEST_CHANGES**

### Critical Findings

#### [Critical] Finding 1: Multi-Session Context Leakage via Fallback in `IsarStorageRepository`
- **Location**: `app/lib/features/career_path/data/local/isar_storage_repository.dart`, lines 125–129 & 140–144
- **Why this is a problem**: Calling `getRoadmapForSession(sessionId)` or `getCareerDNAForSession(sessionId)` for a session without saved state executes `?? await getRoadmap()` or `?? await getCareerDNA()`. This leaks the roadmap and CareerDNA of previous sessions into brand new sessions instead of returning `null` or an isolated clean state.
- **Suggestion**: Remove `?? await getRoadmap()` and `?? await getCareerDNA()` from `getRoadmapForSession` and `getCareerDNAForSession`. For default legacy sessions, explicit fallback should only occur if `sessionId == 'default_career_path'`.

---

### Major Findings

#### [Major] Finding 2: Legacy Chat History Contamination in `InterviewController._init()`
- **Location**: `app/lib/features/career_path/presentation/interview_controller.dart`, lines 93–107
- **Why this is a problem**: When initializing `InterviewController` for a newly created session whose `chatSession.messages` is empty (`messages: []`), the condition `chatSession != null && chatSession.messages.isNotEmpty` evaluates to `false`, causing the controller to load `legacyChatState['history']`. Consequently, new sessions inherit past interview chats from the default session.
- **Suggestion**: Check `chatSession != null` (regardless of `messages.isNotEmpty`) or restrict `legacyChatState` fallback exclusively to `sessionId == 'default_career_path'`.

#### [Major] Finding 3: Cross-Session Global State Mutation in `RoadmapNotifier`
- **Location**: `app/lib/features/career_path/application/roadmap_notifier.dart`, lines 151–152, 178–179, 194–195, 221–222, 235–236
- **Why this is a problem**: Every mutation in `RoadmapNotifier` invokes `await _storageRepo.saveRoadmap(updatedRoadmap);` alongside `saveRoadmapForSession`. This overwrites the global legacy roadmap, polluting the fallback roadmap for uninitialized sessions.
- **Suggestion**: Remove `await _storageRepo.saveRoadmap(updatedRoadmap)` calls from `RoadmapNotifier`. Session-scoped notifiers must only interact with session-scoped storage methods (`saveRoadmapForSession`).

#### [Major] Finding 4: Disconnect between Session Forking (🔀) and Version History Records
- **Location**: `app/lib/features/career_path/data/local/isar_storage_repository.dart`, lines 72–105
- **Why this is a problem**: `forkSession` sets `currentVersion` on the new session entity to `sourceSession.currentVersion`, but does not copy or duplicate the `PathVersion` history entries from `sourceSessionId` to `newId`. When a user opens the Version History modal (Milestone 4) for a forked session, `getPathVersions(newId)` returns `[]`, breaking audit history.
- **Suggestion**: In `forkSession`, fetch `getPathVersions(sourceSessionId)` and duplicate each `PathVersion` under the `newId` (or start `currentVersion` at 1 with an initial snapshot for the forked session).

---

### Minor Findings

#### [Minor] Finding 5: In-Memory Table Scan in `getPathVersions` Query
- **Location**: `app/lib/features/career_path/data/local/isar_storage_repository.dart`, lines 147–154
- **Why this is a problem**: `getPathVersions` fetches all `PathVersionIsar` records via `isar.pathVersionIsars.where().findAll()` and filters them in Dart code rather than utilizing Isar's index query `isar.pathVersionIsars.filter().sessionIdEqualTo(sessionId).findAll()`.
- **Suggestion**: Use `isar.pathVersionIsars.filter().sessionIdEqualTo(sessionId).findAll()` for indexed database querying.

---

## 4. Stress Test Results (Adversarial Review)

| Scenario | Expected Behavior | Actual Behavior | Pass/Fail |
|---|---|---|---|
| Create new session B ("Python Dev") when session A ("Flutter Dev") has an existing roadmap | Session B returns `null` roadmap and empty chat history | Session B loads session A's roadmap via `?? await getRoadmap()` | **FAIL** |
| Initialize `InterviewController` for brand new session with `messages = []` | Session initializes with empty chat history | Session loads `legacyChatState['history']` from default career path | **FAIL** |
| Mutate node completion state in Session B via `RoadmapNotifier` | Only Session B's roadmap is updated | Global roadmap is updated via `saveRoadmap()`, polluting fallback for future sessions | **FAIL** |
| Fork session A with 2 path versions to new session C | Session C retains access to version history v1 and v2 | `getPathVersions(session_C)` returns `[]` | **FAIL** |
| RepoGraph metadata compliance (`@repograph`) | All components contain valid ownership & dependency metadata | All 10 files include correct `@repograph` annotations | **PASS** |

---

## 5. Verified Claims

- Entity schemas (`ChatSession`, `PathVersion`) and Isar models (`ChatSessionIsar`, `PathVersionIsar`) are genuinely implemented with proper mappings: **VERIFIED (PASS)**
- `interviewControllerFamilyProvider` and `roadmapNotifierFamilyProvider` are declared as Riverpod family providers parameterized by `sessionId`: **VERIFIED (PASS)**
- RepoGraph annotations (`@repograph`) with `depends_on:` and `owns:` are present on all new/updated Dart files: **VERIFIED (PASS)**
- Integrity check: No hardcoded test outputs, dummy facades, or self-certifying shortcuts were detected: **VERIFIED (PASS)**

---

## 6. Verification Method & Next Steps

To verify the required fixes:

1. **Fix Fallbacks**:
   Update `IsarStorageRepository` to return `null` when a session-scoped entity is missing, unless `sessionId == 'default_career_path'`.

2. **Fix InterviewController Initialization**:
   Update `InterviewController._init()` so `legacyChatState` fallback only applies when `sessionId == 'default_career_path'`.

3. **Isolate Notifier Persistence**:
   Remove `saveRoadmap` and `saveCareerDNA` calls from `RoadmapNotifier` and `InterviewController` when operating on non-default sessions.

4. **Fix Session Forking Version History**:
   Update `forkSession` to copy `PathVersion` history records to the forked session ID.

5. **Re-Run Automated Suite**:
   ```bash
   dart run tool/repograph/bin/repograph.dart validate --dir app
   dart run tool/repograph/bin/repograph.dart health --dir app
   flutter test app
   ```
