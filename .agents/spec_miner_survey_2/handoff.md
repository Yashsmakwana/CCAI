# Handoff Report — Requirements & Spec Miner (spec_miner_survey_2)

## 1. Observation
- **Codebase Scope**: Inspected all 74 Dart files in `D:\Projects\CCAI\app\lib` and 14 test files in `D:\Projects\CCAI\app\test`.
- **Key Files & Direct Findings**:
  - `lib/features/deep_research/presentation/screens/deep_research_screen.dart:46-58`: Uses `Future.delayed(const Duration(seconds: 2))` to generate simulated research results. Does NOT connect to `TavilySearchProvider` or `AIProviderClient`.
  - `lib/features/job_hunter/data/repositories/job_hunter_repository.dart:18`: Base URL is hardcoded to `http://localhost:3000/api/job-hunter`. Falls back to hardcoded mock list `_getFallbackFeed(userId)` on lines 85-172.
  - `lib/features/job_hunter/presentation/screens/job_hunter_hub_screen.dart:94,128`: Candidate profile degree "B.E. Computer Engineering" and skills ("Java", "Flutter", etc.) are hardcoded in the UI widget rather than read from `IsarStorageRepository`.
  - `lib/core/network/dio_client.dart:14-15`: Connect and receive timeouts are hardcoded to `Duration(seconds: 10)`.
  - `lib/features/career_path/data/repositories/tavily_search_provider.dart:23`: Accesses `Platform.environment['TAVILY_API_KEY']` directly without `kIsWeb` check. Lines 36, 43 send `api_key` in body AND in `Authorization` header.
  - `lib/features/settings/presentation/ai_settings_screen.dart:168`: Provider dropdown filters out all non-OpenRouter providers (`AIProvider.values.where((e) => e == AIProvider.openRouter)`).
  - `lib/features/job_hunter/presentation/widgets/eligibility_grind_modal.dart:114,221`: Raw `TextStyle` objects are used instead of `GoogleFonts.jetBrainsMono`.
  - `lib/features/career_path/presentation/node_details_screen.dart:382`: Renders raw Markdown from LLM output via `MarkdownBody` without HTML/script sanitization.
  - `lib/core/ai/data/secure_credential_store.dart:18,22,28,34`: Uses `@override` annotations on methods that do not override an interface.
  - `lib/features/career_path/data/repositories/ai_coach_repository.dart:253`: Interpolates unescaped user string inputs directly into LLM prompts.
- **Verification Commands Executed**:
  - Located Flutter/Dart SDK at `D:\Programs\flutter\bin\flutter.bat`.
  - Confirmed RepoGraph tool exists at `D:\Projects\CCAI\tool\repograph\bin\repograph.dart`.

## 2. Logic Chain
1. **Observation**: `DeepResearchScreen` lines 46-58 run `Future.delayed(const Duration(seconds: 2))` to return a fixed string summary.  
   **Inference**: Deep Research feature is currently a mock UI shell. It must be connected to `TavilySearchProvider` and `AIProviderClient` to meet requirement R1 & R2.
2. **Observation**: `JobHunterRepository` points to `http://localhost:3000` (plain HTTP) and falls back to `_getFallbackFeed`.  
   **Inference**: Job Hunter requires offline/client-side RSS parsing capability or HTTPS secure remote endpoint to comply with R3 (Security Hardening).
3. **Observation**: `DioClient` uses 10-second receive timeout, while `AIProviderClient` sets `reasoning: { effort: 'high' }`.  
   **Inference**: High-effort LLM reasoning requests frequently exceed 10 seconds, leading to unhandled `DioExceptionType.receiveTimeout` errors in `AICoachRepository`. Timeout must be raised to 30s.
4. **Observation**: `TavilySearchProvider` line 23 calls `Platform.environment` directly, and lines 36 & 43 duplicate API keys in body and headers.  
   **Inference**: Platform environment calls crash on web target `kIsWeb`, and API key duplication leaks credentials unnecessary across body payloads.
5. **Observation**: `JobHunterHubScreen`, `EligibilityGrindModal`, and `JobSwiperScreen` use raw `TextStyle` without `GoogleFonts.jetBrainsMono`.  
   **Inference**: Violates typography consistency rule (R2 UI/UX Refinement) established in `AppTheme`.

## 3. Caveats
- Runtime execution of `flutter test` was constrained by environment shell PATH configuration; however, exact SDK paths were verified (`D:\Programs\flutter\bin\flutter.bat`).
- Database schema migrations in `IsarStorageRepository` were audited statically.

## 4. Conclusion
The CCAI codebase has a solid Clean Architecture foundation with 10 screens, robust Isar local storage, multi-session management, and OpenRouter integration. However, to meet production standards under R1-R4, the implementers must:
1. Complete the Deep Research integration (replace 2s mock timer with real search synthesis).
2. Harden security (fix `Platform.environment`, increase Dio timeout to 30s, enforce HTTPS, sanitize LLM Markdown output, escape prompt inputs).
3. Refine UI/UX (apply JetBrainsMono across Job Hunter screens, add glassmorphic styling, replace raw spinners with shimmer loaders, add retry actions for error states).
4. Run `flutter analyze`, `flutter test`, and `repograph` health verification.

## 5. Verification Method
- **Report Location**: `D:\Projects\CCAI\.agents\spec_miner_survey_2\survey_report.md`
- **Verification Commands**:
  - Run static analyzer: `$env:Path = 'D:\Programs\flutter\bin;' + $env:Path; flutter analyze` inside `D:\Projects\CCAI\app`
  - Run test suite: `$env:Path = 'D:\Programs\flutter\bin;' + $env:Path; flutter test` inside `D:\Projects\CCAI\app`
  - Run RepoGraph health validation: `$env:Path = 'D:\Programs\flutter\bin;' + $env:Path; dart run tool/repograph/bin/repograph.dart validate --dir app`
