# CCAI Codebase Audit & Specification Survey Report

**Audit Target Directory**: `D:\Projects\CCAI\app`  
**Auditor Role**: Requirements & Spec Miner (`spec_miner_survey_2`)  
**Evaluation Standard**: R1, R2, R3, R4 in `D:\Projects\CCAI\.agents\ORIGINAL_REQUEST.md` & `AGENTS.md`  
**Date**: 2026-07-31  

---

## 1. Executive Summary & Audit Scope

A comprehensive static analysis and architecture investigation was conducted across `D:\Projects\CCAI\app`. The application is built using Flutter/Dart following Clean Architecture (Domain, Data, Presentation layers) with Riverpod for state management, Isar for local persistence, and GetIt for dependency injection.

This survey maps all existing features, security boundaries, data parsers, network interfaces, and UI/UX state coverage against the four core project requirements (R1 Debugging & Stability, R2 UI/UX Refinement, R3 Security Hardening, R4 CI/CD Verification).

---

## 2. Feature, Screen, Widget & API Service Inventory

### 2.1 Implemented vs. Missing/Incomplete Screens
| Screen Name | File Path | Functional Purpose | Implementation Status | Coverage Gaps / Missing Items |
|---|---|---|---|---|
| `HomeScreen` | `lib/features/home/presentation/home_screen.dart` | Landing hub & multi-agent command center | **Implemented** | Features 3 agent cards. Lacks real-time agent status indicators from background services. |
| `OnboardingScreen` | `lib/features/career_path/presentation/onboarding_screen.dart` | 3-step setup wizard (Provider, Model ID, API Key) | **Implemented** | Features typewriter splash intro/outro. Hardcodes default model fallback (`llama-3-8b-instruct`). |
| `AiSettingsScreen` | `lib/features/settings/presentation/ai_settings_screen.dart` | AI provider configuration & credential entry | **Implemented (Partial)** | Dropdown restricts provider selection to OpenRouter only (`AIProvider.values.where((e) => e == AIProvider.openRouter)`). Direct OpenAI/Anthropic/Gemini disabled. |
| `InterviewScreen` | `lib/features/career_path/presentation/interview_screen.dart` | Career Strategist interactive chat interview | **Implemented** | Features collapsible thinking process (`<thought>`), research policy selector, and critical details form. |
| `CareerPathScreen` | `lib/features/career_path/presentation/career_path_screen.dart` | Personalized career roadmap tree viewer | **Implemented** | Renders stage nodes, pacing schedules, locked prerequisite bottom sheets, and version archive link. |
| `NodeDetailsScreen` | `lib/features/career_path/presentation/node_details_screen.dart` | Module deep-dive with tasks & resources | **Implemented** | Automatic node expansion, task/milestone checklists, resource search chips, and Markdown deep-dive rendering. |
| `JobHunterHubScreen` | `lib/features/job_hunter/presentation/screens/job_hunter_hub_screen.dart` | Autonomous RSS Job Hunter dashboard | **Implemented (Partial)** | Candidate DNA (2026 Batch, B.E. Computer Eng, static skills) is hardcoded rather than loaded from Isar store. |
| `JobSwiperScreen` | `lib/features/job_hunter/presentation/screens/job_swiper_screen.dart` | Tinder-style job card swipe deck | **Implemented** | Swipe gestures (Dislike / What to Grind / Apply), match score calculation, and eligibility indicators. |
| `EligibilityGrindModal` | `lib/features/job_hunter/presentation/widgets/eligibility_grind_modal.dart` | Candidate skill evaluation & grind checklist | **Implemented** | Displays matched vs missing skills, prep notes, and `url_launcher` CTA for official portals. |
| `DeepResearchScreen` | `lib/features/deep_research/presentation/screens/deep_research_screen.dart` | Automated multi-source research agent | **Simulated / Incomplete** | Uses a 2-second `Future.delayed` mock search synthesis (`_runResearch`). NOT connected to `TavilySearchProvider` or `AIProviderClient`. |
| `VersionArchiveScreen` | `lib/features/chat_history/presentation/screens/version_archive_screen.dart` | Session & roadmap version history timeline | **Implemented** | Renders timeline of past roadmap iterations across single or global sessions. |

