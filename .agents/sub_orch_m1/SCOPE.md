# Scope: Milestone 1 — Systematic Debugging & Health Verification

## Objectives
Resolve all static analysis lints/warnings, runtime defects, memory leaks, state race conditions, JSON parsing performance bottlenecks, missing Deep Research API integration, and RepoGraph 100/100 health header compliance in `D:\Projects\CCAI\app`.

## Work Items
1. **Static Analysis & Lint Cleanliness**: [DONE]
   - `lib/core/ai/data/secure_credential_store.dart`: Remove invalid `@override` annotations on concrete methods (`saveApiKey`, `getApiKey`, `hasApiKey`, `deleteApiKey`).
   - `lib/features/career_path/data/local/isar_storage_repository.dart`: Fix `@override` tags on non-overriding methods.
   - `lib/features/career_path/presentation/interview_screen.dart`: Replace deprecated Radio `groupValue` / `onChanged` usages with modern radio button pattern.
   - Fix `@TestOn('vm')` annotation placement relative to `library;` directive across test files.
2. **Async & State Safety**: [DONE]
   - `lib/features/career_path/presentation/change_pace_dialog.dart`: Add `mounted` check after `await showDatePicker` before calling `setState`.
   - `lib/features/career_path/presentation/interview_screen.dart`: Add `mounted` check after `await` in callback handlers before calling `ref.read`.
3. **Async Completer Memory Leak**: [DONE]
   - `lib/features/career_path/presentation/onboarding_screen.dart`: Resolve `Completer<void>().future` leak in `_typeText` and `_eraseText` when `mounted == false`.
4. **Session Data Race Protection**: [DONE]
   - `lib/features/career_path/presentation/interview_controller.dart`: Prevent in-flight async operations from writing data to wrong `sessionId` during rapid session switching.
5. **Swiper Widget State Synchronization**: [DONE]
   - `lib/features/job_hunter/presentation/screens/job_swiper_screen.dart`: Synchronize `Dismissible` widget unmounting with underlying `activeMatches` Riverpod state list.
6. **LLM JSON Parser Optimization**: [DONE]
   - `lib/features/career_path/data/utils/llm_response_parser.dart`: Replace $O(N^2)$ substring `jsonDecode` nested loop with single-pass regex extraction.
7. **Real Deep Research Integration**: [DONE]
   - `lib/features/deep_research/presentation/screens/deep_research_screen.dart`: Replace 2-second `Future.delayed` mock timer with real search synthesis calls to `TavilySearchProvider` & `AIProviderClient`.
8. **RepoGraph 100/100 Health Compliance**: [DONE]
   - Add `@repograph` header comments with `depends_on:` and `owns:` metadata to 21 orphan components in `app/lib`.
   - Verify health score reaches 100.0/100 with 0 layer violations via `dart run tool/repograph/bin/repograph.dart health --dir app`.

## Completion Criteria
- All 8 work items implemented and verified via unit/widget tests. [PASSED]
- `flutter test` and `run_logic_tests.ps1` pass 100%. [PASSED]
- `dart analyze` passes with 0 issues in `app`. [PASSED]
- `repograph health` returns 100/100 with 0 layer violations. [PASSED]
- Reviewer, Challenger, and Forensic Auditor verdicts are all APPROVE / CLEAN. [PASSED]
