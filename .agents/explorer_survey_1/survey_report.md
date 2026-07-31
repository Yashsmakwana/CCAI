# Comprehensive Codebase Architecture & Infrastructure Survey Report

**Project**: CareerCraft AI (CCAI)  
**Surveyor**: Codebase Architecture & Infra Explorer (`explorer_survey_1`)  
**Date**: 2026-07-31  
**Target Codebase**: `D:\Projects\CCAI\app` & `D:\Projects\CCAI\tool\repograph`  
**Execution Environment**: Windows 11, Flutter 3.44.6, Dart SDK 3.12.2 (stable)

---

## Executive Summary

A comprehensive architectural and infrastructure survey was conducted across the CareerCraft AI repository. The application is structured as an **AI-Native Career Operating System** utilizing **Clean Architecture** combined with a **Feature-First** modular organization. 

Key Health Metrics:
- **Test Suite Pass Rate**: 100% (97/97 tests in `app/test`, 62/62 in `run_logic_tests.ps1`, 20/20 in `tool/repograph/test`).
- **Clean Architecture Compliance**: 0 layer violations detected by RepoGraph AST validation.
- **RepoGraph Health Score**: 58.0/100 (Primary deduction due to 21 orphan components lacking explicit `@repograph` header annotations).
- **Static Analysis Issues**: 60 lints/warnings in `app` (0 errors), 0 issues in `tool/repograph`.

---

## 1. Codebase & System Architecture

### 1.1 Architectural Pattern & Module Breakdown
The project strictly enforces Clean Architecture with 5 horizontal layers and 6 vertical feature domains.

#### Horizontal Layers (`app/lib/core` & `app/lib/features/*/`)
1. **Presentation Layer**: UI Widgets, Screens, State Controllers (`InterviewController`, `LeetShifterText`, `JobSwiperScreen`). Strictly renders state and dispatches user actions; contains 0 direct API or DB calls.
2. **Application Layer**: Use Cases (`GenerateRoadmapUseCase`, `CalculateRoadmapPacingUseCase`) & Riverpod Notifiers (`RoadmapNotifier`, `ChatSessionNotifier`, `JobHunterNotifier`). Coordinates business workflows and state transitions.
3. **Domain Layer**: Pure Dart entities (`CareerDNA`, `Roadmap`, `ChatSession`, `PathVersion`, `JobMatch`), Repository Interfaces (`StorageRepository`, `AICoachRepository`), and Domain Policies (`InterviewCompletionPolicy`, `CycleDetector`). Contains 0 Flutter framework dependencies.
4. **Data Layer**: Local Isar models (`ChatSessionIsar`, `PathVersionIsar`, `RoadmapIsar`), Repository implementations (`IsarStorageRepository`, `AICoachRepository`, `JobHunterRepository`), and LLM Prompts (`interview_prompt.dart`, `roadmap_prompt.dart`).
5. **Core Infrastructure**: Shared cross-cutting modules in `app/lib/core/`:
   - `core/ai`: Multi-provider LLM client (`AIProviderClient`, OpenRouter/Gemini), `SecureCredentialStore` (`flutter_secure_storage`).
   - `core/di`: `GetIt` dependency injection registry (`injection.dart`).
   - `core/env`: Environment variable configuration (`flutter_dotenv`).
   - `core/logger`: App logging (`AppLogger`).
   - `core/network`: HTTP network client (`DioClient`).
   - `core/router`: Declarative router (`app_router.dart` via `go_router`).
   - `core/theme`: Material 3 design system & typography (`app_theme.dart`, `google_fonts`).

#### Vertical Feature Domains (`app/lib/features/`)
- `career_path`: Core interview onboarding, Career DNA extraction, adaptive roadmap generation, and node expansion.
- `chat_history`: Multi-session history, slim sidebar UI, path versioning snapshots, and session context isolation.
- `job_hunter`: Opportunity matching, job swiper interface, and eligibility grind modal.
- `deep_research`: Tavily search integration and intelligence block curation.
- `home`: Central landing hub screen with navigation cards across features.
- `settings`: AI model selection, provider key management, and API parameter configuration.

---

### 1.2 State Management & Dependency Injection

#### State Management: Riverpod
- **Package**: `flutter_riverpod: ^2.6.1` (with `riverpod_annotation` & `riverpod_generator`).
- **Pattern**: Family Providers (`roadmapNotifierFamilyProvider`, `interviewControllerFamilyProvider`) scope state and LLM prompt context strictly per `sessionId`. This guarantees complete context isolation between separate user chat sessions.
- **Immutability**: Freezed / custom copyWith entities ensure predictable unidirectional data flow: `User Action -> Widget -> Riverpod Notifier -> StorageRepository -> State Update -> UI Re-render`.