### 2.2 Core Infrastructure & Repositories
| Component / Service | File Path | Layer / Role | Status | Key Findings / Gaps |
|---|---|---|---|---|
| `AIProviderClient` | `lib/core/ai/data/ai_provider_client.dart` | Data Client | **Implemented** | Integrates OpenRouter Chat Completions (`https://openrouter.ai/api/v1/chat/completions`) with reasoning effort support and retry-after parsing. |
| `SecureCredentialStore` | `lib/core/ai/data/secure_credential_store.dart` | Security Repository | **Implemented** | Wraps `flutter_secure_storage`. Contains redundant `@override` annotations without abstract interface. |
| `TavilySearchProvider` | `lib/features/career_path/data/repositories/tavily_search_provider.dart` | External Search Client | **Implemented** | Calls `https://api.tavily.com/search`. Reads `Platform.environment['TAVILY_API_KEY']` directly without web platform safety checks. |
| `IsarStorageRepository` | `lib/features/career_path/data/local/isar_storage_repository.dart` | Storage Repository | **Implemented** | Handles multi-session data, ChatSession, PathVersion, Roadmap, CareerDNA, and PacingPreferences persistence. |
| `AICoachRepository` | `lib/features/career_path/data/repositories/ai_coach_repository.dart` | Application Repository | **Implemented** | Drives interview state evaluation, roadmap skeleton generation with self-repair loops, and node expansion. |
| `JobHunterRepository` | `lib/features/job_hunter/data/repositories/job_hunter_repository.dart` | Data Repository | **Incomplete Backend** | Targets unhosted endpoint `http://localhost:3000/api/job-hunter`. Always falls back to hardcoded mock feed `_getFallbackFeed`. |
| `DioClient` | `lib/core/network/dio_client.dart` | Core Network | **Implemented** | Hardcodes 10-second connect/receive timeouts, which is insufficient for multi-turn LLM reasoning requests. |

---

## 3. Security Audit Findings & Targets (R3 Analysis)

### 3.1 Sensitive Token & Credential Storage
1. **Direct Environment Access Vulnerability**:
   - `TavilySearchProvider` (`lib/features/career_path/data/repositories/tavily_search_provider.dart:23`): Reads `Platform.environment['TAVILY_API_KEY']` directly. In Flutter Web (`kIsWeb`), accessing `Platform.environment` throws an `UnsupportedError`.
2. **Credential Redundancy & Authorization Header Exposure**:
   - `TavilySearchProvider` (`lib/features/career_path/data/repositories/tavily_search_provider.dart:36,43`): Passes `api_key` in the JSON body AND as `Authorization: Bearer <key>` in headers simultaneously.
3. **Class Inheritance Anomaly**:
   - `SecureCredentialStore` (`lib/core/ai/data/secure_credential_store.dart:18,22,28,34`): Implements `@override` on non-overridden methods, indicating missing abstract interface definition in the domain layer.

### 3.2 Dynamic Data Parsers & JSON Sanitization
1. **Markdown Injection Risk**:
   - `NodeDetailsScreen` (`lib/features/career_path/presentation/node_details_screen.dart:382`): Renders LLM-generated markdown directly via `MarkdownBody` without stripping unescaped HTML, scripts, or malicious links.
2. **Unsanitized Schema Migration**:
   - `RoadmapSchemaMigrator` (`lib/features/career_path/data/utils/roadmap_schema_migrator.dart`): Migrates raw JSON response dictionaries without string sanitization, potentially allowing control characters or corrupted values to persist into Isar storage.
