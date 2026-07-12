## 2026-07-12T16:28:19Z
You are a Teamwork Preview Explorer. Your task is to perform the AI / Node Expansion Design (R2) and Progression / Pacing System Design (R3) for CareerCraft AI MVP Day 4.
Your working directory is D:\Projects\CCAI\.agents\teamwork_preview_explorer_audit_2.

Perform a detailed inspection:
1. AI Clients & Repositories: Inspect 'app/lib/features/career_path/domain/repositories/ai_coach_repository.dart', 'app/lib/features/career_path/data/repositories/default_ai_coach_repository.dart', and 'app/lib/core/ai/' to understand the current AI reliability pipeline.
2. Node Expansion Contract: Inspect 'app/lib/features/career_path/data/ai/prompts/node_expansion_prompt.dart' and design a structured prompt contract. Specify the exact JSON schema of the LLM response for node expansion (including title, description, time estimation, tasks, resources, milestones). Detail how retry/repair works if JSON is malformed.
3. Progression Logic: Design the state machine transitions between LOCKED, UNLOCKED, and COMPLETED. Detail how acyclic prerequisite verification will be done.
4. Pacing System: Design a deterministic algorithm that uses 'availableHoursPerWeek' and optional 'targetDeadline' to compute individual node durations without invoking LLM roadmap regeneration.

Write your findings to 'D:\Projects\CCAI\.agents\teamwork_preview_explorer_audit_2\handoff.md'. Do not edit any codebase files.
