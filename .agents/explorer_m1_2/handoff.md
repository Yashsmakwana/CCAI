# Milestone 1 Iteration 2 Remediation Plan — Handoff Report

**Agent**: explorer_m1_2  
**Date**: 2026-07-28  
**Scope**: Milestone 1 Iteration 2 Remediation Plan  
**Target Files**:
- `app/lib/features/career_path/data/local/isar_storage_repository.dart`
- `app/lib/features/career_path/presentation/interview_controller.dart`
- `app/lib/features/career_path/application/roadmap_notifier.dart`
- `app/lib/features/chat_history/presentation/providers/chat_session_notifier.dart`
- `app/test/helpers/fake_storage_repository.dart`

---

## 1. Observation

Static code analysis and empirical review of the Milestone 1 implementation identified 6 critical issues impairing session isolation, version integrity, query efficiency, and state consistency. Below are the verbatim observations, code snippets, and line numbers for each issue:

### Issue 1: Global/Legacy Fallbacks in `getRoadmapForSession` and `getCareerDNAForSession`
- **Location**:
  - `app/lib/features/career_path/data/local/isar_storage_repository.dart`, lines 125–128 & 140–143
  - `app/test/helpers/fake_storage_repository.dart`, lines 116–118 & 127–129
- **Verbatim Code**:
  ```dart
  // IsarStorageRepository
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
  ```dart
  // FakeStorageRepository
  @override
  Future<Roadmap?> getRoadmapForSession(String sessionId) async {
    return _sessionRoadmaps[sessionId] ?? _roadmap;
  }

  @override
  Future<CareerDNA?> getCareerDNAForSession(String sessionId) async {
    return _sessionDnas[sessionId] ?? _dna;
  }
  ```

### Issue 2: Legacy Chat History Contamination in `InterviewController._init()`
- **Location**: `app/lib/features/career_path/presentation/interview_controller.dart`, lines 93–107
- **Verbatim Code**:
  ```dart
  final history = chatSession != null && chatSession.messages.isNotEmpty
      ? chatSession.messages
      : ((legacyChatState['history'] as List?)
              ?.whereType<Map>()
              .map((message) => Map<String, String>.from(message))
              .toList() ??
          []);

  var status = InterviewStatus.interviewing;
  if (chatSession == null && legacyChatState['status'] != null) {
    status = InterviewStatus.values.firstWhere(
      (value) => value.name == legacyChatState['status'],
      orElse: () => InterviewStatus.interviewing,
    );
  }
  ```

### Issue 3: Global Legacy State Overwrites in `RoadmapNotifier`
- **Location**: `app/lib/features/career_path/application/roadmap_notifier.dart`, lines 151–152, 178–179, 194–195, 221–222, 235–236
- **Verbatim Code**:
  - `expandNode` (line 152): `await _storageRepo.saveRoadmap(updatedRoadmap);`
  - `toggleTask` (line 179): `await _storageRepo.saveRoadmap(updatedRoadmap);`
  - `toggleMilestone` (line 195): `await _storageRepo.saveRoadmap(updatedRoadmap);`
  - `markNodeCompleted` (line 222): `await _storageRepo.saveRoadmap(updatedRoadmap);`
  - `applyPacing` (line 236): `await _storageRepo.saveRoadmap(updatedRoadmap);`

### Issue 4: Rapid Fork Timestamp ID Collision & Missing `PathVersion` History Copy in `forkSession`
- **Location**:
  - `app/lib/features/career_path/data/local/isar_storage_repository.dart`, lines 72–105
  - `app/test/helpers/fake_storage_repository.dart`, lines 79–100
  - `app/lib/features/chat_history/presentation/providers/chat_session_notifier.dart`, lines 95 & 157
- **Verbatim Code**:
  ```dart
  // IsarStorageRepository.forkSession
  final now = DateTime.now();
  final newId = 'session_${now.millisecondsSinceEpoch}';
  // ...
  if (sourceSessionId.isNotEmpty) {
    final sourceRoadmap = await getRoadmapForSession(sourceSessionId);
    if (sourceRoadmap != null) {
      await saveRoadmapForSession(newId, sourceRoadmap);
    }
    final sourceDna = await getCareerDNAForSession(sourceSessionId);
    if (sourceDna != null) {
      await saveCareerDNAForSession(newId, sourceDna);
    }
  }
  return forkedSession;
  ```
  Note: `getPathVersions(sourceSessionId)` is never called, and `PathVersion` history records are not copied to `newId`. Also, `millisecondsSinceEpoch` collides when multiple forks happen in the same millisecond.

### Issue 5: Dangling Active Session ID on Feature Filtering in `ChatSessionNotifier.loadSessions`
- **Location**: `app/lib/features/chat_history/presentation/providers/chat_session_notifier.dart`, lines 70–77
- **Verbatim Code**:
  ```dart
  final sessions = await _storageRepo.getChatSessions(feature: feature);
  String? activeId = state.activeSessionId;
  if (activeId == null && sessions.isNotEmpty) {
    activeId = sessions.first.id;
  }
  ```
  Note: If `state.activeSessionId` holds a session ID from feature A (e.g. `'career_path'`), and `loadSessions(feature: 'job_hunter')` is invoked, `activeId` is non-null so it is retained even though it is not present in `sessions`. Consequently, `state.activeSession` returns `null`.

### Issue 6: In-Memory List Filtering in `IsarStorageRepository.getPathVersions`
- **Location**: `app/lib/features/career_path/data/local/isar_storage_repository.dart`, lines 147–154
- **Verbatim Code**:
  ```dart
  @override
  Future<List<PathVersion>> getPathVersions(String sessionId) async {
    final results = await isar.pathVersionIsars.where().findAll();
    return results
        .where((v) => v.sessionId == sessionId)
        .map((v) => v.toEntity())
        .toList()
      ..sort((a, b) => a.versionNumber.compareTo(b.versionNumber));
  }
  ```

---

## 2. Logic Chain

1. **Fallback Removal in Storage Repositories**:
   - *Observation*: `getRoadmapForSession` and `getCareerDNAForSession` execute `?? await getRoadmap()` / `?? _roadmap` when a session hash returns `null`.
   - *Inference*: Any newly instantiated `ChatSession` without prior saved state receives data written by whichever session wrote to the global `Roadmap` or `CareerDNA` last.
   - *Deduction*: Deleting `?? await getRoadmap()` and `?? await getCareerDNA()` ensures new sessions return `null` for roadmap and career DNA, enforcing total isolation.

2. **Isolating Legacy History in `InterviewController._init()`**:
   - *Observation*: `chatSession.messages.isNotEmpty` evaluates to `false` for new sessions (`messages: []`), causing `InterviewController` to load `legacyChatState['history']`.
   - *Inference*: New empty sessions load history from the default legacy chat thread.
   - *Deduction*: Checking `sessionId == 'default_career_path'` as a prerequisite for reading `legacyChatState` ensures legacy history is only loaded when explicitly accessing the default career path session. Non-default sessions start with clean `messages: []`.

3. **Eliminating Global Legacy Writes in `RoadmapNotifier`**:
   - *Observation*: Every node state mutation method in `RoadmapNotifier` calls both `saveRoadmapForSession(sessionId, updatedRoadmap)` and `saveRoadmap(updatedRoadmap)`.
   - *Inference*: Session-scoped operations contaminate the global legacy fallback entity.
   - *Deduction*: Removing `saveRoadmap(updatedRoadmap)` calls from `RoadmapNotifier` ensures state operations only write to the session-scoped storage key.

4. **High-Precision Session IDs & `PathVersion` Copy in `forkSession`**:
   - *Observation*: `forkSession` uses `session_${now.millisecondsSinceEpoch}` and only copies `Roadmap` and `CareerDNA`.
   - *Inference*: Rapid sequential forks within <1ms create identical session IDs (data overwrite), and forked sessions lose version timeline history (`getPathVersions` returns `[]`).
   - *Deduction*: Adding `microsecondsSinceEpoch` plus a random integer suffix (`Random().nextInt(10000)`) guarantees ID uniqueness across rapid invocations. Fetching `getPathVersions(sourceSessionId)` and saving duplicated `PathVersion` entities for `newId` preserves version audit continuity.

5. **Validating Active Session ID in `ChatSessionNotifier.loadSessions`**:
   - *Observation*: `loadSessions(feature: ...)` retains `state.activeSessionId` if non-null, without checking whether `activeSessionId` is present in the newly filtered `sessions` list.
   - *Inference*: When switching feature views, `activeSessionId` points to a session belonging to a different feature.
   - *Deduction*: Checking `sessions.any((s) => s.id == activeId)` and resetting `activeId = sessions.firstOrNull?.id` when `activeId` is missing from `sessions` fixes the dangling ID bug.

6. **Indexed Isar Query for `getPathVersions`**:
   - *Observation*: `isar.pathVersionIsars.where().findAll()` fetches all records from the table and filters in Dart memory.
   - *Inference*: `PathVersionIsar` defines `@Index() String? sessionId;`.
   - *Deduction*: Replacing in-memory filtering with `isar.pathVersionIsars.filter().sessionIdEqualTo(sessionId).findAll()` utilizes Isar's B-tree index on `sessionId`, achieving O(log N) lookup time.

---

## 3. Caveats

- **Legacy Migration**: Removing fallbacks means legacy pre-session data stored under `id = 1` in Isar will only be accessible via `sessionId == 'default_career_path'`. This is intentional and aligns with the multi-session architecture.
- **Index Generation**: `PathVersionIsar.sessionId` is already annotated with `@Index()` in `app/lib/features/chat_history/data/models/path_version_isar.dart` and its generated `.g.dart` file. No `build_runner` re-execution is needed for `sessionIdEqualTo`.

---

## 4. Conclusion & Detailed Fix Specifications

The fix design for Milestone 1 Iteration 2 Remediation is fully specified below.

### Fix Specification 1: `IsarStorageRepository` & `FakeStorageRepository` Fallback Removal

#### A. Target File: `app/lib/features/career_path/data/local/isar_storage_repository.dart`
**Replace lines 125–128**:
```dart
  @override
  Future<Roadmap?> getRoadmapForSession(String sessionId) async {
    final isarRoadmap = await isar.roadmapIsars.get(_fastHash(sessionId));
    return isarRoadmap?.toEntity();
  }
