## 2026-08-01T15:05:44Z
<USER_REQUEST>
Your identity: M2 Schema Explorer
Your workspace directory: D:\Projects\CCAI\.agents\teamwork_preview_explorer_m2_1

Mandatory Request File: D:\Projects\CCAI\.agents\ORIGINAL_REQUEST.md
Project Scope Document: D:\Projects\CCAI\PROJECT.md

Task:
Read D:\Projects\CCAI\.agents\ORIGINAL_REQUEST.md and D:\Projects\CCAI\PROJECT.md.
Design the Isar storage collection schemas and mappers for Skill Builder Agent:
1. `SkillSessionIsar` (@collection in `lib/features/skill_builder/data/models/skill_session_isar.dart`):
   - Fast-hashed int `Id id` from `sessionId`.
   - `@Index(unique: true)` String `sessionId`.
   - String title, targetRole, int weeklyHourBudget, String experienceLevel, bool webSearchEnabled, DateTime createdAt, DateTime updatedAt.
   - Embedded `SkillRoadmapIsar? roadmap`.
   - `SkillSession toEntity()`, `static SkillSessionIsar fromEntity(SkillSession entity)`.
2. `SkillRoadmapIsar` (@embedded in `lib/features/skill_builder/data/models/skill_roadmap_isar.dart`):
   - String id, sessionId, targetSkill, targetRole, DateTime createdAt, DateTime updatedAt.
   - List<SkillNodeIsar> nodes.
   - `SkillRoadmap toEntity()`, `static SkillRoadmapIsar fromEntity(SkillRoadmap entity)`.
3. `SkillNodeIsar` (@embedded in `lib/features/skill_node_isar.dart`):
   - String id, title, description, int estimatedHours, String state.
   - List<String> prerequisiteIds, keyTopics.
   - String resourcesJson, quizQuestionsJson (or embedded lists).
   - `SkillNode toEntity()`, `static SkillNodeIsar fromEntity(SkillNode entity)`.

Write your design to analysis.md and handoff.md in your workspace directory. Report back with send_message when complete.
</USER_REQUEST>