3. **Unchecked JSON Parsing in Serialization**:
   - `ChatSerialization` (`lib/features/career_path/data/local/isar_storage_repository.dart:259`): Uses pipe-splitting fallback (`msg.split('|')`) when JSON parsing fails, which can break if user chat messages contain `|` characters.

### 3.3 Input Validation & Prompt Injection Exposure
1. **Prompt Interpolation Exposure**:
   - `AICoachRepository.expandNodeDetail` (`lib/features/career_path/data/repositories/ai_coach_repository.dart:253`): Interpolates raw `node.title`, `dna.targetRole`, and `dna.backgroundSkills` into LLM user prompts without escaping prompt injection delimiters.
2. **Missing Input Length & Sanitization**:
   - User input text fields in `InterviewScreen` (`_messageController`), `OnboardingScreen` (`_modelController`, `_apiKeyController`), and `DeepResearchScreen` (`_queryController`) do not enforce max length constraints or sanitize control characters before state processing.

### 3.4 API Endpoints & Network Security
1. **Plain HTTP Insecure Communication**:
   - `JobHunterRepository` (`lib/features/job_hunter/data/repositories/job_hunter_repository.dart:18`): Uses cleartext `http://localhost:3000/api/job-hunter` for remote job feed requests, violating production HTTPS transport security rules.
2. **Insufficient Network Timeout**:
   - `DioClient` (`lib/core/network/dio_client.dart:14-15`): Configured with a 10-second receive timeout (`Duration(seconds: 10)`). Complex LLM generation with high reasoning effort (`effort: 'high'` in `AIProviderClient`) often exceeds 10 seconds, causing transient network exceptions.

---

## 4. UI/UX Gaps & State Handling Audit (R2 Analysis)

### 4.1 Typography Consistency
- `AppTheme` (`lib/core/theme/app_theme.dart`) sets `GoogleFonts.jetBrainsMonoTextTheme()` as the master font.
- **Violation**: `JobHunterHubScreen` (`lib/features/job_hunter/presentation/screens/job_hunter_hub_screen.dart:111,130,192`), `EligibilityGrindModal` (`lib/features/job_hunter/presentation/widgets/eligibility_grind_modal.dart:114,221`), and `JobSwiperScreen` (`lib/features/job_hunter/presentation/screens/job_swiper_screen.dart:151,198`) use default `TextStyle()` instances that bypass `GoogleFonts.jetBrainsMono`, causing typographic inconsistency across the Job Hunter module.

### 4.2 Visual Styling & Glassmorphism
- **Absence of Glassmorphism**: Cards and containers across `HomeScreen`, `JobHunterHubScreen`, `DeepResearchScreen`, and `InterviewScreen` use solid background colors (`Color(0xFF111827)` or `surfaceContainerHighest`). None utilize `BackdropFilter` or translucent frosted-glass styling (`ImageFilter.blur`).
- **Route Transitions**: Navigation in `app_router.dart` uses standard default `GoRoute` page transitions without custom hero animations, fade-throughs, or smooth slide transitions.

### 4.3 Interactive State Coverage Audit
| Screen / Feature | Loading State | Error State | Empty State | Success State |
|---|---|---|---|---|
| `HomeScreen` | N/A | None | None | Feature cards with entrance animation |
| `InterviewScreen` | `LeetShifterText` ("thinking...") | Red banner text box | Plain text greeting | Smooth message list with auto-scroll |
| `CareerPathScreen` | Plain `CircularProgressIndicator` | Red text box | Plain text ("Your personalized path...") | Full roadmap tree layout |
| `NodeDetailsScreen` | Plain `CircularProgressIndicator` | Red text box | "Node not found" plain text | Accordion deep-dive & checklists |
| `JobHunterHubScreen` | Inline progress indicator | None | None | Profile & launcher cards |
| `JobSwiperScreen` | Plain `CircularProgressIndicator` | None | "All caught up!" with action button | Swipeable card deck |
| `DeepResearchScreen` | Small button spinner | None | Plain icon & text overview | Research report cards |
| `VersionArchiveScreen` | Plain `CircularProgressIndicator` | None | "No versions yet" plain text | Expandable session timeline |

