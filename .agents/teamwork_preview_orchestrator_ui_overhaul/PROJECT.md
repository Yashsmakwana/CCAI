# Project: CareerCraft AI UI Overhaul

## Architecture
- Presentation Layer:
  - `LeetShifterText`: Stateful widget doing character shifts to Leet analogs at 30% probability on an 80ms timer interval, with an emerald green blinking cursor.
  - `OnboardingScreen`: Stateful widget with typewriter animations (Intro, Outro) and a 3-step setup form (Provider, Model, API Key).
- Routing Layer:
  - `app_router.dart`: Updates to redirect unconfigured states to `/onboarding` instead of `/settings`.
- Test Layer:
  - `widget_test.dart` updates and new widget tests verifying rendering.

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|---|---|---|---|
| 1 | M1. LeetShifterText | Implement LeetShifterText, integrate in InterviewScreen | none | VERIFYING (ad02f730-ed75-4caa-bd3a-a8ebdb5c2e9d) |
| 2 | M2. OnboardingScreen | Implement OnboardingScreen setup and typewriter animations | none | VERIFYING (bbce2996-10d5-41bb-82f6-3b508cf580a4) |
| 3 | M3. Router & Tests | Update app_router.dart, widget_test.dart, write widget tests | M1, M2 | VERIFYING (bbce2996-10d5-41bb-82f6-3b508cf580a4) |
| 4 | M4. Final Verification | Run flutter analyze, flutter test, flutter build apk --debug | M1, M2, M3 | VERIFYING |

## Interface Contracts
### LeetShifterText Widget
- Location: `app/lib/features/career_path/presentation/leet_shifter_text.dart`
- Class signature: `class LeetShifterText extends StatefulWidget { const LeetShifterText({super.key}); ... }`
- Used in `InterviewScreen` in place of `"thinking..."` loading text when `state.isLoading` is true.

### OnboardingScreen Widget
- Location: `app/lib/features/career_path/presentation/onboarding_screen.dart`
- Class signature: `class OnboardingScreen extends StatefulWidget { const OnboardingScreen({super.key}); ... }`
- Interacts with: `aiSettingsControllerProvider.notifier.testAndSave(apiKey)` to save settings.

### Router Redirect
- `/onboarding` is the new landing/onboarding page when `aiConfigStateProvider` is empty.
