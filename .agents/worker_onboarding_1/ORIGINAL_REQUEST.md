## 2026-07-14T15:32:41Z
You are a teamwork_preview_worker.
Your working directory is D:\Projects\CCAI\.agents\worker_onboarding_1.
Your task is to implement the Welcome Onboarding Screen & Typewriter Animation (OnboardingScreen) for Milestone 2.

Follow the designs in:
- D:\Projects\CCAI\.agents\teamwork_preview_explorer_onboarding_2\analysis.md
- D:\Projects\CCAI\.agents\teamwork_preview_explorer_onboarding_1\analysis.md

Implementation requirements:
1. Create a stateful widget `OnboardingScreen` inside `app/lib/features/career_path/presentation/onboarding_screen.dart`.
2. Implement typewriter splash animations:
   - Intro: Type "Welcome to CCAI" -> pause 900ms -> erase character-by-character -> pause 300ms -> type "Let's get you started" -> pause 1200ms -> cross-fade transition to Step 1.
   - Outro: Type "That's all, Here you go." -> pause 1200ms -> transition to Chat/Roadmap screen ("/").
3. Implement step-by-step setup forms:
   - Step 1: Provider selection dropdown.
   - Step 2: Model name text input. Binds to a controller pre-filled with state.modelId.
   - Step 3: API Key obscured text input with inline "show"/"hide" mask toggle button.
4. On step 3 finish, call `aiSettingsControllerProvider.notifier.testAndSave(apiKey)` to save settings. On success, route to outro splash, then redirect to `/`. Make sure to invalidate `aiConfigStateProvider` on success so the router state updates correctly.
5. Prevent physical/system back navigation using a `PopScope(canPop: false)` around the onboarding content.
6. Match the styling (GoogleFonts.jetBrainsMono, theme colors, input borders) of settings screen.

MANDATORY INTEGRITY WARNING:
DO NOT CHEAT. All implementations must be genuine. DO NOT hardcode test results, create dummy/facade implementations, or circumvent the intended task. A Forensic Auditor will independently verify your work. Integrity violations WILL be detected and your work WILL be rejected.

Run compilation and basic sanity checks (e.g. flutter analyze) after implementation. Write a handoff report when complete. Send a message to the parent when done.
