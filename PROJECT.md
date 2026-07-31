# Project: CCAI (CareerCraft AI)

## Architecture
Clean Architecture with Feature-First organization across 6 core domains (`career_path`, `chat_history`, `deep_research`, `home`, `job_hunter`, `settings`).
- **Presentation**: Riverpod 2.6.1 (`flutter_riverpod`), GoRouter 17.3.0, GoogleFonts, custom glassmorphism components.
- **Application / State**: Riverpod family providers (`roadmapNotifierFamilyProvider`, `interviewControllerFamilyProvider`) for per-session context isolation.
- **Domain**: Pure Dart entities, value objects, repository interfaces.
- **Data**: Isar 3.1.0 local storage, FlutterSecureStorage, Dio client, OpenRouter & Tavily API integrations.
- **Core**: Theme, Router, Network Dio Client, AI client setup, RepoGraph annotations.

## Feature Inventory
| # | Feature | Description | Milestone | Source |
|---|---------|-------------|-----------|--------|
| 1 | Static Analysis & Lint Cleanliness | Eliminate 60 lints/warnings in `app/lib` (invalid `@override`, deprecated widgets, annotation placement) | M1 | Survey |
| 2 | Async & State Safety | Resolve unmounted `BuildContext`/`ref` calls in `change_pace_dialog.dart` and `interview_screen.dart` | M1 | Survey |
| 3 | Completer & Future Leak Fix | Fix unhandled `Completer<void>().future` memory leak in `onboarding_screen.dart` | M1 | Survey |
| 4 | Session Data Race Protection | Fix instance variable `sessionId` mutation race condition in `interview_controller.dart` | M1 | Survey |
| 5 | Swiper Widget State Sync | Fix `Dismissible` element tree unmount vs state array index drift in `job_swiper_screen.dart` | M1 | Survey |
| 6 | LLM JSON Parser Optimization | Replace $O(N^2)$ substring jsonDecode loop with single-pass regex/parser in `llm_response_parser.dart` | M1 | Survey |
| 7 | Real Deep Research Integration | Connect `DeepResearchScreen` to `TavilySearchProvider` & `AIProviderClient`, replacing 2s mock timer | M1 | Survey |
| 8 | RepoGraph 100/100 Health Score | Add `@repograph` headers with `depends_on:` & `owns:` to 21 orphan components in `app/lib` | M1 | Survey |
| 9 | Web & Platform Safe Tavily Provider | Guard `Platform.environment` with `kIsWeb`, retrieve keys safely, eliminate duplicate body headers | M2 | Survey |
| 10| Dio Timeout Hardening | Increase receive/connect timeouts from 10s to 30s in `DioClient` for high-effort LLM requests | M2 | Survey |
| 11| LLM Prompt Injection Protection | Escape unescaped user string inputs in `AICoachRepository` prompt templates | M2 | Survey |
| 12| Unsafe Markdown Sanitization | Sanitize HTML/script payloads in `MarkdownBody` on `NodeDetailsScreen` | M2 | Survey |
| 13| Encrypted Token Storage | Enforce `SecureCredentialStore` / `FlutterSecureStorage` for API keys and credentials | M2 | Survey |
| 14| Dynamic Data Parser Resilience | Harden JSON parsers and API clients to fail gracefully on malformed response payloads | M2 | Survey |
| 15| Typography Unification | Standardize font style using `GoogleFonts.jetBrainsMono` across all Job Hunter screens | M3 | Survey |
| 16| Glassmorphic UI Polish | Add backdrop blur, semi-transparent borders, and modern card styling across dashboard & modals | M3 | Survey |
| 17| Micro-Animations & Motion | Implement smooth card swipe physics, tab transitions, and animated state changes | M3 | Survey |
| 18| Shimmer Loaders & State Feedback | Replace raw `CircularProgressIndicator` with shimmer skeletons; add rich empty/error state UI with retries | M3 | Survey |
| 19| Dynamic Job Hunter Profile | Bind candidate profile degree & skills in `JobHunterHubScreen` to Isar storage repository | M3 | Survey |
| 20| E2E Test Suite Creation | Create opaque-box E2E test suite covering Tiers 1-4 (minimum 11x N test cases) and publish `TEST_READY.md` | M4 (E2E) | Survey |
| 21| CI/CD Pipeline Configuration | Build `.github/workflows/ci.yml` running analysis, test suites, and repograph health validation | M4 | Survey |
| 22| 0-Warning Build & 100% Test Pass | Ensure `flutter test`, `flutter analyze`, `dart test`, `dart analyze`, and `repograph` pass with zero errors | M4 | Survey |

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| M1 | Systematic Debugging & Health Verification | Resolve runtime exceptions, memory leaks, state race conditions, parser bottleneck, deep research connection, and RepoGraph 100/100 headers | None | PLANNED |
| M2 | Comprehensive Security Hardening | Web-safe Tavily provider, 30s Dio timeouts, LLM prompt escaping, Markdown sanitization, encrypted credential storage, resilience | M1 | PLANNED |
| M3 | Production-Grade UI/UX Refinement | JetBrainsMono typography, glassmorphism, micro-animations, shimmer loaders, interactive error states, dynamic profile binding | M1, M2 | PLANNED |
| M4 | Automated Verification & CI/CD Validation | GitHub Actions workflow, E2E test suite pass, 0 lints/warnings across analyze tools, 100% test pass rate, forensic audit | M1, M2, M3 | PLANNED |

## Interface Contracts
### `TavilySearchProvider` ↔ `AIProviderClient`
- `Future<TavilySearchResult> search(String query)`: Returns validated search results; handles web platform fallback safely.
### `IsarStorageRepository` ↔ `JobHunterHubScreen`
- `Future<UserProfile> getUserProfile()`: Returns stored candidate credentials and degree info dynamically.
### `AICoachRepository` ↔ `LLMResponseParser`
- `Future<Map<String, dynamic>> generateStructuredResponse(String prompt)`: Parses LLM responses in linear time with sanitized input prompts.

## Code Layout
- `app/lib/core/`: Application-wide utilities, network clients, secure storage, and router.
- `app/lib/features/career_path/`: Roadmaps, interview simulator, AI coach, node details.
- `app/lib/features/chat_history/`: Chat session persistence and display.
- `app/lib/features/deep_research/`: Deep research synthesis and Tavily search integration.
- `app/lib/features/home/`: Main dashboard, stats, and navigation.
- `app/lib/features/job_hunter/`: Job swiper, job hub, eligibility grind modal.
- `app/lib/features/settings/`: API key configuration, provider settings.
- `tool/repograph/`: RepoGraph static analysis tool and architectural validator.
- `.github/workflows/`: CI/CD automation pipelines.
