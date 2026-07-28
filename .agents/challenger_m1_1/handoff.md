# Adversarial Verification Report & Verdict: Milestone 1 — Domain, Data & State Layer

**Verdict**: **REJECT**  
**Overall Risk Assessment**: **CRITICAL**

---

## 1. Observation

Empirical testing of Milestone 1 state management (`ChatSessionNotifier`, `InterviewController`, `RoadmapNotifier`) and persistence (`IsarStorageRepository`, `FakeStorageRepository`) revealed critical data leakage, state inconsistency, and session collision vulnerabilities.

### Key Evidence & Findings:

1. **Cross-Session Storage Data Leakage (Roadmap & CareerDNA Fallbacks)**
   - **Location**: `app/lib/features/career_path/data/local/isar_storage_repository.dart` lines 125-128 & 140-143; `app/test/helpers/fake_storage_repository.dart` lines 116-118 & 127-129.
   - **Code**:
     ```dart
     @override
     Future<Roadmap?> getRoadmapForSession(String sessionId) async {
       final isarRoadmap = await isar.roadmapIsars.get(_fastHash(sessionId));
       return isarRoadmap?.toEntity() ?? await getRoadmap();
     }

     @override
     Future<CareerDNA?> getCareerDNAForSession(String sessionId) async {
       final isarDna = await isar.careerDnaIsars.get(_fastHash(sessionId));
       return isarDna?.toEntity() ?? await getCareerDNA();
     }
     ```
   - **Empirical Execution Output**:
     - `saveRoadmapForSession('session_A', roadmapA)`
     - `getRoadmapForSession('session_B')` -> Returned `roadmap_A` instead of `null`!
     - `saveCareerDNAForSession('session_A', dnaA)`
     - `getCareerDNAForSession('session_B')` -> Returned `dnaA` (`Senior iOS Developer`) instead of `null`!

2. **LLM Prompt Context Leakage Between Session IDs**
   - **Location**: `app/lib/features/career_path/presentation/interview_controller.dart` lines 89-121.
   - **Code**:
     ```dart
     final savedDna = await _storageRepo.getCareerDNAForSession(sessionId);
     ...
     state = state.copyWith(
       dna: savedDna ?? CareerDNA(),
       chatHistory: history,
       status: savedDna == null ? InterviewStatus.interviewing : status,
     );
     ```
   - When a user starts a new session (`session_B`), `_storageRepo.getCareerDNAForSession('session_B')` returns `session_A`'s CareerDNA.
   - Subsequently, `InterviewController._evaluate()` invokes `_aiCoachRepo.evaluateInterviewState(currentDna: state.dna, ...)` passing `session_A`'s CareerDNA (target role, skills, proficiency) in the LLM prompt payload for `session_B`!

3. **Rapid-Succession Session Forking Collision**
   - **Location**: `app/lib/features/career_path/data/local/isar_storage_repository.dart` line 75; `app/test/helpers/fake_storage_repository.dart` line 82.
   - **Code**:
     ```dart
     final newId = 'session_${now.millisecondsSinceEpoch}';
     ```
   - **Empirical Execution Output**:
     - Parallel or rapid consecutive calls to `forkSession('s1')` generated identical IDs: `Fork 1 ID: session_1785251620301, Fork 2 ID: session_1785251620301`.
     - The second forked session overwrote the first in storage.

4. **Dangling Active Session ID on Feature Filtering**
   - **Location**: `app/lib/features/chat_history/presentation/providers/chat_session_notifier.dart` lines 70-77.
   - **Code**:
     ```dart
     String? activeId = state.activeSessionId;
     if (activeId == null && sessions.isNotEmpty) {
       activeId = sessions.first.id;
     }
     ```
   - When `loadSessions(feature: 'job_hunter')` is called while `state.activeSessionId` is pointing to a `career_path` session, `activeId` is not cleared or re-validated against the filtered list. `state.activeSessionId` points to a non-existent session in `state.sessions`, causing `state.activeSession` to return `null`.

5. **Test Suite Baseline Run**:
   - Standard test suite command: `flutter test` inside `app/`.
   - Result: 92/92 tests passed.
   - However, custom empirical test harness (`m1_adversarial_test.dart`) failed 3/5 critical isolation assertions.

---

## 2. Logic Chain

1. **Observation**: `getRoadmapForSession(sessionId)` and `getCareerDNAForSession(sessionId)` fallback to global `getRoadmap()` and `getCareerDNA()`.
   **Inference**: When `sessionId` does not have a session-specific entry (e.g. a newly created chat session), the storage layer returns the global/legacy entity written by previous sessions.
   **Conclusion**: Any new session created after another session has stored data will immediately inherit the prior session's Roadmap and CareerDNA.

2. **Observation**: `InterviewController._init()` initializes state with `savedDna` from `getCareerDNAForSession(sessionId)`.
   **Inference**: When `InterviewController` triggers `_evaluate()`, it transmits `state.dna` (which now holds the leaked prior session's DNA) to `_aiCoachRepo.evaluateInterviewState`.
   **Conclusion**: **LLM prompt context leaks across session IDs.**

3. **Observation**: `forkSession` constructs new IDs using `session_${now.millisecondsSinceEpoch}`.
   **Inference**: `millisecondsSinceEpoch` has 1-ms granularity. Operations executed within the same millisecond generate identical keys.
   **Conclusion**: Rapid session forking causes silent record overwrites and data corruption.

---

## 3. Caveats

- **Isar Database Auto-Increment IDs**: `ChatSessionIsar` and `PathVersionIsar` use integer primary keys hashed via `_fastHash`. Orphaned records (Roadmaps/DNA/Versions) remain in Isar when `deleteChatSession` is called.

---

## 4. Conclusion & Required Remediation

Milestone 1 state management & persistence is **REJECTED** due to critical data leakage and session collision flaws.

### Actionable Fixes Required:
1. **Remove Global Fallbacks**: In `IsarStorageRepository` and `FakeStorageRepository`, `getRoadmapForSession` and `getCareerDNAForSession` MUST return `null` if no entry exists for the given `sessionId`. Remove `?? await getRoadmap()` and `?? await getCareerDNA()`.
2. **Isolate Legacy History**: In `InterviewController._init()`, legacy chat history (`getChatState`) should ONLY be loaded when `sessionId == 'default_career_path'`.
3. **Unique Session ID Generation**: Replace `session_${now.millisecondsSinceEpoch}` with UUID (`const Uuid().v4()`) or append microsecond/nanosecond counter to eliminate collisions.
4. **Active Session Validation**: In `ChatSessionNotifier.loadSessions`, ensure `activeSessionId` is reset to `sessions.firstOrNull?.id` if `activeSessionId` is not present in the loaded `sessions` list.

---

## 5. Verification Method

To independently verify the rejection and reproduce the findings:

1. Create a test file `app/test/features/chat_history/m1_adversarial_test.dart` with:
   - Call `saveRoadmapForSession('session_A', roadmapA)`.
   - Assert `getRoadmapForSession('session_B') == null`.
   - Call `forkSession` twice in a fast loop and assert `fork1.id != fork2.id`.
2. Run command:
   ```powershell
   flutter test test/features/chat_history/m1_adversarial_test.dart
   ```
3. Observe test failures for `getRoadmapForSession`, `getCareerDNAForSession`, and rapid `forkSession`.
