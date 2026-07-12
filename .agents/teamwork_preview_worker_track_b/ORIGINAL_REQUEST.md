## 2026-07-12T17:04:21Z

Role: Track B Implementer
Working Directory: D:\Projects\CCAI\.agents\teamwork_preview_worker_track_b

Your task is to implement "Track B: AI Contracts & Pacing Use Case" for Day 4 of CareerCraft AI.
Please read and follow the CareerCraft core engineering policy skill: D:\Projects\CCAI\.agents\skills\careercraft-core\SKILL.md.

### Detailed Requirements for Track B:
1. Define the system prompt in `app/lib/features/career_path/data/ai/prompts/node_expansion_prompt.dart` exporting a const String `nodeExpansionSystemPrompt`.
   - The prompt MUST instruct the LLM to output ONLY a JSON object matching the JSON schema described in the Day 4 plan (see D:\Projects\CCAI\.agents\orchestrator_revised\plan.md section 3.1).
   - The prompt MUST explicitly forbid returning any hallucinated `recommendedUrl` or `url` fields, requiring instead a structured `searchQuery` string for every recommended resource (e.g. `"official Flutter Riverpod documentation"`).
   - Ensure the JSON schema fields in the prompt align with `deepDetail` (or `description`), `refinedEffortHours`, `tasks`, `resources` (with fields: `title`, `type`, `searchQuery`, `description`), and `milestones`.
2. Implement the 3-attempt validation and repair loop inside `DefaultAICoachRepository.expandNodeDetail(RoadmapNode node, CareerDNA dna)`:
   - Use `_generateTextWithRetry` with `nodeExpansionSystemPrompt`.
   - Validate the response JSON structure:
     - Check JSON format and required properties (`title`, `description` or `deepDetail`, `refinedEffortHours`, `tasks`, `resources`, `milestones`).
     - Check that `title` matches the requested `node.title` (trimmed, case-insensitive).
     - Check that NO resource contains a URL pattern (e.g. starts with http://, https://, or contains .com/ etc.).
   - If validation fails:
     - Construct a repair prompt containing conversational history (the user request, the wrong assistant response, and the error details).
     - Force output to be corrected: e.g. "The response violated the contract. Correct it: (1) Output search queries, not URLs. (2) Match the JSON schema exactly. Return JSON only."
     - Retry up to 3 times.
   - If all 3 attempts fail (or any other Exception is caught), return a pre-constructed fallback `RoadmapNode` using local template tasks and resources derived from the node's `skillTags` or generic templates. Ensure the fallback compiles and has a valid `deepDetail`, `refinedEffortHours`, `tasks`, `resources`, and `milestones` to guarantee a smooth user experience.
3. Implement `CalculateRoadmapPacingUseCase` in `app/lib/features/career_path/application/calculate_roadmap_pacing_use_case.dart`:
   - It should accept `Roadmap` and `PacingPreferences`.
   - Perform cycle detection using `CycleDetector.rejectCycles` (which was extracted in Track A).
   - Verify referential integrity of prerequisites (all `prerequisiteIds` in all nodes must exist as node IDs in the roadmap).
   - Perform a topological sort to get a linear sequence of node IDs.
   - Calculate scheduled start and end dates for each node:
     - `availableHoursPerWeek` (from `PacingPreferences`) determines the weekly capacity.
     - For completed nodes: scheduled start/end dates are their actual `startedAt`/`completedAt` (or `DateTime.now()` if null).
     - For incomplete nodes: start date is the maximum of `DateTime.now()` and the scheduled end dates (or actual completion dates) of all its prerequisites.
     - The node's effective effort hours `node.effectiveEffort` (which computes `refinedEffortHours ?? estimatedEffortHours ?? 10`) is divided by `availableHoursPerWeek` and multiplied by 7.0 to compute duration in days:
       `durationDays = (node.effectiveEffort / hoursPerWeek) * 7.0;`
     - The scheduled end date is the start date plus `durationDays` (rounded to nearest integer or double, then add `Duration(days: ...)`).
   - Map these scheduled dates back to the roadmap stage nodes and save the updated roadmap using `StorageRepository.saveRoadmap(updatedRoadmap)`.
   - Return the updated `Roadmap`.

### Mandatory Verification:
- Verify `flutter analyze` runs with zero issues.
- Verify `flutter test` completes successfully.

### Output Requirements:
- Update progress in `.agents/teamwork_preview_worker_track_b/progress.md` periodically.
- Write a final handoff report to `.agents/teamwork_preview_worker_track_b/handoff.md`.
- Send a message to parent (Recipient ID: 1c5200de-e542-413d-9ab7-5fbf74f5712b) when complete, containing the path to your handoff.

### MANDATORY INTEGRITY WARNING:
DO NOT CHEAT. All implementations must be genuine. DO NOT hardcode test results, create dummy/facade implementations, or circumvent the intended task. A Forensic Auditor will independently verify your work. Integrity violations WILL be detected and your work WILL be rejected.
