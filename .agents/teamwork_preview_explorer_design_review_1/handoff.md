# Handoff Report: CareerCraft AI Engineering Audit

## 1. Observation
- Misconfigured DI/State: `app/lib/features/career_path/application/roadmap_notifier.dart` (lines 246–253) accesses the global service locator `getIt` inside a Riverpod provider.
- Model Duplication: Redundant mappings between domain and persistence layers are found in `app/lib/features/career_path/domain/entities/roadmap.dart` (lines 3–41) and `app/lib/features/career_path/data/local/models/roadmap_isar.dart` (lines 10–43).
- Critical Crash Vulnerability: In `app/lib/features/career_path/data/local/isar_storage_repository.dart` (lines 62–68), the deserialization of chat state performs `parts.sublist(1)` on pipe-separated messages, which will crash with a `RangeError` if a stored message lacks a pipe character.
- Modularity Coupling: `app/lib/features/career_path/presentation/onboarding_screen.dart` (lines 7–8, 187) references settings feature controllers (`aiSettingsControllerProvider`).
- Silent Swallowing of Errors: In `app/lib/features/career_path/data/repositories/default_ai_coach_repository.dart` (lines 373–375), the repository catches all exceptions during node expansion and silently returns mock fallback content:
  ```dart
  } catch (_) {
    // Catch any exception thrown in setup or otherwise
  }
  return _generateFallbackNode(node);
  ```
- Missing Tavily API UI: `app/lib/features/career_path/data/repositories/tavily_search_provider.dart` (lines 16–23) resolves Tavily search API key, but no input fields exist in the UI settings screen (`ai_settings_screen.dart`).
- Font Override Redundancies: Redundant manual `GoogleFonts.jetBrainsMono(...)` styling overrides exist on almost every `Text` widget in CareerPathScreen, InterviewScreen, and NodeDetailsScreen.
- Markdown Rendering Regression: Raw markdown strings are displayed inside a standard `Text` widget in `NodeDetailsScreen` (lines 165–171).
- Performance Bottlenecks: Periodic timers run `setState` updates every 50ms for typing animations inside OnboardingScreen (lines 78–95) and every 80ms inside LeetShifterText (lines 66–81).

## 2. Logic Chain
1. *Observation 1 & 2*: If `getIt` is accessed directly inside Riverpod providers, dependencies cannot be overridden at the provider level. Thus, unit tests are tightly coupled to the global singleton registry.
2. *Observation 3*: If `parts.sublist(1)` is invoked on a string array that has a length of 1 (which occurs when no pipe character is found), Dart throws a `RangeError`. This will crash the app upon loading the interview screen.
3. *Observation 4*: If `onboarding_screen.dart` depends directly on `aiSettingsControllerProvider` from the settings directory, modularity is broken, creating feature coupling in violation of policy `ARCH-005`.
4. *Observation 5*: If the repository catches all errors and returns mock fallback data, the calling notifier receives a valid node instance. Therefore, the calling notifier's `catch` block is dead code, and users never receive warnings about expired API keys, misconfigured models, or network drops.
5. *Observation 6*: If no UI fields are provided for the Tavily API key, it cannot be configured by end-users, rendering search-based node expansion (Deep Research) permanently disabled in production.
6. *Observation 7*: If JetBrains Mono is defined globally in the text theme, calling `GoogleFonts.jetBrainsMono` on every text widget is redundant and leads to excessive allocations.
7. *Observation 8*: If raw markdown is displayed inside a standard `Text` widget, it fails to parse headers and bullet points, resulting in poor formatting.
8. *Observation 9*: Rebuilding the entire onboarding screen every 50ms via `setState` during typewriter animations causes high CPU usage.

## 3. Caveats
- No active environment runtime test execution was performed. The audit is strictly based on code inspection and logic tracing.
- Third-party packages (e.g. Flutter Secure Storage, GoRouter, Riverpod) are assumed to function according to their official documentation specs.

## 4. Conclusion
The CCAI codebase has solid architecture foundations, but suffers from critical bugs (silent error swallowing, serialization crash risk), missing UI configurations (no Tavily API settings), and performance issues (typewriter rebuilds, manual font overrides, global provider coupling). The findings are fully documented with specific code citations in `findings.md`.

## 5. Verification Method
- Code Review: Inspect the files cited in Section 1 to verify the logic and exact line numbers.
- Automated Tests: Run the test suite via the command:
  ```powershell
  flutter test
  ```
  Check that the test suite passes, but note that the current tests do not cover the Tavily UI configuration omission, raw markdown rendering regression, or the chat history range error crash.
