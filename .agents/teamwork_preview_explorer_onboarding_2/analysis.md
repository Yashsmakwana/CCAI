# Onboarding Screen & Typewriter Animation Design

## Executive Summary
This document provides a comprehensive design and implementation plan for the Welcome Onboarding Screen (`OnboardingScreen`) and its corresponding typewriter animations for Milestone 2. 

The onboarding flow targets new users who have not yet configured their AI engine credentials. It will guide them through a step-by-step setup using a terminal-inspired, monospace styled wizard, complete with intro/outro typewriter animations and validation.

---

## 1. Typewriter Animation State Machine Design
Rather than using heavy third-party typewriter packages, the typewriter animation will be built using standard Flutter stateful widget lifecycle methods and Dart `async`/`await` asynchronous execution. This approach is highly reliable, readable, and prevents memory leaks when combined with `mounted` checks.

### State Representation
The onboarding screen manages its visual flow through an enum:
```dart
enum OnboardingStep {
  introSplash,
  providerSelect,
  modelSelect,
  apiKeyInput,
  outroSplash,
}
```

### Intro/Outro Sequence & Timings
1. **Intro Sequence**:
   * Type `"Welcome to CCAI"` (Speed: 50ms/character)
   * Pause for **900ms**
   * Erase `"Welcome to CCAI"` (Speed: 30ms/character)
   * Pause for **300ms**
   * Type `"Let's get you started"` (Speed: 50ms/character)
   * Pause for **1200ms**
   * Cross-fade transition to Step 1 (`OnboardingStep.providerSelect`)
2. **Outro Sequence**:
   * Type `"That's all, Here you go."` (Speed: 50ms/character)
   * Pause for **1200ms**
   * Navigate to `GoRouter` target `/` (Chat/Roadmap screen)

### Sequence Execution Pseudocode
Below is the core animation runner method implemented within the stateful widget:

```dart
String _displayText = "";
bool _showCursor = true;
Timer? _cursorBlinkTimer;

@override
void initState() {
  super.initState();
  // Start the cursor blink effect (500ms intervals)
  _cursorBlinkTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
    if (mounted) {
      setState(() {
        _showCursor = !_showCursor;
      });
    }
  });
  // Start the intro typewriter sequence
  _runIntroSequence();
}

@override
void dispose() {
  _cursorBlinkTimer?.cancel();
  super.dispose();
}

Future<void> _typeText(String text, {Duration speed = const Duration(milliseconds: 50)}) async {
  for (int i = 1; i <= text.length; i++) {
    await Future.delayed(speed);
    if (!mounted) return;
    setState(() {
      _displayText = text.substring(0, i);
    });
  }
}

Future<void> _eraseText({Duration speed = const Duration(milliseconds: 30)}) async {
  final text = _displayText;
  for (int i = text.length - 1; i >= 0; i--) {
    await Future.delayed(speed);
    if (!mounted) return;
    setState(() {
      _displayText = text.substring(0, i);
    });
  }
}

Future<void> _runIntroSequence() async {
  if (!mounted) return;

  // 1. Type "Welcome to CCAI"
  await _typeText("Welcome to CCAI");
  await Future.delayed(const Duration(milliseconds: 900));
  if (!mounted) return;

  // 2. Erase it
  await _eraseText();
  await Future.delayed(const Duration(milliseconds: 300));
  if (!mounted) return;

  // 3. Type "Let's get you started"
  await _typeText("Let's get you started");
  await Future.delayed(const Duration(milliseconds: 1200));
  if (!mounted) return;

  // 4. Transition to Step 1
  setState(() {
    _currentStep = OnboardingStep.providerSelect;
    _displayText = "";
  });
}

Future<void> _runOutroSequence() async {
  if (!mounted) return;

  setState(() {
    _currentStep = OnboardingStep.outroSplash;
    _displayText = "";
  });

  // 1. Type "That's all, Here you go."
  await _typeText("That's all, Here you go.");
  await Future.delayed(const Duration(milliseconds: 1200));
  if (!mounted) return;

  // 2. Redirect to main screen
  context.go('/');
}
```

---

## 2. Form Validation & Controller Integration

The `OnboardingScreen` will read and write to the existing `aiSettingsControllerProvider` defined in `app/lib/features/settings/presentation/ai_settings_controller.dart`.

### Local State Preservation
To make back-and-forth navigation smooth (e.g. stepping back to check the model ID), we instantiate separate `TextEditingController` objects at the parent widget level:
```dart
final _modelController = TextEditingController();
final _apiKeyController = TextEditingController();
bool _obscureApiKey = true;
```
By holding these in the parent `OnboardingScreen` state, their contents will not clear when navigating steps using the cross-fade animation inside `AnimatedSwitcher`.

### Step-by-Step Forms
* **Step 1: Provider Selection**
  * Display a `DropdownButtonFormField<AIProvider>` containing `AIProvider.values`.
  * Bind the value to the provider state: `state.provider`.
  * On changes, update the provider state:
    ```dart
    ref.read(aiSettingsControllerProvider.notifier).updateProvider(value);
    ```
