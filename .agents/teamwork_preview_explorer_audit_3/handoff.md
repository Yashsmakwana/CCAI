# CareerCraft AI MVP Day 4 Preview Explorer Audit Report

## 1. Observation

### UI Components and Routing/Navigation
- **File**: `app/lib/features/career_path/presentation/career_path_screen.dart`
  - In `_RoadmapNodeCard` (lines 58-78), the UI uses a `Card` wrapping a `ListTile` to display the roadmap node, but it lacks any `onTap` listener or gesture recognition:
    ```dart
    class _RoadmapNodeCard extends StatelessWidget {
      final RoadmapNode node;

      const _RoadmapNodeCard({required this.node});

      @override
      Widget build(BuildContext context) {
        final unlocked = node.isUnlocked;
        return Card(
          child: ListTile(
            leading: Icon(unlocked ? Icons.lock_open : Icons.lock),
            title: Text(node.title),
            subtitle: Text(unlocked
                ? '${node.briefDescription}\nWhy it matters: ${node.whyThisMatters}\n${node.estimatedDuration}'
                : 'Locked until its prerequisite nodes are complete.'),
            isThreeLine: unlocked,
            enabled: unlocked,
          ),
        );
      }
    }
    ```
- **File**: `app/lib/core/router/app_router.dart`
  - The routing layout (lines 30-43) defines only three paths:
    ```dart
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const InterviewScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const AiSettingsScreen(),
          ),
          GoRoute(
            path: '/path',
            builder: (context, state) => const CareerPathScreen(),
          ),
        ],
    ```
  - There are no navigation paths or routes defined for a detailed node view or an active interview session screen route path (besides the initial career DNA interview screen on `/`).

### Interaction Models
- **Detail view navigation on tapping an unlocked node**: No `onTap` gesture or route exists, so tapping does nothing.
- **Dialogue/Overlay displaying prerequisites on tapping a locked node**: The `ListTile` has `enabled: unlocked` (which is `false` for locked nodes), and has no gesture handlers. Thus, tapping locked nodes does not trigger any dialog or overlay.
- **Node completion event triggering state updates and unlocking children**:
  - The entity `RoadmapNode` has an `isCompleted` field (`app/lib/features/career_path/domain/entities/roadmap_node.dart`, line 10, 25, 39, 52), and this is persisted via Isar (`roadmap_node_isar.dart`).
  - However, there are no methods, handlers, controllers, or application services anywhere in the codebase that implement completing a node, updating the roadmap state, or recalculating the `isUnlocked` status of child nodes dynamically post-generation.

### Test / Adversarial Review
- **File**: `app/test/features/career_path/ai_reliability_test.dart`
  - In `UX Constraints` group (lines 256-290), `InterviewController` is initialized synchronously inside a test, and operations are run concurrently:
    ```dart
    final controller = InterviewController(repo, storage, GenerateRoadmapUseCase(repo, storage));
    controller.personalizeFurther();
    ...
    await controller.provideCriticalDetails(...);
    ```
    Because the constructor triggers `_init()` asynchronously (which queries storage), there is a race condition where the storage queries in `_init()` may resolve after the test state changes are applied, overwriting the test state with default/old values.
- **File**: `app/test/features/career_path/interview_progression_test.dart`
  - The test code (lines 80, 104, 109, 119) uses `await Future.delayed(Duration.zero);` to manually yield execution and allow `_init()` to run. If database access has any real asynchronous delay (like Isar), this will fail because one microtask/frame yield is insufficient.
- **File**: `app/test/features/career_path/roadmap_generation_test.dart`
  - In `GenerateRoadmapUseCase` (lines 41-60), unique ID generation relies on:
    ```dart
    final roadmapId = 'roadmap-${DateTime.now().microsecondsSinceEpoch}';
    ```
    If two roadmaps are generated concurrently in the same microsecond, they could collide.
  - The test relies on in-memory fake repositories (`FakeStorageRepository`) instead of running integration tests against the actual Isar DB schema, hiding potential database transaction, index, or schema conversion failures.

### Interview Screen Stale AI State
- **File**: `app/lib/features/career_path/presentation/interview_controller.dart`
  - In the constructor and `_init()` method:
    ```dart
      InterviewController(...) : super(InterviewState(dna: CareerDNA())) {
        _init();
      }

      Future<void> _init() async {
        state = state.copyWith(isLoading: true, clearError: true);
        try {
          ...
          state = state.copyWith(
            dna: savedDna ?? CareerDNA(),
            chatHistory: history,
            status: savedDna == null ? InterviewStatus.interviewing : status,
          );
          if (history.isEmpty) await _evaluate();
        } ...
      }
    ```
  - When the app is restarted (or the controller is recreated after settings changes), `_init()` checks `if (history.isEmpty)`. If the last user message failed during evaluation previously (due to API failure, rate limits, or bad credentials), the user message is saved in storage, but the AI response was never received.
  - Upon restart, `history.isEmpty` is `false`, so `_evaluate()` is skipped. The controller leaves the state in `InterviewStatus.interviewing` without any error message, but the AI remains silent (never responds to the last user message).
  - Additionally, if the app restarted while `status` was `generating` or `roadmapReady` but the actual roadmap is missing/null, the controller remains in that state, freezing the UI in a loading or non-interactive state.

