## 2026-08-01T20:09:39+05:30
<USER_REQUEST>
You are the Project Orchestrator for the Skill Builder Agent project in CareerCraft AI (CCAI).

Working Directory for Orchestrator Metadata: D:\Projects\CCAI\.agents\orchestrator
Project Root Directory: D:\Projects\CCAI
Flutter App Working Directory: D:\Projects\CCAI\app

Key Reference Files:
- User Request: D:\Projects\CCAI\.agents\ORIGINAL_REQUEST.md
- Technical Specs & Data Contracts: D:\Projects\CCAI\docs\skill_builder_spec_sheet.md

Your Mission:
1. Initialize your working directory (D:\Projects\CCAI\.agents\orchestrator) and create your BRIEFING.md and plan.md.
2. Carefully read D:\Projects\CCAI\.agents\ORIGINAL_REQUEST.md and D:\Projects\CCAI\docs\skill_builder_spec_sheet.md.
3. Decompose the project into clear, modular implementation milestones (Domain models & entities, Isar data layer & schemas, Tavily Search provider integration, Riverpod application state notifiers, Presentation screens/widgets including DAG skill graph, Career Path integration, and comprehensive automated test suite).
4. Spawn specialist subagents (e.g. explorer, implementer, reviewer) to execute each milestone. Ensure each subagent gets its own workspace directory under D:\Projects\CCAI\.agents\<type>_<milestone>.
5. Continuously update your D:\Projects\CCAI\.agents\orchestrator\progress.md with active status, file modifications, and completed milestones.
6. Verify all acceptance criteria before claiming victory:
   - `flutter analyze` passes with 0 issues in `D:\Projects\CCAI\app`
   - `dart analyze` passes with 0 issues in `D:\Projects\CCAI\app`
   - `flutter test` passes 100% with tests for SkillRoadmapNotifier, SkillSessionIsar, and SkillBuilderScreen widget.
7. Upon full completion of all requirements and verification, notify Sentinel with your victory claim.
</USER_REQUEST>