#### Dependency Injection: GetIt
- **Package**: `get_it: ^9.2.1`.
- **Registry**: `app/lib/core/di/injection.dart` registers singletons and factories for `IsarStorageRepository`, `AIConfigRepository`, `SecureCredentialStore`, `AIProviderClient`, and `DioClient`.
- **Test Override**: Easily mocked in test suites using `getIt.allowReassignment = true` and custom fakes (`FakeStorageRepository`, `FakeAIConfigRepository`).

---

### 1.3 Data Storage & External Dependencies

#### Local Storage: Isar Database
- **Packages**: `isar: ^3.1.0+1`, `isar_flutter_libs: ^3.1.0+1`.
- **Schemas**: `ChatSessionIsar`, `PathVersionIsar`, `RoadmapIsar`, `RoadmapNodeIsar`, `CareerDnaIsar`, `LearningResourceIsar`, `PacingPreferencesIsar`.
- **Strategy**: Offline-first local storage. All session history and roadmap versions persist locally without requiring constant backend synchronization.

#### Third-Party Dependencies (`app/pubspec.yaml`)
```yaml
environment:
  sdk: ^3.10.4

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  flutter_riverpod: ^2.6.1
  go_router: ^17.3.0
  isar: ^3.1.0+1
  isar_flutter_libs: ^3.1.0+1
  supabase_flutter: ^2.16.0
  get_it: ^9.2.1
  logger: ^2.7.0
  flutter_dotenv: ^6.0.1
  dio: ^5.10.0
  riverpod_annotation: any
  path_provider: ^2.1.6
  flutter_secure_storage: ^10.3.1
  shared_preferences: ^2.5.5
  google_fonts: ^8.1.0
  flutter_markdown: ^0.7.5
  url_launcher: ^6.3.1
  flutter_animate: ^4.5.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  build_runner: any
  riverpod_generator: any
  isar_generator: any
  flutter_lints: ^6.0.0
  flutter_launcher_icons: ^0.13.1
```

---

## 2. Test Setup, Automation & CI/CD

### 2.1 Test Directory Structure & Inventory
The codebase features 14 test files in `app/test` and 1 test file in `tool/repograph/test`.

#### `app/test/` Test Inventory (97 Test Cases Total)
1. `features/career_path/ai_reliability_test.dart` — Validates prompt structure, retry strategies, and JSON repair logic.
2. `features/career_path/backlog_stress_test.dart` — Stress tests LLM response parsing, section extraction, and thought tag parsing.
3. `features/career_path/deep_research_test.dart` — Tests `ResearchPolicy`, `EvidenceCurator`, and `ChatSerialization`.
4. `features/career_path/interview_progression_test.dart` — Tests interview completion policy, question limits, and Career DNA validation.
5. `features/career_path/leet_shifter_text_test.dart` — Widget test for visual leet-shifter text micro-animation.
6. `features/career_path/onboarding_screen_test.dart` — Widget test for step wizard navigation and provider key validation.
7. `features/career_path/openrouter_provider_client_test.dart` — Unit tests for AI provider client network calls and error handling.
8. `features/career_path/roadmap_generation_test.dart` — Tests roadmap draft validation and prerequisite cycle detection.
9. `features/career_path/track_a_implementation_test.dart` — Entity unit tests (`RoadmapNode`, `PacingPreferences`, `CycleDetector`).
10. `features/career_path/track_b_implementation_test.dart` — Integration tests for node expansion validation/repair loop and pacing recalculation.
11. `features/chat_history/chat_session_test.dart` — Unit tests for `ChatSession`, `PathVersion`, and `ChatSessionNotifier`.
12. `features/chat_history/m1_adversarial_test.dart` — Adversarial tests for rapid session forking, session state isolation, and memory leak prevention.
13. `helpers/fake_storage_repository.dart` — In-memory fake repository implementation for fast unit testing.
14. `widget_test.dart` — Smoke test verifying main entrypoint and provider redirection.

#### `tool/repograph/test/` Test Inventory (20 Test Cases Total)
- `test/repograph_test.dart` — Complete test coverage for AST scanner, metadata extractor, schema parser, dependency/layer/ownership/hotspot analyzers, and health score synthesis.

---

### 2.2 Test Configuration & Automation Scripts

#### `app/dart_test.yaml` Tagging
```yaml
tags:
  logic:
    description: "Pure business logic, use cases, and repository tests that do not require Flutter UI compilation."
  ui:
    description: "Flutter UI widget and integration tests that require full layout and widget tree rendering."
```