```

**Replace lines 140–143**:
```dart
  @override
  Future<CareerDNA?> getCareerDNAForSession(String sessionId) async {
    final isarDna = await isar.careerDnaIsars.get(_fastHash(sessionId));
    return isarDna?.toEntity();
  }
```

#### B. Target File: `app/test/helpers/fake_storage_repository.dart`
**Replace lines 116–118**:
```dart
  @override
  Future<Roadmap?> getRoadmapForSession(String sessionId) async {
    return _sessionRoadmaps[sessionId];
  }
```

**Replace lines 127–129**:
```dart
  @override
  Future<CareerDNA?> getCareerDNAForSession(String sessionId) async {
    return _sessionDnas[sessionId];
  }
```

---

### Fix Specification 2: `InterviewController._init()` Legacy Chat Isolation

#### Target File: `app/lib/features/career_path/presentation/interview_controller.dart`
**Replace lines 93–107**:
```dart
      final List<Map<String, String>> history;
      if (chatSession != null && chatSession.messages.isNotEmpty) {
        history = chatSession.messages;
      } else if (sessionId == 'default_career_path') {
        history = (legacyChatState['history'] as List?)
                ?.whereType<Map>()
                .map((message) => Map<String, String>.from(message))
                .toList() ??
            [];
      } else {
        history = [];
      }

      var status = InterviewStatus.interviewing;
      if (chatSession == null && sessionId == 'default_career_path' && legacyChatState['status'] != null) {
        status = InterviewStatus.values.firstWhere(
          (value) => value.name == legacyChatState['status'],
          orElse: () => InterviewStatus.interviewing,
        );
      }
