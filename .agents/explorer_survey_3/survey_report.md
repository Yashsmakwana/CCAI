# CCAI Health, Quality & Static Analysis Survey Report

**Date**: 2026-07-31  
**Scope**: `D:\Projects\CCAI\app`  
**Explorer**: Health, Quality & Static Analysis Explorer  

---

## Executive Summary

A comprehensive, read-only static analysis and health inspection was conducted across the `CCAI` Flutter application codebase (`D:\Projects\CCAI\app`). The investigation evaluated:
1. **Static Analysis & Lint Status** (Flutter/Dart recommended lints, syntax rules, invalid annotations, build context async gaps).
2. **Runtime Stability & Performance Hotspots** (Memory leaks, unhandled async futures, state synchronization race conditions, algorithmic complexity, runtime exception risks).
3. **RepoGraph Health Policy Compliance** (Component ownership metadata `@repograph`, `depends_on`/`owns` headers, layer dependency integrity).

Key findings include invalid `@override` annotations, unmounted context usage across async gaps, unhandled suspended futures in animation sequences, data race conditions during session switching in `InterviewController`, quadratic $O(N^2)$ JSON parsing bottlenecks, and missing `@repograph` metadata headers across 21 Dart files.

---

## Section 1: Static Analysis & Lint Violations

### 1.1 Invalid `@override` Annotations
- **File**: `lib/core/ai/data/secure_credential_store.dart`
- **Lines**: 18, 23, 28, 34
- **Observation**:
  ```dart
  @override
  Future<void> saveApiKey(String providerName, String apiKey) async { ... }

  @override
  Future<String?> getApiKey(String providerName) async { ... }

  @override
  Future<bool> hasApiKey(String providerName) async { ... }

  @override
  Future<void> deleteApiKey(String providerName) async { ... }
  ```
- **Issue**: `SecureCredentialStore` does not implement an interface or extend a base class. Applying `@override` on non-overridden methods produces Dart static analyzer errors/warnings (`invalid_override`).
- **Recommendation**: Remove `@override` annotations or define an abstract interface `ISecureCredentialStore` if polymorphism is desired.

### 1.2 `use_build_context_synchronously` Async Gap Violations
- **File**: `lib/features/career_path/presentation/change_pace_dialog.dart`
  - **Line 83**: `setState(() { _deadline = picked; _error = null; });` called immediately after `await showDatePicker(...)` without checking `if (!mounted) return;`.
- **File**: `lib/features/career_path/presentation/interview_screen.dart`
  - **Lines 467-472**:
    ```dart
    onNewSession: () async {
      final notifier = ref.read(chatSessionNotifierProvider.notifier);
      final session = await notifier.createNewSession(...);
      ref.read(interviewControllerProvider.notifier).loadSession(session.id);
    }
    ```
  - **Lines 474-479**: `ref.read` called after `await ref.read(...).forkActiveSession()`.
- **Issue**: If the widget or screen is unmounted while the asynchronous operation completes, executing `setState()` or `ref.read()` throws `StateError` or accesses unmounted state.
- **Recommendation**: Add explicit `if (!mounted) return;` checks after every `await` prior to context or widget state access.

---

## Section 2: Runtime Exceptions, Memory Leaks & Async Defects

### 2.1 Memory Leak & Suspended Completer Futures in Animation
- **File**: `lib/features/career_path/presentation/onboarding_screen.dart`
- **Lines 586-599 & 613-627**:
  ```dart
  Future<void> _typeText(String text, Duration speed) {
    final completer = Completer<void>();
    int charIndex = 1;
    _timer?.cancel();
    _timer = Timer.periodic(speed, (timer) {
      if (!mounted || _isFinished) {
        timer.cancel();
        return; // <--- Completer is NEVER completed if unmounted!
      }
      ...
    });
    return completer.future;
  }
  ```
- **Issue**: When `_TypewriterIntroViewState` is unmounted during typewriter animation execution, `timer.cancel()` returns early without calling `completer.complete()`. The returned `Future<void>` remains uncompleted indefinitely, suspending the `_runSequence()` async chain in memory and leaking the completer.
- **Recommendation**: Call `if (!completer.isCompleted) completer.complete();` before returning when `!mounted` or `_isFinished`.

### 2.2 Critical Session Switch Data Race & Storage Corruption
- **File**: `lib/features/career_path/presentation/interview_controller.dart`
- **Lines 97-100 & 203-238**:
  ```dart
  Future<void> loadSession(String newSessionId) async {
    sessionId = newSessionId;
    await _init();
  }
  ```
- **Issue**: `loadSession` mutates the instance variable `sessionId` and invokes `_init()`, which in turn triggers `_evaluate()`. If a user quickly switches sessions (e.g. tapping different items in `ChatSidebar`), an in-flight `_evaluate()` call from the previous session will read `this.sessionId` (which now points to the *new* session ID) and save the *old* session's Career DNA under the new session's ID. This causes severe cross-session data corruption in Isar storage.
- **Recommendation**: Pass `sessionId` as a parameter through internal async methods or use a local token check `if (currentSessionId != sessionId) return;` after each `await`.