* **Step 2: Model Name Text Input**
  * Form field: `TextFormField` bound to `_modelController`.
  * Validate using a `GlobalKey<FormState>` to ensure the string is not empty.
  * On next, commit it:
    ```dart
    ref.read(aiSettingsControllerProvider.notifier).updateModelId(_modelController.text.trim());
    ```
* **Step 3: API Key Input**
  * Form field: `TextFormField` bound to `_apiKeyController` with obscureText enabled by default.
  * Include a right-aligned text action toggle ("show"/"hide") to mask/unmask key.
  * Finish Button: Triggers `_finishAndSave()`.

### Finish & Save Handler
When the user clicks "Finish & Save" on Step 3:
1. Validate that the API Key field is not empty.
2. Call `ref.read(aiSettingsControllerProvider.notifier).testAndSave(apiKey)`.
3. Check the settings controller's loading state. If `isLoading` is true, display a circular progress spinner instead of the button label.
4. If the call succeeds (returns `true`):
   * Invalidate `aiConfigStateProvider` so the router knows valid config is now present.
   * Play the outro sequence: `_runOutroSequence()`.
5. If the call fails (returns `false`):
   * Display the error returned in the settings controller state (`state.error`) within an inline error block.

```dart
void _finishAndSave() async {
  if (!_step3FormKey.currentState!.validate()) return;
  
  final apiKey = _apiKeyController.text.trim();
  final success = await ref.read(aiSettingsControllerProvider.notifier).testAndSave(apiKey);
  
  if (success && mounted) {
    ref.invalidate(aiConfigStateProvider);
    _runOutroSequence();
  }
}
```

---

## 3. UI Styling & Router Integration

### Alignment with Design Language
To match the existing pages:
* Use `GoogleFonts.jetBrainsMono()` for all typography.
* Color definitions matching the theme tokens (`AppTheme.darkTheme` and `AppTheme.lightTheme`):
  * Muted foreground: `theme.brightness == Brightness.dark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280)`
  * Subtle foreground: `theme.brightness == Brightness.dark ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF)`
  * Accent: `theme.brightness == Brightness.dark ? const Color(0xFF22C55E) : const Color(0xFF16A34A)`
* Apply a layout constraint of `BoxConstraints(maxWidth: 500)` to center all widgets nicely on desktop screens.
* Include a clean step progress indicator with custom progress bars.

### GoRouter Redirect Guard Changes
Currently, the redirect rule in `app/lib/core/router/app_router.dart` is hardcoded to redirect to `/settings` if no configuration is found:
```dart
final hasConfig = await ref.read(aiConfigStateProvider.future);
if (!hasConfig && !isSettings) {
  return '/settings';
}
```

We must update this logic to:
1. Route new users to `/onboarding` instead of `/settings`.
2. Add a new `/onboarding` route targeting `OnboardingScreen`.
3. Prevent redirection loops by checking if the user is already on `/onboarding`.
4. Prevent already onboarded users from accessing `/onboarding` (redirecting them back to `/`).

```dart
final isSettings = state.matchedLocation == '/settings';
final isOnboarding = state.matchedLocation == '/onboarding';

try {
  final hasConfig = await ref.read(aiConfigStateProvider.future);
  if (!hasConfig && !isSettings && !isOnboarding) {
    return '/onboarding';
  }
  if (hasConfig && isOnboarding) {
    return '/';
  }
  if (hasConfig && state.matchedLocation == '/') {
    final roadmap = await getIt<StorageRepository>().getRoadmap();
    if (roadmap != null) return '/path';
  }
} catch (_) {
  if (!isSettings && !isOnboarding) return '/onboarding';
}
```

---

## 4. Risks & Concerns

| Risk | Mitigation |
| --- | --- |
| **Animation Memory Leaks**: Timers/delayed futures firing after the widget has been unmounted. | Ensure every `Future.delayed` call is immediately followed by an `if (!mounted) return;` check, and cancel the cursor timer inside `dispose()`. |
| **Redirect Loop / Locking**: If `aiConfigStateProvider` is not invalidated on success, the router will still think the user has no config, forcing them back to `/onboarding`. | Ensure `ref.invalidate(aiConfigStateProvider)` is called **immediately** upon `testAndSave` success before executing the outro sequence. |
| **State Reset on Navigation**: Going back to Step 1 or 2 resets input values in the text fields. | Use persistent `TextEditingController` instances declared in the parent widget state, and initialize the Model controller with the pre-existing state value. |
| **Accidental Back Button Press**: The user tries to navigate back using physical/system back buttons, disrupting the flow. | Wrap the `OnboardingScreen` body with a `PopScope(canPop: false)` widget (or `WillPopScope` depending on the exact Flutter version in use) to restrict system back navigation. |
