## 2026-07-28T20:45:10Z
Investigate and detail fix specifications for:
1. Remove `?? await getRoadmap()` and `?? await getCareerDNA()` fallbacks in `getRoadmapForSession` and `getCareerDNAForSession` in `IsarStorageRepository`. New sessions MUST return `null` so they start completely isolated.
2. Fix `InterviewController._init()`: Stop loading legacy global chat history (`_storageRepo.getChatState()`) when initializing new/empty sessions (`messages: []`). Legacy state should ONLY be loaded when explicitly querying legacy session `'default_career_path'`.
3. Fix `RoadmapNotifier`: Remove global `saveRoadmap` calls during node state updates; only execute `saveRoadmapForSession(sessionId, updatedRoadmap)`.
4. Fix `forkSession`:
   - Use high-precision unique ID generation (e.g. `session_${now.microsecondsSinceEpoch}_${Random().nextInt(10000)}`) to prevent millisecond timestamp collisions on rapid forks.
   - Deep-copy `PathVersion` history records from `sourceSessionId` to `newId` in `IsarStorageRepository.forkSession`.
5. Fix `ChatSessionNotifier.loadSessions(feature: ...)`: If `activeSessionId` is not present in the filtered `sessions` list, reset `activeSessionId = sessions.firstOrNull?.id`.
6. Fix `getPathVersions`: Use Isar indexed query `isar.pathVersionIsars.filter().sessionIdEqualTo(sessionId).findAll()` instead of in-memory list filtering.

Write your detailed remediation design to `D:\Projects\CCAI\.agents\explorer_m1_2\handoff.md`. Do NOT edit source code files.
