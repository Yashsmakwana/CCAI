# Production-Grade Pass: Implementation Plan

> **Repository**: `D:\Projects\CCAI\app`
> **Baseline**: 97/97 tests passing, 60 analyzer issues, 32 files with @repograph boilerplate
> **Target**: 0 analyzer issues, 97+ tests passing, 0 boilerplate, production-grade UI/UX and security

---

## Track A: Analyzer & Debugging Fixes

### A1. Remove stale `@override` in `secure_credential_store.dart`

**File**: `lib/core/ai/data/secure_credential_store.dart`
**Problem**: 4 `@override` annotations on methods that no longer override an interface (interface was removed in ponytail audit).
**Lines to delete**: 18, 23, 28, 34

```diff
  // Line 18: delete this line
- @override
  Future<void> saveApiKey(String providerName, String apiKey) async {

  // Line 23: delete this line
- @override
  Future<String?> getApiKey(String providerName) async {

  // Line 28: delete this line
- @override
  Future<bool> hasApiKey(String providerName) async {

  // Line 34: delete this line
- @override
  Future<void> deleteApiKey(String providerName) async {
```

---

### A2. Remove stale `@override` in `isar_storage_repository.dart`

**File**: `lib/features/career_path/data/local/isar_storage_repository.dart`
**Problem**: 20 `@override` annotations on methods that no longer override an interface.
**Lines to delete**: 45, 56, 62, 70, 121, 129, 138, 144, 153, 160, 169, 178, 187, 193, 202, 209, 218, 228, 237, 243

**Action**: Delete every `@override` annotation in this file. The class does not extend or implement any abstract class.

---

### A3. Fix deprecated `Radio` widget in `interview_screen.dart`

**File**: `lib/features/career_path/presentation/interview_screen.dart`
**Lines**: 319-328
**Problem**: `Radio.groupValue` and `Radio.onChanged` deprecated after Flutter 3.32.

Replace:
```dart
// Lines 319-328
Radio<ResearchPolicyType>(
  value: policy.type,
  groupValue: state.researchPolicy.type,
  onChanged: state.isLoading
      ? null
      : (_) => ref.read(interviewControllerProvider.notifier).selectResearchPolicy(policy),
  activeColor: Theme.of(context).colorScheme.primary,
  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
  visualDensity: VisualDensity.compact,
),
```

With:
```dart
Radio<ResearchPolicyType>.adaptive(
  value: policy.type,
  toggleable: false,
),
```
And wrap the parent widget tree with `RadioGroup<ResearchPolicyType>` providing `groupValue` and `onChanged` at the list level.

---

### A4. Fix `LIBRARY_ANNOTATIONS` lint in 10 test files

**Problem**: `@Tags` or `@TestOn` annotations at line 1 must be preceded by a `library;` directive.

**Files** (all at line 1):
1. `test/features/career_path/ai_reliability_test.dart`
2. `test/features/career_path/deep_research_test.dart`
3. `test/features/career_path/interview_progression_test.dart`
4. `test/features/career_path/leet_shifter_text_test.dart`
5. `test/features/career_path/onboarding_screen_test.dart`
6. `test/features/career_path/roadmap_generation_test.dart`
7. `test/features/career_path/track_a_implementation_test.dart`
8. `test/features/career_path/track_b_implementation_test.dart`
9. `test/features/chat_history/chat_session_test.dart`
10. `test/features/chat_history/m1_adversarial_test.dart`

**Fix** (identical for all 10 files): Prepend `library;` before the annotation:
```diff
+ library;
+
  @Tags(['logic'])
  import 'package:flutter_test/flutter_test.dart';
```

---

### A5. Exclude generated `.g.dart` files from analysis

**File**: `analysis_options.yaml`
**Problem**: 24 `EXPERIMENTAL_MEMBER_USE` warnings from Isar-generated code in:
- `lib/features/chat_history/data/models/chat_session_isar.g.dart`
- `lib/features/chat_history/data/models/path_version_isar.g.dart`

