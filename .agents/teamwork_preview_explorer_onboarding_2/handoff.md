# Handoff Report: Welcome Onboarding Screen & Typewriter Animation

This report details the investigation and design for implementing the welcome onboarding flow for Milestone 2.

---

## 1. Observation
The following file components and structures were inspected:

1. **AI Settings Controller**:
   * Path: `app/lib/features/settings/presentation/ai_settings_controller.dart`
   * Method `testAndSave`:
     ```dart
     Future<bool> testAndSave(String apiKey) async {
       if (state.isLoading) return false;
       if (apiKey.isEmpty) {
         state = state.copyWith(error: 'API Key is required');
         return false;
       }
       ...
       try {
         final success = await _client.testConnection(config: config, apiKey: apiKey);
         if (!success) {
           state = state.copyWith(isLoading: false, error: 'Connection failed. Check API key and model ID.');
           return false;
         }
         await _configRepo.saveConfig(config);
         await _credStore.saveApiKey(state.provider.name, apiKey);
         state = state.copyWith(isLoading: false, connectionSuccess: true);
         return true;
       } catch (error) {
         state = state.copyWith(isLoading: false, error: error.toString());
         return false;
       }
     }
     ```
   * Global state check:
     ```dart
     final aiConfigStateProvider = FutureProvider<bool>((ref) async {
       final repo = getIt<AIConfigRepository>();
       final cred = getIt<AICredentialStore>();
       
       final config = await repo.getConfig();
       if (config == null) return false;
       
       return await cred.hasApiKey(config.provider.name);
     });
     ```

2. **App Router Redirection**:
   * Path: `app/lib/core/router/app_router.dart`
   * Original redirection guard:
     ```dart
     final hasConfig = await ref.read(aiConfigStateProvider.future);
     if (!hasConfig && !isSettings) {
       return '/settings';
     }
     ```

3. **App Themes and Styling**:
   * Path: `app/lib/core/theme/app_theme.dart`
   * Typeface: `GoogleFonts.jetBrainsMonoTextTheme` (lines 28, 144).
   * Monospace aesthetic is used globally across inputs, buttons, and app bars.

---

## 2. Logic Chain
The steps leading to the proposed design are as follows:

1. **Routing Strategy**:
   * If a user doesn't have settings configured (i.e. `hasConfig` is false), the router currently forces them to `/settings`.
   * To guide new users, the redirect guard must instead point them to `/onboarding`.
   * `/onboarding` must be declared as a separate `GoRoute` leading to `OnboardingScreen`.
   * Loop prevention is required so that the guard does not run redirects while the user is already on `/onboarding` or `/settings`.

2. **Animation Implementation**:
   * We need precise sequence control: Type (1) -> Pause -> Erase -> Pause -> Type (2) -> Pause -> Transition.
   * Standard asynchronous primitives in Dart (`Future.delayed` and `async`/`await`) allow writing this as a simple linear sequential execution block inside the stateful widget's lifecycle.
   * `AnimatedSwitcher` provides clean out-of-the-box cross-fade transitions when switching children with distinct keys.

3. **Form Integrity and Validation**:
   * Users expect back/next buttons to persist already typed data (e.g. going back from Step 3 to Step 2 shouldn't clear their API key).
   * Declaring `TextEditingController` instances at the parent `OnboardingScreen` state level preserves values throughout the lifecycle of the wizard.
   * Standard validation (`GlobalKey<FormState>`) enforces that model name and API key inputs cannot be left blank before proceeding.

4. **Saving Config**:
   * Since `aiSettingsControllerProvider` is configured as `autoDispose`, updating its fields and calling `testAndSave` behaves predictably.
   * On success, invalidating `aiConfigStateProvider` enables the router redirect guard to pass on subsequent navigations.

---

## 3. Caveats
* **Network Restrictions**: The connection test inside `testAndSave` contacts an external provider API. While testing locally in code-only mode, the connection test should be mocked or dummy keys can be simulated.
* **Auto-dispose provider**: The settings controller is configured as `autoDispose`. If `OnboardingScreen` unmounts, the settings state resets. However, since the final API key is entered at Step 3 and saved right away, this is safe.

---

## 4. Conclusion
The implementation of R2 Welcome Onboarding Screen is feasible, low-risk, and conforms to the app's clean terminal-based monospace theme. 
The recommended steps are:
1. Register `/onboarding` route and update router guards in `app/lib/core/router/app_router.dart`.
2. Implement the `OnboardingScreen` widget in `app/lib/features/career_path/presentation/onboarding_screen.dart` using a sequential `async` typing engine and step controllers.
3. Validate and submit input values on step completion using the existing settings controller.

---

## 5. Verification Method
After implementation, verification should follow:
1. **Manual flow test**:
   * Delete existing secure storage data or clear the database (to simulate a new user).
   * Start the app; verify it redirects to `/onboarding` automatically.
   * Observe the typewriter animation timings (Welcome to CCAI -> erase -> Let's get you started -> transition to Step 1).
   * Fill out Step 1 (Provider), Step 2 (Model), and Step 3 (API Key).
   * Test empty input validations.
   * Click save, verify successful transition to outro typing animation ("That's all, Here you go."), and redirection to `/`.
2. **Build and Test Verification**:
   * Run the Flutter analyzer: `flutter analyze`.
   * Run unit and widget tests: `flutter test`.