**Gaps Identified**:
1. **Loading**: `CareerPathScreen`, `NodeDetailsScreen`, `JobSwiperScreen`, and `VersionArchiveScreen` rely on raw default `CircularProgressIndicator` spinners without custom branded skeleton loaders or shimmer placeholders.
2. **Error**: Error states present plain red text banners (`Colors.redAccent`) without retry action buttons, diagnostic details, or recovery options.
3. **Empty**: Empty states in `CareerPathScreen` and `VersionArchiveScreen` lack visual illustrations, glassmorphic cards, or interactive onboarding CTAs.

### 4.4 Fallback & Placeholder Component Audit
- `StartupFailureApp` (`lib/main.dart:38-56`): Renders a raw default Material text widget if local storage initialization fails.
- `JobHunterRepository` (`lib/features/job_hunter/data/repositories/job_hunter_repository.dart:85-172`): Returns static hardcoded fallback job matches (`match-fresher-1`, `match-fresher-2`, `match-fresher-3`) when local node server is unreachable.
- `DeepResearchScreen` (`lib/features/deep_research/presentation/screens/deep_research_screen.dart:46-58`): Uses a static 2-second `Future.delayed` timer to generate simulated research results.

---

## 5. Verification & Operational Readiness (R1 & R4)

### 5.1 Codebase Analysis & Test Suite Metrics
- Total Dart files in `lib/`: 74 files (including generated `.g.dart` schema files).
- Test Coverage files in `test/`: 14 test files covering AI reliability, backlog stress, deep research, interview progression, leet shifter text, onboarding, OpenRouter provider, roadmap generation, Track A/B, and chat history.
- Flutter Analyzer & Dart Test SDK location: `D:\Programs\flutter\bin\flutter.bat`.

### 5.2 Architecture & RepoGraph Compliance
- Project uses `@repograph` annotations across widgets, repositories, and controllers.
- Health validation tool location: `tool/repograph/bin/repograph.dart`.
- Policy Requirement (from `AGENTS.md`): Must execute `dart run tool/repograph/bin/repograph.dart validate --dir app` and `dart run tool/repograph/bin/repograph.dart health --dir app` to verify zero layer violations.

---

## 6. Summary of Action Items for Implementation Phase

1. **R1 Stability & Debugging**:
   - Increase `DioClient` receive timeout from 10s to 30s to prevent premature LLM timeouts.
   - Fix `SecureCredentialStore` method annotations.
   - Refactor `DeepResearchScreen` to connect to real `TavilySearchProvider` and `AIProviderClient` instead of mock delay.
2. **R2 UI/UX Refinement**:
   - Standardize all text styles across `JobHunterHubScreen`, `EligibilityGrindModal`, and `JobSwiperScreen` to use `GoogleFonts.jetBrainsMono`.
   - Implement frosted-glass containers (`BackdropFilter`) for dashboard cards and modal sheets.
   - Replace raw `CircularProgressIndicator` spinners with custom shimmer loading skeletons.
   - Add visual empty states and actionable error retry buttons across all screens.
3. **R3 Security Hardening**:
   - Add platform check (`kIsWeb`) before accessing `Platform.environment` in `TavilySearchProvider`.
   - Remove redundant `api_key` in request body for Tavily POST calls.
   - Enforce HTTPS URL for `JobHunterRepository`.
   - Add input length constraints and prompt escaping in `AICoachRepository`.
   - Sanitize LLM Markdown content in `NodeDetailsScreen`.
4. **R4 Automated Verification**:
   - Execute `flutter analyze`, `flutter test`, and `repograph` health validation.
