# Onboarding Screen & Typewriter Animation Design Document

This document outlines the architectural analysis, state machine design, and implementation plan for the `OnboardingScreen` (R2) in Milestone 2 of CareerCraft AI.

---

## 1. Typewriter Animation State Machine Design

The onboarding experience starts with a typewriter intro, transitions into a step-by-step form, and ends with a typewriter outro. The state machine is designed to be highly reliable, sequential, and safely cleanup resources upon disposal.

### State Transitions Diagram
```
[Start]
   │
   ▼
(introWelcomeTyping: "Welcome to CCAI")
   │
   ▼ (Wait for typing complete)
(introWelcomePause: 900ms)
   │
   ▼ (Timer finishes)
(introWelcomeErasing: Backspacing)
   │
   ▼ (Wait for erase complete)
(introErasedPause: 300ms)
   │
   ▼ (Timer finishes)
(introStartedTyping: "Let's get you started")
   │
   ▼ (Wait for typing complete)
(introStartedPause: 1200ms)
   │
   ▼ (Cross-fade animation)
[Form Setup Mode (Steps 1 ➔ 2 ➔ 3)]
   │
   ▼ (Step 3: Test & Save returns true)
[Cross-fade animation back to text]
   │
   ▼
(outroTyping: "That's all, Here you go.")
   │
   ▼ (Wait for typing complete)
(outroPause: 1200ms)
   │
   ▼ (Timer finishes)
[Navigate to "/"]
```

### Typewriter Logic and Timers
- **Blinking Cursor**: A periodic timer (`Timer.periodic` with a 500ms duration) toggles a `_showCursor` boolean to alternate between displaying the character (e.g. `_` or `|`) and hiding it.
- **Asynchronous Typing Sequence**: Instead of complex nesting of timers, the sequence of typing, erasing, and pausing is handled cleanly using a sequential async method in the widget state.
- **Character Delay**: 
  - Typing speed: 85 milliseconds per character.
  - Backspace (erasure) speed: 40 milliseconds per character.
- **Cross-Fade Transition**: Utilizes Flutter's built-in `AnimatedCrossFade` to transition between the Centered Splash Text and the constrained Step Form card.

---

## 2. Form Validation & Controller Integration

The onboarding forms collect three critical configuration parameters sequentially to setup the application's AI gateway credentials:

### Form Steps Details
1. **Step 1: Provider selection dropdown**: Prefilled and defaulted to `AIProvider.openRouter`. Allows the user to select the provider (matching standard dropdown styling from settings).
2. **Step 2: Model name text input**: Prefilled with the default model ID retrieved from the controller state (e.g. `meta-llama/llama-3-8b-instruct`).
3. **Step 3: API Key obscured text input**: An obscured input text field with an inline text button showing "show" or "hide" dynamically.

### State and Field Binding
- The form fields should bind using text editing controllers to local state, updating the Riverpod controller when modified.
- **Step 1**: Uses `ref.read(aiSettingsControllerProvider.notifier).updateProvider(val)` when the dropdown changes.
- **Step 2**: The model name input binds to a `TextEditingController` pre-filled with the current state's `modelId`. When the user changes it, call `ref.read(aiSettingsControllerProvider.notifier).updateModelId(val)`.
- **Step 3**: The API key input binds to `_apiKeyController`. When the user submits, call `ref.read(aiSettingsControllerProvider.notifier).testAndSave(apiKey)`.

### Form Validation Rules
- **Provider validation**: Automatically validated (bound enum selection is non-null).
- **Model ID validation**: Required field. Cannot be empty. Displays standard form helper/error text if empty.
- **API Key validation**: Required field. Cannot be empty. Must show inline error if saving fails.
- Validation is enforced at each step using a standard `Form` with a `GlobalKey<FormState>`. The "Continue" button checks `_formKey.currentState!.validate()`.

---

## 3. Risks, Concerns & Mitigations

### 1. Concurrency and Unmounted State Check
- **Risk**: If the user leaves the page or the app is closed while the asynchronous typing futures are running, calls to `setState` will throw an exception (`Unhandled Exception: setState() called after dispose()`).
- **Mitigation**: Every asynchronous delay or typing frame completion must be guarded with `if (!mounted) return`. The cursor blink timer must be explicitly cancelled inside the widget `dispose()` callback.

### 2. State Loss during Transitions
- **Risk**: Swapping step widgets dynamically inside the same container might cause the text input controllers to lose focus or re-render, erasing the user's input.
- **Mitigation**: Maintain the `TextEditingController` instances at the parent state level, and use `IndexedStack` or conditional layout rendering within a persistent `Form` widget.

### 3. GoRouter Redirect Loop
- **Risk**: The current router redirect logic forces the user back to settings (`/settings`) if `hasConfig` is false. If we introduce `/onboarding` as the new landing page, we must modify the router to redirect to `/onboarding` instead of `/settings`, while explicitly ignoring redirection for the `/onboarding` location to prevent an infinite redirect loop.
- **Mitigation**: Update `app_router.dart` redirect guard to explicitly ignore redirects if `state.matchedLocation == '/onboarding'`.

### 4. Controller Auto-Dispose Lifecycle
- **Risk**: `aiSettingsControllerProvider` is configured as `autoDispose`. If the settings state is disposed of during navigation, inputted values might get reset.
- **Mitigation**: The onboarding screen should read configuration values at initialization and update local controllers immediately.

---

## 4. UI/UX Style Matching

To match the rest of the CareerCraft AI design aesthetic:
- **Font**: Use `GoogleFonts.jetBrainsMono` for all titles, headers, form fields, and console elements.
- **Theme integration**:
  - The cursor and progress indicator should be colored with `theme.primaryColor` (`accent`).
  - Dropdown values should match the `theme.colorScheme.onBackground` and use a dropdown background color matching `theme.scaffoldBackgroundColor`.
  - Use custom border outlines matching the `InputDecorationTheme` defined in `app_theme.dart` (underlined inputs).
- **Console Prompt styling**:
  - Add text like `SETUP STAGE` or `ONBOARDING` in subtle, letter-spaced uppercase header text.
  - Suffix icon for the show/hide text button should have an inline minimum sizing footprint.