### 2.3 UI Tree Mismatch in Dismissible Swiper
- **File**: `lib/features/job_hunter/presentation/screens/job_swiper_screen.dart`
- **Lines 106-118**:
  ```dart
  onDismissed: (direction) {
    if (direction == DismissDirection.startToEnd) {
      notifier.markMatchDisliked(match.id);
    } else {
      EligibilityGrindModal.show(context, match, ...);
    }
  }
  ```
- **Issue**: `Dismissible` removes the child widget from the Flutter element tree immediately upon swipe completion. In the `else` branch (Swipe Left), the match item is NOT removed from `activeMatches` state. Consequently, the card is visually removed by Flutter, but the index mapping in `activeMatches` remains unchanged, leading to index drift and state desynchronization.
- **Recommendation**: Ensure `notifier.markMatchApplied` or state updates occur consistently when `Dismissible` triggers `onDismissed`.

### 2.4 $O(N^2)$ Quadratic Algorithmic Bottleneck in JSON Parser
- **File**: `lib/features/career_path/data/utils/llm_response_parser.dart`
- **Lines 36-46 & 89-99**:
  ```dart
  for (final open in openBraces) {
    for (final close in closeBraces.reversed) {
      if (close > open) {
        final candidate = cleaned.substring(open, close + 1);
        try {
          jsonDecode(candidate);
          return candidate;
        } catch (_) {}
      }
    }
  }
  ```
- **Issue**: For malformed or verbose LLM responses containing multiple opening/closing braces, this nested loop runs $O(N^2)$ candidate slices and attempts full `jsonDecode` calls on each pair. On long outputs, this leads to CPU spikes and main thread freezing (UI jank / ANR).
- **Recommendation**: Replace quadratic brute-force with stack-based brace tracking or regex-based JSON extraction.

### 2.5 Dynamic Cast Risk in AI Provider Client
- **File**: `lib/core/ai/data/ai_provider_client.dart`
- **Lines 50-52**:
  ```dart
  final data = response.data;
  if (data['choices'] != null && data['choices'].isNotEmpty) {
  ```
- **Issue**: Direct index access `data['choices']` assumes `data` is a `Map`. If Dio returns a non-Map response (e.g. plain text error or String), `data['choices']` throws an uncaught `TypeError` / `NoSuchMethodError`.
- **Recommendation**: Add a guard `if (data is Map<String, dynamic> && data['choices'] is List)`.

---

## Section 3: RepoGraph Health Policy Compliance

According to engineering guidelines (`AGENTS.md`), Dart components must maintain `@repograph` headers detailing `depends_on:` and `owns:` metadata, with zero layer violations.

### 3.1 Unannotated Files (21 Files Missing `@repograph`)
Out of 53 non-generated Dart files in `lib/`, 21 files lack `@repograph` annotations:
- `lib/main.dart`
- `lib/core/ai/application/credential_saver.dart`
- `lib/core/ai/domain/ai_model_config.dart`
- `lib/core/ai/domain/ai_provider.dart`
- `lib/core/ai/domain/generation_config.dart`
- `lib/core/di/injection.dart`
- `lib/core/env/env_config.dart`
- `lib/core/logger/app_logger.dart`
- `lib/core/router/app_router.dart`
- `lib/core/theme/app_theme.dart`
- `lib/features/career_path/presentation/career_path_screen.dart`
- `lib/features/career_path/presentation/change_pace_dialog.dart`
- `lib/features/career_path/presentation/interview_screen.dart`
- `lib/features/career_path/presentation/leet_shifter_text.dart`
- `lib/features/career_path/presentation/onboarding_screen.dart`
- `lib/features/settings/presentation/ai_settings_controller.dart`
- `lib/features/settings/presentation/ai_settings_screen.dart`
- `lib/features/career_path/domain/entities/evidence_packet.dart`
- `lib/features/career_path/domain/entities/interview_evaluation_result.dart`
- `lib/features/career_path/domain/entities/learning_resource.dart`
- `lib/features/career_path/domain/entities/node_completion_state.dart`

### 3.2 Incomplete `@repograph` Headers (Missing `depends_on` / `owns`)
Several annotated files lack mandatory `depends_on:` and `owns:` fields:
- `lib/core/ai/data/ai_provider_client.dart`
- `lib/core/network/dio_client.dart`
- `lib/features/settings/data/ai_config_repository.dart`

---

## Action Plan & Verification Matrix

| Defect / Policy Issue | Target File(s) | Fix Summary | Verification Command |
|---|---|---|---|
| Invalid `@override` | `secure_credential_store.dart` | Remove `@override` tags on non-overridden methods | Code inspection |
| Context Async Gap | `change_pace_dialog.dart`, `interview_screen.dart` | Add `if (!mounted) return;` post-await | Code inspection |
| Suspended Future / Completer Leak | `onboarding_screen.dart` | Complete completer when unmounted in `_typeText` / `_eraseText` | Code inspection |
| Cross-Session Storage Race | `interview_controller.dart` | Scrape & bind `sessionId` per call | Code inspection |
| $O(N^2)$ JSON Parsing Bottleneck | `llm_response_parser.dart` | Refactor to single-pass stack parsing | Code inspection |
| Missing `@repograph` Metadata | 21 unannotated `.dart` files | Add `@repograph` headers with `depends_on` & `owns` | `dart run tool/repograph/bin/repograph.dart validate --dir app` |

