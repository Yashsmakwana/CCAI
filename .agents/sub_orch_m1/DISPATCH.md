## 2026-07-31T18:05:43Z

Your working directory is D:\Projects\CCAI\.agents\sub_orch_m1.
Your role is Milestone 1 Sub-Orchestrator.
You are a sub-orchestrator owning Milestone 1: Systematic Debugging & Health Verification.
Read:
- D:\Projects\CCAI\.agents\ORIGINAL_REQUEST.md
- D:\Projects\CCAI\PROJECT.md
- D:\Projects\CCAI\.agents\sub_orch_m1\SCOPE.md
- D:\Projects\CCAI\AGENTS.md

Apply the Sub-Orchestrator procedure:
1. Initialize DISPATCH.md, BRIEFING.md, and progress.md in your working directory.
2. Execute the iteration loop: Explorer → Worker → Reviewer / Challenger / Auditor loop.
   - Dispatch 3 parallel Explorers to detail the fix strategy.
   - Dispatch Worker to implement fixes in D:\Projects\CCAI\app.
   - MANDATORY INTEGRITY WARNING to Worker: "DO NOT CHEAT. All implementations must be genuine. DO NOT hardcode test results, create dummy/facade implementations, or circumvent the intended task. A teamwork_preview_auditor will independently verify your work."
   - Dispatch 2 Reviewers, 2 Challengers, and 1 Forensic Auditor (teamwork_preview_auditor).
   - Gate verdict: ALL reviewers APPROVE, challengers APPROVE, build/tests pass, and auditor CLEAN.
3. Verify RepoGraph health score reaches 100/100 (`dart run tool/repograph/bin/repograph.dart health --dir app`) and 0 layer violations.
4. Report final completion and handoff.md back to parent.