```

---

### Fix Specification 3: `RoadmapNotifier` Global Legacy Save Removal

#### Target File: `app/lib/features/career_path/application/roadmap_notifier.dart`

1. **Line 152** (in `expandNode`): Remove `await _storageRepo.saveRoadmap(updatedRoadmap);`.
2. **Line 179** (in `toggleTask`): Remove `await _storageRepo.saveRoadmap(updatedRoadmap);`.
3. **Line 195** (in `toggleMilestone`): Remove `await _storageRepo.saveRoadmap(updatedRoadmap);`.
4. **Line 222** (in `markNodeCompleted`): Remove `await _storageRepo.saveRoadmap(updatedRoadmap);`.
5. **Line 236** (in `applyPacing`): Remove `await _storageRepo.saveRoadmap(updatedRoadmap);`.

---

### Fix Specification 4: `forkSession` High-Precision ID & `PathVersion` Deep-Copy

#### A. Target File: `app/lib/features/career_path/data/local/isar_storage_repository.dart`
Ensure `import 'dart:math';` is imported at top of file.
**Replace lines 72–105**:
```dart
  @override
  Future<ChatSession> forkSession(String sourceSessionId) async {
    final sourceSession = await getChatSession(sourceSessionId);
    final now = DateTime.now();
    final randomSuffix = Random().nextInt(10000);
    final newId = 'session_${now.microsecondsSinceEpoch}_$randomSuffix';
    final forkedTitle = sourceSession != null ? '${sourceSession.title} (Fork)' : 'Forked Session';

    final forkedSession = ChatSession(
      id: newId,
      feature: sourceSession?.feature ?? 'career_path',
      title: forkedTitle,
      iconName: sourceSession?.iconName ?? 'chat',
      createdAt: now,
      updatedAt: now,
      messages: sourceSession != null ? List.from(sourceSession.messages) : const [],
      parentSessionId: sourceSessionId,
      currentVersion: sourceSession?.currentVersion ?? 1,
      isArchived: false,
    );

    await saveChatSession(forkedSession);

    if (sourceSessionId.isNotEmpty) {
      final sourceRoadmap = await getRoadmapForSession(sourceSessionId);
      if (sourceRoadmap != null) {
        await saveRoadmapForSession(newId, sourceRoadmap);
      }
      final sourceDna = await getCareerDNAForSession(sourceSessionId);
      if (sourceDna != null) {
        await saveCareerDNAForSession(newId, sourceDna);
      }
      final sourceVersions = await getPathVersions(sourceSessionId);
      for (final version in sourceVersions) {
        final versionRandom = Random().nextInt(10000);
        final newVerId = 'ver_${now.microsecondsSinceEpoch}_$versionRandom';
        final copiedVersion = PathVersion(
          id: newVerId,
          sessionId: newId,
          versionNumber: version.versionNumber,
          roadmapJson: version.roadmapJson,
          changeSummary: version.changeSummary,
          createdAt: version.createdAt,
        );
        await savePathVersion(copiedVersion);
      }
    }

    return forkedSession;
  }