**Fix**: Add exclusion block at the top level:
```diff
  include: package:flutter_lints/flutter.yaml

+ analyzer:
+   exclude:
+     - "**/*.g.dart"
+     - "**/*.freezed.dart"
+
  linter:
```

---

## Track B: UI/UX Polish

### B1. Extend theme system in `app_theme.dart`

**File**: `lib/core/theme/app_theme.dart`
**Action**: Add the following missing `ThemeData` components to both `lightTheme` and `darkTheme`:
- `SnackBarThemeData` — styled success/error/warning notifications using JetBrains Mono
- `ProgressIndicatorThemeData` — accent-colored loading indicators
- `TooltipThemeData` — dark tooltip with JetBrains Mono text
- `DividerThemeData` — uses `lightBorder`/`darkBorder` colors
- `BottomNavigationBarThemeData` — consistent nav styling if bottom nav is used

### B2. Create reusable state widgets

**File**: `lib/core/theme/state_widgets.dart` [NEW]
**Action**: Create 3 reusable widgets:
- `CcaiLoadingIndicator` — a branded shimmer/pulse loader using `flutter_animate`
- `CcaiErrorCard` — a styled error card with retry button using accent colors
- `CcaiEmptyState` — a styled empty state with icon + message

### B3. Upgrade `_FeatureCard` with glassmorphism

**File**: `lib/features/home/presentation/home_screen.dart`
**Lines**: 246-382 (`_FeatureCard` widget)
**Action**:
- Wrap card content with `ClipRRect` + `BackdropFilter(filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10))`
- Add subtle gradient overlay on press
- Add soft `BoxShadow` for depth

### B4. Add smooth page transitions

**File**: `lib/core/router/` (router configuration file)
**Action**: Replace default `GoRoute` with `CustomTransitionPage` using `FadeTransition`:
```dart
pageBuilder: (context, state) => CustomTransitionPage(
  child: const SomeScreen(),
  transitionsBuilder: (context, animation, secondaryAnimation, child) =>
      FadeTransition(opacity: animation, child: child),
),
```

---

## Track C: Security Hardening

### C1. Replace `debugPrint` with structured logger

**4 occurrences** to fix:

| File | Line | Current | Replace With |
|------|------|---------|--------------|
| `lib/core/ai/data/ai_provider_client.dart` | 121 | `debugPrint('AI Connection Test failed: $e')` | `appLogger.w('AI Connection Test failed', error: e)` |
| `lib/core/ai/data/ai_provider_client.dart` | 123 | `debugPrint('AIFailure message: ${e.message}')` | `appLogger.w('AIFailure: ${e.message}')` |
| `lib/features/career_path/data/repositories/tavily_search_provider.dart` | 67 | `debugPrint('Tavily search failed: $e')` | `appLogger.w('Tavily search failed', error: e)` |
| `lib/features/career_path/presentation/onboarding_screen.dart` | 87 | `debugPrint("GoRouter navigation fallback: $e")` | `appLogger.d('GoRouter navigation fallback', error: e)` |

Also add `import 'package:careercraft/core/logger/app_logger.dart';` to each file if missing.

### C2. Secure `.env` in `.gitignore`

**File**: `.gitignore`
**Action**: Add:
```
.env
!.env.example
```
Then run `git rm --cached .env` to unstage the committed `.env`.

### C3. Add Dio interceptor for log sanitization

**File**: `lib/core/network/dio_client.dart`
**Action**: Add a `LogInterceptor` (or custom interceptor) that strips `Authorization` headers from logged requests:
```dart
static Dio create() {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) {
      // Sanitize auth headers before logging
      final sanitized = Map<String, dynamic>.from(options.headers);
      if (sanitized.containsKey('Authorization')) {
        sanitized['Authorization'] = '***REDACTED***';
      }
      handler.next(options);
    },
  ));
  return dio;
}
```

### C4. Add input length validation in AI prompt construction