---

## 2. Logic Chain

1. **R4 UI/Navigation gaps**:
   - `_RoadmapNodeCard` renders a `ListTile` without an `onTap` listener.
   - `app_router.dart` lacks routes for a node detail view.
   - Therefore, detail view navigation (unlocked) and dialogue/overlay display (locked) are mathematically impossible to trigger.
2. **R4 Interaction gaps**:
   - Dynamic node completion requires an action handler to set `isCompleted = true` on a node, save it to storage, and recalculate `isUnlocked` for its dependent child nodes based on their prerequisite lists.
   - Because no codebase logic exists to process node completion or update the status of dependent nodes, child unlocking is completely unimplemented.
3. **R5 Test Issues**:
   - `_init()` is called in the `InterviewController` constructor without being awaited.
   - Since Dart execution is single-threaded but asynchronous, any async calls inside `_init()` yield execution to the event queue.
   - Tests and UI widgets immediately execute subsequent instructions (like `personalizeFurther()`), updating the controller's `state`.
   - When the async DB reads in `_init()` finish, they update the `state` via `copyWith`, overwriting any intermediate state updates.
   - Tests rely on `Future.delayed(Duration.zero)` to wait, which is brittle and fails under realistic asynchronous database performance.
4. **Stale AI State on Restart**:
   - In `sendMessage`, the user's message is added to history and saved to storage.
   - `_evaluate()` is then called to call the AI. If `_evaluate()` throws an error (e.g. rate limit, config missing), the error is caught and shown in `state.error`.
   - If the app is restarted (or controller recreated):
     - `_init()` is called. It loads the history from storage, which contains the user's message.
     - Because `history.isEmpty` is false, `_evaluate()` is not called.
     - The new state does not have `error` populated.
     - The screen shows the chat interface with the user's message at the end, but the AI is silent and will never reply until the user sends another message.
     - This is the exact root cause of the stale AI state.
   - Similarly, if the status in storage is `generating` or `roadmapReady` but no roadmap is present in storage, the controller is locked in a non-interactive status.

---

## 3. Caveats

- **Sandbox Restrictions**: Command execution (`run_command`) failed due to sandbox ACL restrictions on writing to `C:\`. All analysis is based on extremely rigorous static code analysis.
- **Isar Transactions**: We assumed Isar transactions behave asynchronously, which is standard for Flutter.

---

## 4. Conclusion

- **UI & Navigation (R4)**: Navigation to node detail views, prerequisite overlays for locked nodes, and post-generation node completion/unlocking logic are **Not Implemented**.
- **Test Risks (R5)**: The asynchronous initialization (`_init`) in `InterviewController`'s constructor causes race conditions in tests and UI, masked by the synchronous execution of in-memory fakes. `Future.delayed(Duration.zero)` is a fragile workaround.
- **Stale AI State Root Cause**: On restart/re-creation, `_init()` skips calling `_evaluate()` when the chat history contains messages, causing the AI to stay silent if the last user message failed to get a response. Also, stale statuses (`generating`/`roadmapReady`) freeze the UI if the roadmap itself is null.
- **Smallest, Safest Fix**:
  Update `_init()` in `interview_controller.dart` to:
  1. Check if the last message is a user message (`history.last['role'] == 'user'`). If so, trigger `_evaluate()` to fetch the missing AI response.
  2. If status is `generating` or `roadmapReady` but no roadmap exists in storage, reset the status to `generationAvailable`.

---

## 5. Verification Method

### Steps to Verify stale AI Fix:
1. Temporarily disconnect internet or clear AI configurations to force a failure.
2. Send a message on the Interview Screen. The screen will display an error, and the user message is saved to Isar.
3. Configure the AI key correctly in Settings.
4. Go back to `/` (re-instantiating `InterviewController`).
5. Verify that `_init()` automatically triggers `_evaluate()` because the last message in history was from the `'user'`. The AI should successfully respond, recovering from the stale state.
6. Verify that if the app is closed while generating a roadmap and restarted (with no roadmap saved), the screen resets to the "Generate My Path" option instead of freezing on "Generating...".

### Tests execution:
Run the Flutter test command:
```bash
flutter test
```
Verify that all tests in `app/test/features/career_path/` pass successfully.
