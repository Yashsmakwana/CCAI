# DISPATCH — Explorer 2 (App Feature & Architecture Survey)

## Mission
Investigate feature components across `app/lib/features/` (`career_path`, `chat_history`, `deep_research`, `home`, `job_hunter`, `settings`) and `app/lib/core/` to map entry points, Riverpod providers, domain models, repositories, and UI widgets for opaque-box test design.

## Scope & Instructions
1. Read:
   - `D:\Projects\CCAI\.agents\ORIGINAL_REQUEST.md`
   - `D:\Projects\CCAI\PROJECT.md`
   - `D:\Projects\CCAI\.agents\sub_orch_e2e\SCOPE.md`
   - `D:\Projects\CCAI\AGENTS.md`
2. Survey `D:\Projects\CCAI\app\lib`:
   - Enumerate key providers, repositories, controllers, entities, and screens across all 6 features.
   - Document how state flow and data persistence (Isar, FlutterSecureStorage, Dio, Tavily, OpenRouter) interact with features.
   - Identify cross-feature integration points (e.g. Roadmap -> Interview Simulator -> Deep Research -> Job Hunter).
3. Produce a detailed handoff report in `D:\Projects\CCAI\.agents\explorer_e2e_survey_2\handoff.md`.

## 2026-07-31T18:06:12Z
Survey D:\Projects\CCAI\app\lib, mapping key providers, controllers, repositories, Isar storage, Dio clients, and screen entry points across all 6 feature modules. Write your handoff report to D:\Projects\CCAI\.agents\explorer_e2e_survey_2\handoff.md and report back to parent.