```

#### B. Target File: `app/test/helpers/fake_storage_repository.dart`
Ensure `import 'dart:math';` is imported at top of file.
**Replace lines 79–100**:
```dart
  @override
  Future<ChatSession> forkSession(String sourceSessionId) async {
    final sourceSession = _sessions[sourceSessionId];
    final now = DateTime.now();
    final randomSuffix = Random().nextInt(10000);
    final newId = 'session_${now.microsecondsSinceEpoch}_$randomSuffix';
    final forked = ChatSession(
      id: newId,
      feature: sourceSession?.feature ?? 'career_path',
      title: '${sourceSession?.title ?? "Session"} (Fork)',
      createdAt: now,
      updatedAt: now,
      messages: sourceSession != null ? List.from(sourceSession.messages) : [],
      parentSessionId: sourceSessionId,
      currentVersion: sourceSession?.currentVersion ?? 1,
      isArchived: false,
    );
    _sessions[newId] = forked;
    if (_sessionRoadmaps.containsKey(sourceSessionId)) {
      _sessionRoadmaps[newId] = _sessionRoadmaps[sourceSessionId]!;
    }
    if (_sessionDnas.containsKey(sourceSessionId)) {
      _sessionDnas[newId] = _sessionDnas[sourceSessionId]!;
    }
    final sourceVersions = _versions[sourceSessionId] ?? [];
    if (sourceVersions.isNotEmpty) {
      _versions[newId] = sourceVersions.map((v) {
        final vRandom = Random().nextInt(10000);
        return PathVersion(
          id: 'ver_${now.microsecondsSinceEpoch}_$vRandom',
          sessionId: newId,
          versionNumber: v.versionNumber,
          roadmapJson: v.roadmapJson,
          changeSummary: v.changeSummary,
          createdAt: v.createdAt,
        );
      }).toList();
    }
    return forked;
  }
