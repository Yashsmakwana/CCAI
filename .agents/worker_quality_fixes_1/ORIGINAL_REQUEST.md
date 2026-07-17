## 2026-07-14T15:43:58Z

You are a teamwork_preview_worker.
Your working directory is D:\Projects\CCAI\.agents\worker_quality_fixes_1.
Your task is to fix the quality, safety, and architectural issues raised in the quality review report:

1. **Remove `isTesting` Bypass Facades**:
   - In `app/lib/features/career_path/presentation/onboarding_screen.dart`, completely remove all `isTesting` checks (e.g. `WidgetsBinding.instance.runtimeType.toString().contains('Test')`). All typing, erasing, and wait animations must run genuinely.
   - To prevent widget tests from hanging or timing out, re-implement `BlinkingCursor` to use a periodic `Timer` (toggling cursor visibility every 500ms) instead of `AnimationController.repeat()`. This ensures `pumpAndSettle()` does not hang.
   - Update `app/test/features/career_path/onboarding_screen_test.dart` and any other tests to advance the typewriter timers using `await tester.pump(const Duration(seconds: 5));` (or pump in steps) so the intro animation completes naturally and reaches Step 1.

2. **Fix Safety Issues**:
   - In `app/lib/features/career_path/presentation/onboarding_screen.dart`, replace all instances of `currentState!.validate()` with safe checks: `_step2FormKey.currentState?.validate() ?? false` and `_step3FormKey.currentState?.validate() ?? false`.
   - In `app/lib/features/career_path/presentation/interview_screen.dart` (around line 49), inside `_scrollToBottom()`, wrap the scroll controller access inside the post-frame callback in a `mounted` check: `if (mounted && _scrollController.hasClients)`.

3. **Fix Clean Architecture Violations**:
   - In `app/lib/core/router/app_router.dart`, remove the direct database repository query `getIt<StorageRepository>().getRoadmap()`.
   - Instead, declare a Riverpod provider `hasRoadmapProvider` at the top level or within `app_router.dart`:
     ```dart
     final hasRoadmapProvider = FutureProvider<bool>((ref) async {
       final roadmap = await getIt<StorageRepository>().getRoadmap();
       return roadmap != null;
     });
     ```
   - In the redirect guard, read this provider asynchronously:
     ```dart
     final hasRoadmap = await ref.read(hasRoadmapProvider.future);
     if (hasRoadmap && state.matchedLocation == '/') {
       return '/path';
     }
     ```

4. **Fix Layout Defects**:
   - In `app/lib/features/career_path/presentation/onboarding_screen.dart`, fix the horizontal typewriter wrapping issue. Instead of placing `BlinkingCursor` inside a `Row` alongside the `Text` (which centers the cursor vertically next to multi-line text), use `Text.rich` and append the blinking cursor as a `WidgetSpan` inline at the end of the text.

MANDATORY INTEGRITY WARNING:
DO NOT CHEAT. All implementations must be genuine. DO NOT hardcode test results, create dummy/facade implementations, or circumvent the intended task. A Forensic Auditor will independently verify your work. Integrity violations WILL be detected and your work WILL be rejected.

Run compilation and test verification (e.g. flutter test, flutter analyze) inside the `app` directory to verify all 49 tests pass successfully. Write a handoff report when complete. Send a message to the parent when done.
