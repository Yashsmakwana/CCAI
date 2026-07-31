# DISPATCH — Explorer 1 (E2E Test Infrastructure & Existing Tests Survey)

## Mission
Investigate the existing codebase layout, test infrastructure in `app/`, `pubspec.yaml`, `test/` or `app/test/`, existing mock setups, test utilities, and test commands (`flutter test`, `dart test`).

## Scope & Instructions
1. Read:
   - `D:\Projects\CCAI\.agents\ORIGINAL_REQUEST.md`
   - `D:\Projects\CCAI\PROJECT.md`
   - `D:\Projects\CCAI\.agents\sub_orch_e2e\SCOPE.md`
   - `D:\Projects\CCAI\AGENTS.md`
2. Survey `D:\Projects\CCAI\app`:
   - Inspect `pubspec.yaml` for test dependencies (e.g. `flutter_test`, `mockito`, `mocktail`, `build_runner`, `isar`, `flutter_riverpod`).
   - Inspect `app/test/` or existing test files. List all existing tests and their current pass/fail status or structure.
   - Determine how E2E / integration / unit test cases can be executed efficiently via `flutter test` or `dart test`.
3. Produce a detailed handoff report in `D:\Projects\CCAI\.agents\explorer_e2e_survey_1\handoff.md`. Include:
   - Existing test file tree and coverage.
   - Recommended structure for E2E tests (e.g. `app/test/e2e/tier1_...`, `app/test/e2e/tier2_...`, etc.).
   - Helper/fixture requirements (Riverpod `ProviderContainer` overrides, fake/mock repositories for OpenRouter, Tavily, Isar, Dio, FlutterSecureStorage).