```

#### C. Target File: `app/lib/features/chat_history/presentation/providers/chat_session_notifier.dart`
Ensure `import 'dart:math';` is imported at top of file. Update ID generation in `createNewSession` (line 95) and `incrementActiveSessionVersion` (line 157):
- Line 95: `id: 'session_${now.microsecondsSinceEpoch}_${Random().nextInt(10000)}',`
- Line 157: `id: 'ver_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(10000)}',`

---

### Fix Specification 5: `ChatSessionNotifier.loadSessions` Active Session ID Reset

#### Target File: `app/lib/features/chat_history/presentation/providers/chat_session_notifier.dart`
**Replace lines 66–82**:
```dart
  Future<void> loadSessions({String? feature}) async {
    state = state.copyWith(isLoading: true, clearError: true, selectedFeature: feature);
    try {
      final sessions = await _storageRepo.getChatSessions(feature: feature);
      String? activeId = state.activeSessionId;
      final activeExists = sessions.any((s) => s.id == activeId);
      if (!activeExists) {
        activeId = sessions.firstOrNull?.id;
      }
      state = state.copyWith(
        sessions: sessions,
        activeSessionId: activeId,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }
```

---

### Fix Specification 6: `IsarStorageRepository.getPathVersions` Indexed Query

#### Target File: `app/lib/features/career_path/data/local/isar_storage_repository.dart`
**Replace lines 147–154**:
```dart
  @override
  Future<List<PathVersion>> getPathVersions(String sessionId) async {
    final results = await isar.pathVersionIsars.filter().sessionIdEqualTo(sessionId).findAll();
    return results
        .map((v) => v.toEntity())
        .toList()
      ..sort((a, b) => a.versionNumber.compareTo(b.versionNumber));
  }
```

---

## 5. Verification Method

To independently verify these remediation fixes after implementation:

1. **Run Static Analysis & RepoGraph Health Checks**:
   ```bash
   dart analyze app
   dart run tool/repograph/bin/repograph.dart validate --dir app
   dart run tool/repograph/bin/repograph.dart health --dir app
   ```
   *Expected Result*: 0 analyze warnings/errors, 0 layer violations, 100/100 repository health score.

2. **Run Unit & Widget Test Suite**:
   ```bash
   flutter test app
   ```
   *Expected Result*: 100% passing tests across all test suites.

3. **Run M1 Isolation Adversarial Test Suite**:
   Verify that an adversarial test asserting session isolation, empty initial state for non-default sessions, rapid forking ID uniqueness, `PathVersion` history deep-copy, and active session ID filtering passes cleanly:
   ```bash
   flutter test app/test/features/chat_history/m1_adversarial_test.dart
   ```
   *Assertions to pass*:
   - `getRoadmapForSession('new_session')` returns `null`.
   - `getCareerDNAForSession('new_session')` returns `null`.
   - `InterviewController` initialized with `sessionId: 'new_session'` has empty `chatHistory: []`.
   - Calling `forkSession` 10 times in a synchronous loop produces 10 distinct session IDs and duplicates all `PathVersion` history records.
   - Calling `loadSessions(feature: 'job_hunter')` when `activeSessionId` is a `career_path` session resets `activeSessionId` to the first job hunter session or `null`.
