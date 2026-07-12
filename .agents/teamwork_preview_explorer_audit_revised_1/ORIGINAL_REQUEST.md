## 2026-07-12T16:42:39Z

<USER_REQUEST>
Perform a comprehensive codebase audit to address the revised Day 4 requirements in ORIGINAL_REQUEST.md.
Specifically, you must:
1. Inspect the domain models (roadmap_node.dart, roadmap.dart, roadmap_stage.dart) and repositories (ai_coach_repository.dart, storage_repository.dart, default_ai_coach_repository.dart) to analyze how to upgrade them.
2. Analyze how to extract and reuse the existing cycle-detection algorithm (_rejectCycles) from GenerateRoadmapUseCase.
3. Spec the AI Node Expansion contract: Define a structured JSON schema preventing hallucinatory recommendedUrl fields (requiring searchQuery instead) and a validation repair loop (up to 3 retries using conversational history).
4. Analyze the Progression & Pacing systems:
   - Flow: Configure PacingPreferences (availableHoursPerWeek, targetDeadline) BEFORE tapping "Generate My Path", adjustable via "Change Pace" dialog, saved locally.
   - Calculations: Node completion invariants (all tasks + milestones + explicit user tap to complete), pacing formula using (refinedEffortHours ?? estimatedEffortHours).
5. Inspect CareerPathScreen and app_router.dart: design the UI navigation (tap unlocked -> details sub-route, tap locked -> prerequisite modal bottom sheet, locked cards dimmed to 0.5 with lock icons).
6. Diagnose the stale AI state error in InterviewController on app restart: analyze stored roadmap instances and incomplete history to find the exact, smallest fix.
7. Document all findings, file paths, code locations, and structural designs in D:\Projects\CCAI\.agents\teamwork_preview_explorer_audit_revised_1\handoff.md.
</USER_REQUEST>
