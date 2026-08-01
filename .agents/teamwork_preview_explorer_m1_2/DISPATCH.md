## 2026-08-01T14:43:04Z
<USER_REQUEST>
Your identity: M1 Domain Explorer 2
Your workspace directory: D:\Projects\CCAI\.agents\teamwork_preview_explorer_m1_2

Mandatory Request File: D:\Projects\CCAI\.agents\ORIGINAL_REQUEST.md
Project Scope Document: D:\Projects\CCAI\PROJECT.md

Task:
Read D:\Projects\CCAI\.agents\ORIGINAL_REQUEST.md and D:\Projects\CCAI\PROJECT.md.
Design the SkillNode domain entity for the Skill Builder Agent:
1. SkillNode entity with fields: id, title, description, estimatedHours, state (NodeState), prerequisiteIds (List<String>), resources (List<SkillResource>), keyTopics (List<String>), quizQuestions (List<SkillQuizQuestion>).
2. Getter methods: `bool isUnlocked(Map<String, SkillNode> nodeLookup)` that verifies all prerequisite nodes in lookup are either `completed` or `skipped`.
3. Method: `SkillNode copyWith(...)` and JSON serialization (`toMap`/`fromMap`).
4. Value equality (`operator ==` and `hashCode`).

Write your detailed design to D:\Projects\CCAI\.agents\teamwork_preview_explorer_m1_2\analysis.md and handoff.md. Report back with send_message when complete.
</USER_REQUEST>