#### Automation Script (`run_logic_tests.ps1`)
Located at root `D:\Projects\CCAI\run_logic_tests.ps1`:
```powershell
$ProjectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location -Path "$ProjectDir/app"
Write-Host "Starting business logic validation suite..." -ForegroundColor Cyan
flutter test --no-test-assets --tags logic
```
- **Execution Result**: 62 business logic tests executed and **100% passed**.

---

### 2.3 Existing CI/CD Pipelines
Currently, no `.github/workflows/` directory exists in the repository. CI/CD automated checks are run via CLI commands and scripts:
1. `powershell -ExecutionPolicy Bypass -File run_logic_tests.ps1`
2. `flutter test` (97/97 passed)
3. `dart analyze` (60 lints in app, 0 in tool/repograph)
4. `dart run tool/repograph/bin/repograph.dart validate --dir app` (Passed cleanly)
5. `dart run tool/repograph/bin/repograph.dart health --dir app` (Score: 58.0/100, 0 layer violations)

---

## 3. RepoGraph Setup & Codebase Health Status

### 3.1 Overview of RepoGraph (`tool/repograph`)
`tool/repograph` is a standalone, lightweight Dart tool package that parses structured YAML `@repograph` comment blocks inside Dart source files into a repository metadata graph.

#### Core CLI Commands
- `validate`: Parses all metadata blocks and verifies AST node declarations.
- `health`: Generates complete JSON health report including density, layer distribution, ownership statistics, dependency stats, hotspots, and suggested improvements.
- `analyze`: Runs full analysis suite (dependency, ownership, layer, invariant, hotspot).
- `impact -n <NodeName>`: Computes blast radius and impact score for a target component.
- `export -f mermaid`: Generates a Mermaid.js diagram of the repository architecture.

---

### 3.2 Codebase Health Verification Results

Command executed: `dart run tool/repograph/bin/repograph.dart health --dir app`

```json
{
  "architecture_summary": {
    "total_nodes": 37,
    "total_edges": 51,
    "graph_density": 0.038,
    "health_score": 58.0
  },
  "layer_distribution": {
    "layer_counts": {
      "presentation": 9,
      "application": 3,
      "domain": 6,
      "data": 8,
      "unassigned": 11
    },
    "layer_violations_count": 0,
    "violations": []
  },
  "ownership_statistics": {
    "total_owned_nodes": 10,
    "orphan_count": 21,
    "ownership_status": "warning"
  },
  "hotspots": {
    "bottleneck_count": 11,
    "top_hotspots": [
      {
        "node_name": "IsarStorageRepository",
        "fan_in": 6, "fan_out": 4, "hotspot_score": 17.2,
        "is_bottleneck": true, "is_single_point_of_failure": true
      },
      {
        "node_name": "AICoachRepository",
        "fan_in": 3, "fan_out": 4, "hotspot_score": 11.71,
        "is_bottleneck": true, "is_single_point_of_failure": true
      },
      {
        "node_name": "JobMatch",
        "fan_in": 5, "fan_out": 1, "hotspot_score": 11.51,
        "is_bottleneck": true, "is_single_point_of_failure": true
      },
      {
        "node_name": "ChatSession",
        "fan_in": 5, "fan_out": 0, "hotspot_score": 10.0,
        "is_bottleneck": true, "is_single_point_of_failure": true
      },
      {
        "node_name": "ChatSessionNotifier",
        "fan_in": 3, "fan_out": 2, "hotspot_score": 9.2,
        "is_bottleneck": true, "is_single_point_of_failure": true
      }
    ]
  }
}
```

#### Health Summary Analysis:
1. **Layer Violations**: **0**. Pure Clean Architecture layer boundaries are maintained.
2. **Health Score**: **58.0 / 100**. The primary driver for score reduction is **21 orphan components** that lack explicit `owns:` / `owned_by:` headers in their `@repograph` comments.
3. **Primary Architectural Hotspots**: `IsarStorageRepository` and `AICoachRepository` act as high-fan-in central hubs connecting application controllers to data models.

---

## 4. Key Findings & Recommendations

1. **RepoGraph Metadata Header Completion**:
   - To achieve a **100/100** RepoGraph health score (as mandated in `AGENTS.md`), the 21 orphan components need explicit `@repograph` headers specifying `owns:` and `depends_on:` properties.
2. **Static Analysis Cleanup**:
   - 3 non-overriding `@override` annotations in `IsarStorageRepository` should be removed.
   - Deprecated Flutter `Radio` properties (`groupValue`, `onChanged`) in `interview_screen.dart` should be updated to `RadioGroup`.
   - Test annotations in test files should be placed after `library;` directives.
3. **CI/CD Pipeline Formalization**:
   - A GitHub Actions workflow (`.github/workflows/ci.yml`) should be created to automate `dart analyze`, `flutter test`, `run_logic_tests.ps1`, `repograph validate`, and `repograph health` on every push/PR.

---