**File**: `lib/core/ai/data/ai_provider_client.dart`
**Location**: `generateText()` method, before constructing `messages` (line 22)
**Action**: Add max prompt length guard:
```dart
const maxPromptLength = 50000; // ~50k chars ≈ ~12.5k tokens
if (userPrompt.length > maxPromptLength) {
  throw AIFailure(
    'Prompt too long (${userPrompt.length} chars). Max: $maxPromptLength.',
    AIFailureType.validation,
  );
}
```

---

## Track D: RepoGraph Removal

### D1. Strip `@repograph` comment blocks from 32 files

Remove the `/// @repograph ... /// @end` block (typically 4-7 lines) from each file listed below. Do NOT modify any other code in these files.

```
lib/core/ai/data/ai_provider_client.dart
lib/core/ai/data/secure_credential_store.dart
lib/core/network/dio_client.dart
lib/features/career_path/application/calculate_roadmap_pacing_use_case.dart
lib/features/career_path/application/generate_roadmap_use_case.dart
lib/features/career_path/application/roadmap_notifier.dart
lib/features/career_path/data/local/isar_storage_repository.dart
lib/features/career_path/data/local/models/career_dna_isar.dart
lib/features/career_path/data/local/models/roadmap_isar.dart
lib/features/career_path/data/repositories/ai_coach_repository.dart
lib/features/career_path/data/repositories/tavily_search_provider.dart
lib/features/career_path/domain/entities/career_dna.dart
lib/features/career_path/domain/entities/pacing_preferences.dart
lib/features/career_path/domain/entities/roadmap.dart
lib/features/career_path/domain/services/interview_completion_policy.dart
lib/features/career_path/presentation/interview_controller.dart
lib/features/chat_history/data/models/chat_session_isar.dart
lib/features/chat_history/data/models/path_version_isar.dart
lib/features/chat_history/domain/entities/chat_session.dart
lib/features/chat_history/domain/entities/path_version.dart
lib/features/chat_history/presentation/providers/chat_session_notifier.dart
lib/features/chat_history/presentation/screens/version_archive_screen.dart
lib/features/chat_history/presentation/widgets/chat_sidebar.dart
lib/features/deep_research/presentation/screens/deep_research_screen.dart
lib/features/home/presentation/home_screen.dart
lib/features/job_hunter/data/repositories/job_hunter_repository.dart
lib/features/job_hunter/domain/entities/job_match.dart
lib/features/job_hunter/presentation/providers/job_hunter_notifier.dart
lib/features/job_hunter/presentation/screens/job_hunter_hub_screen.dart
lib/features/job_hunter/presentation/screens/job_swiper_screen.dart
lib/features/job_hunter/presentation/widgets/eligibility_grind_modal.dart
lib/features/settings/data/ai_config_repository.dart
```

### D2. Delete RepoGraph tooling

**Action**: `Remove-Item -Recurse -Force "D:\Projects\CCAI\tool\repograph"`

### D3. Update `AGENTS.md`

**File**: `D:\Projects\CCAI\AGENTS.md`
**Action**: Delete the "RepoGraph Architectural Annotations & Health Policy" section (the block starting with `## RepoGraph Architectural Annotations` and its two bullet points).

### D4. Update or delete hybrid-context-routing skill

**File**: `D:\Projects\CCAI\.agents\skills\hybrid-context-routing\SKILL.md`
**Action**: Remove all references to `repograph query` steps. If the file is entirely about RepoGraph, delete the entire skill directory.

---

## Verification Commands

```bash
# Run after ALL tracks complete:
flutter test                    # Must be 97/97+ passing
flutter analyze                 # Must be 0 issues
dart analyze                    # Must be 0 issues
git diff --stat                 # Review all changes
```

## Expected Final Metrics

| Metric                     | Before | After   |
|----------------------------|--------|---------|
| `flutter analyze` issues   | 60     | **0**   |
| `flutter test` passing     | 97/97  | **97+** |
| `@repograph` files         | 32     | **0**   |
| `debugPrint` in prod code  | 4      | **0**   |
| Stale `@override`          | 24     | **0**   |
| Deprecated API usage       | 2      | **0**   |
