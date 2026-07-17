# Onboarding Screen & Typewriter Animation - Handoff Report

## 1. Observation

During the read-only investigation, the following files were inspected in the codebase:
- **`app/lib/features/settings/presentation/ai_settings_controller.dart`** (Lines 41-96): Defines `AISettingsController` which exposes `updateProvider`, `updateModelId`, and `testAndSave`.
  - In `AISettingsController` (Line 66):
    ```dart
    Future<bool> testAndSave(String apiKey) async { ... }
    ```
  - In `AISettingsController` state initialization (Lines 46-49):
    ```dart
    AISettingsController(this._configRepo, this._credStore, this._client)
        : super(AISettingsState(provider: AIProvider.openRouter, modelId: 'meta-llama/llama-3-8b-instruct')) {
      _loadInitial();
    }
    ```
- **`app/lib/features/settings/presentation/ai_settings_screen.dart`** (Lines 15-45, 118-206): Employs `aiSettingsControllerProvider` to manage settings updates. Illustrates input text formatting, error message wrappers, and successful connection banner designs.
- **`app/lib/core/router/app_router.dart`** (Lines 11-30): Restricts access to app screens by checking `aiConfigStateProvider`:
  ```dart
  final hasConfig = await ref.read(aiConfigStateProvider.future);
  if (!hasConfig && !isSettings) {
    return '/settings';
  }
  ```
- **`app/lib/core/theme/app_theme.dart`** (Lines 27-258): Outlines light and dark styling parameters using `GoogleFonts.jetBrainsMonoTextTheme`.

---

## 2. Logic Chain

1. **Routing Requirements**:
   - The user currently gets redirected to `/settings` if they have no valid credentials or configuration stored (Observation in `app_router.dart`, Line 18-20).
   - In Milestone 2, the onboarding screen (`OnboardingScreen`) should replace settings for initial onboarding redirect, while settings screen `/settings` remains available for post-onboarding updates.
   - Therefore, a new route `/onboarding` must be defined, and the redirect logic updated: if `!hasConfig && !isOnboarding && !isSettings`, redirect to `/onboarding`.

2. **Sequential Animation Requirements**:
   - The onboarding screen must play a splash intro: type "Welcome to CCAI" -> pause 900ms -> erase -> pause 300ms -> type "Let's get you started" -> pause 1200ms -> transition to Step 1 (Onboarding Form).
   - After Step 3 is completed and settings successfully verified, it must play a splash outro: type "That's all, Here you go." -> pause 1200ms -> redirect to `/`.
   - Managing these sequences sequentially is best done using async/await loops inside a `StatefulWidget` using `Future.delayed` to update a `_displayText` state variable, which is highly readable and requires minimal boilerplate.

3. **Controller & Validation Integration**:
   - The setup forms require inputs for `AIProvider`, `modelId`, and `apiKey`.
   - `AISettingsController` handles the network connection verification and credentials save via `testAndSave(apiKey)` (Observation in `ai_settings_controller.dart`, Line 66).
   - Therefore, the widget must update the provider and modelId in the controller state as the user progresses through Steps 1 and 2, and then call `testAndSave` in Step 3.
   - Upon successful save, we invalidate `aiConfigStateProvider` so that subsequent checks inside the router redirect evaluate to `true`, and route the user to `/`.

---

## 3. Caveats

- We did not implement or write code to the source folders since this is a read-only investigation.
- We assumed the existing `aiSettingsControllerProvider.notifier.testAndSave` works correctly and securely as currently implemented.
- We assume that the transition between splash screens and step setup is a full-screen cross-fade transition, which can be elegantly managed via Flutter's `AnimatedCrossFade`.

---

## 4. Conclusion

The implementation of R2 Welcome Onboarding Screen & Typewriter Animation is highly straightforward and integrates cleanly with the existing `AISettingsController`. The proposed design provides a robust state-machine flow, mitigates key UI race conditions (such as asynchronous settings loading in text fields and active keyboard clipping), and preserves styling consistency (JetBrains Mono font, theme colors).

---

## 5. Verification Method

To verify the implementation once written:
1. **Visual Walkthrough**:
   - Launch the application without credentials. Ensure it routes to `/onboarding` instead of `/settings`.
   - Observe the typewriter intro: "Welcome to CCAI" -> erase -> "Let's get you started" -> fade into step-by-step form.
   - Step 1: Provider selection dropdown should display "OpenRouter".
   - Step 2: Model ID field must default to "meta-llama/llama-3-8b-instruct" and prevent proceeding to Step 3 if cleared.
   - Step 3: Enter invalid API key -> click "Test & Save" -> verify error display. Enter valid API key -> click "Test & Save" -> verify transition to splash outro ("That's all, Here you go.") and subsequent redirect to the interview screen `/`.
2. **Automated Testing**:
   - Run the Flutter test suite to ensure no regressions:
     ```bash
     flutter test
     ```
