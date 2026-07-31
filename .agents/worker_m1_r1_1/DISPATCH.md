# Dispatch for Worker 1 (Round 1)

## Identity & Working Directory
- Working Directory: D:\Projects\CCAI\.agents\worker_m1_r1_1
- Target Codebase Directory: D:\Projects\CCAI\app

## MANDATORY INTEGRITY WARNING
DO NOT CHEAT. All implementations must be genuine. DO NOT hardcode test results, create dummy/facade implementations, or circumvent the intended task. A teamwork_preview_auditor will independently verify your work.

## Task Instructions
Implement fixes for all 8 Work Items in Milestone 1 within `D:\Projects\CCAI\app`:

1. **Static Analysis & Lint Cleanliness**:
   - `lib/core/ai/data/secure_credential_store.dart`: Remove invalid `@override` annotations on concrete methods (`saveApiKey`, `getApiKey`, `hasApiKey`, `deleteApiKey`).
   - `lib/features/career_path/data/local/isar_storage_repository.dart`: Remove `@override` annotation on non-overriding method `saveUserProfile`.
   - `lib/features/career_path/presentation/interview_screen.dart`: Replace deprecated `RadioListTile` / `Radio` parameter usages (`groupValue`, `onChanged`) with modern Flutter 3.27+ parameters.
   - Test files (`test/unit/...`): Fix `@TestOn('vm')` annotation placement relative to `library;` directive across all test files.

2. **Async & State Safety**:
   - `lib/features/career_path/presentation/change_pace_dialog.dart`: Add `if (!mounted) return;` or `if (!context.mounted) return;` after `await showDatePicker` before calling `setState`.
   - `lib/features/career_path/presentation/interview_screen.dart`: Add `if (!mounted) return;` after `await` calls in callback handlers before calling `ref.read` or using `context`.

3. **Async Completer Memory Leak**:
   - `lib/features/career_path/presentation/onboarding_screen.dart`: In `_typeText` and `_eraseText`, resolve `Completer<void>().future` memory leak when `mounted == false` by ensuring `if (!completer.isCompleted) completer.complete();` and returning early.

4. **Session Data Race Protection**:
   - `lib/features/career_path/presentation/interview_controller.dart`: Prevent in-flight async operations from writing data to wrong `sessionId` during rapid session switching by validating `if (currentSessionId != targetSessionId) return;` after every `await`.

5. **Swiper Widget State Synchronization**:
   - `lib/features/job_hunter/presentation/screens/job_swiper_screen.dart`: Set `key: Key(job.id)` on `Dismissible` and update `dismissJob` to take `String jobId` instead of `int index`, removing matching job by ID in provider notifier (`state.removeWhere((j) => j.id == jobId)`).

6. **LLM JSON Parser Optimization**:
   - `lib/features/career_path/data/utils/llm_response_parser.dart`: Replace $O(N^2)$ substring `jsonDecode` nested loop with single-pass regex extraction `RegExp(r'\{[\s\S]*\}|\[[\s\S]*\]')` followed by single `jsonDecode`.

7. **Real Deep Research Integration**:
   - `lib/features/deep_research/presentation/screens/deep_research_screen.dart`: Replace 2-second `Future.delayed` mock delay in `_startResearch()` with real search & synthesis calls to `ref.read(tavilySearchProvider)` and `ref.read(aiProviderClientProvider)`.

8. **RepoGraph 100/100 Health Compliance**:
   - Add `@repograph` header comments with `depends_on:` and `owns:` metadata to all 21 orphan components in `app/lib`.
   - Run `dart run tool/repograph/bin/repograph.dart validate --dir app` and `dart run tool/repograph/bin/repograph.dart health --dir app` to verify 0 layer violations and 100/100 health score.

## Required Context Files to read:
- D:\Projects\CCAI\.agents\ORIGINAL_REQUEST.md
- D:\Projects\CCAI\PROJECT.md
- D:\Projects\CCAI\.agents\sub_orch_m1\SCOPE.md
- D:\Projects\CCAI\AGENTS.md
- D:\Projects\CCAI\.agents\explorer_m1_r1_1\handoff.md
- D:\Projects\CCAI\.agents\explorer_m1_r1_2\handoff.md
- D:\Projects\CCAI\.agents\explorer_m1_r1_3\handoff.md

## Verification Commands to Run & Include in Handoff:
- `flutter test` (or `dart test`)
- `flutter analyze` (or `dart analyze`)
- `dart run tool/repograph/bin/repograph.dart health --dir app`

Write `changes.md` and `handoff.md` in your working directory `D:\Projects\CCAI\.agents\worker_m1_r1_1` detailing all modifications made and full build/test verification results.
