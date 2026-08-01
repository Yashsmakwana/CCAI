# Codebase Survey & Technical Analysis: Skill Builder Integration

**Date**: 2026-08-01  
**Target Repository**: `D:\Projects\CCAI\app`  
**Explorer Agent**: Codebase Explorer (`teamwork_preview_explorer_survey_1`)  

---

## Executive Summary

This report presents a thorough survey of the existing CareerCraft AI (CCAI) Flutter codebase in `D:\Projects\CCAI\app` to prepare for the implementation of the **Skill Builder Agent**. The codebase exhibits a high-quality, production-ready architecture adhering to clean domain-driven layering (Domain, Data, Application, Presentation), GetIt + Riverpod state management, Isar local NoSQL persistence, and a dark/light design system powered by `GoogleFonts.jetBrainsMono`.

Current status:
- `flutter analyze`: **0 issues**
- `flutter test`: **97/97 tests passed**

---

## 1. Context & Architecture Requirements

### 1.1 Original Request & Spec Sheet Objectives
- **Feature**: Build a production-grade **Skill Builder Agent** in CCAI.
- **Key Functionality**:
  1. Personalized DAG-based (Directed Acyclic Graph) skill roadmaps with explicit prerequisite relationships (`isUnlocked`, `prerequisiteIds`).
  2. Context-aware handoff from Career Path (inheriting Career DNA, target role, skill gaps, pacing).
  3. Streamlined 4-field Clarification Wizard (role/focus, weekly hours, experience level, real-time web search toggle).
  4. Real-time web search grounding via `TavilySearchProvider` for live documentation and GitHub tutorials.
  5. Interactive Skill Grind / Quiz modal before node completion.
  6. Isar NoSQL local storage persistence for multi-session support (`SkillSessionIsar`, `SkillRoadmapIsar`).
  7. Integration points on `HomeScreen`, `ChatSidebar`, `CareerPathScreen`, and `app_router.dart`.

---

## 2. Codebase Directory Structure & Layering Matrix

The `D:\Projects\CCAI\app` project follows strict domain-driven layer separation:

```
app/
├── lib/
│   ├── main.dart                          # App entrypoint & ProviderScope initialization
│   ├── core/
│   │   ├── ai/                            # AI core (AIProviderClient, SecureCredentialStore, AIModelConfig)
│   │   ├── di/                            # GetIt setup (injection.dart) & Riverpod DI providers
│   │   ├── env/                           # EnvConfig (dotenv loader)
│   │   ├── logger/                        # AppLogger instance wrapper
│   │   ├── network/                       # Dio client factory
│   │   ├── router/                        # GoRouter definitions (app_router.dart)
│   │   └── theme/                         # AppTheme & CcaiThemeExtension design tokens
│   └── features/
│       ├── career_path/                   # Career Strategist feature (entities, models, use cases, UI)
│       ├── chat_history/                  # Multi-session tracking & ChatSidebar widget
│       ├── deep_research/                 # Deep Research Agent screen
│       ├── home/                          # Home hub & AGENTS DASHBOARD cards
│       ├── job_hunter/                    # Job Hunter feature hub & provider
│       └── settings/                      # AI provider config & API key management
└── test/
    ├── e2e/                               # End-to-end integration tests
    ├── features/                          # Feature unit & widget tests
    └── helpers/                           # In-memory test doubles (FakeStorageRepository, FakeAIProviderClient)
```

### Layer Rules Observed:
- **Domain Layer (`domain/`)**: Pure Dart code. Defines immutable entities (`CareerDNA`, `Roadmap`, `RoadmapNode`, `ResearchPolicy`), value objects, cycle detectors, and repository contracts. No Flutter dependencies.
- **Data Layer (`data/`)**: Implements persistence & external calls. Contains Isar `@collection` schemas (`roadmap_isar.dart`, `chat_session_isar.dart`), repository implementations (`IsarStorageRepository`, `AICoachRepository`), prompt builders, parsers, and `TavilySearchProvider`.
- **Application Layer (`application/`)**: Houses atomic Use Cases (`GenerateRoadmapUseCase`, `CalculateRoadmapPacingUseCase`) and state orchestrators.
- **Presentation Layer (`presentation/`)**: Riverpod `StateNotifier`s, screens, dialogs, custom widgets. Consumes `AppTheme` design tokens.

---

## 3. Dependency Inventory (`pubspec.yaml`)

| Package Category | Package Name | Version | Role in Architecture |
|---|---|---|---|
| **Core Framework** | `flutter` | `^3.10.4` | Flutter SDK framework |
| **State Management** | `flutter_riverpod` | `^2.6.1` | Immutable reactive state propagation |
| **State Management** | `riverpod_annotation` | `any` | Code generation annotations |
| **Navigation** | `go_router` | `^17.3.0` | Declarative routing & deep links |
| **Database / Persistence** | `isar`, `isar_flutter_libs` | `^3.1.0+1` | Fast local NoSQL database |
| **Dependency Injection** | `get_it` | `^9.2.1` | Service locator for singletons |
| **HTTP Client** | `dio` | `^5.10.0` | Network requests for AI Provider & Tavily Search |
| **Secure Storage** | `flutter_secure_storage` | `^10.3.1` | Secure storage for API keys |
| **Key-Value Storage** | `shared_preferences` | `^2.5.5` | Fast sync settings storage |
| **Typography** | `google_fonts` | `^8.1.0` | Monospace typography (`GoogleFonts.jetBrainsMono`) |
| **UI Animations** | `flutter_animate` | `^4.5.0` | Micro-interactions and screen transitions |
| **Markdown** | `flutter_markdown` | `^0.7.5` | Rendering AI markdown responses |
| **URL Handler** | `url_launcher` | `^6.3.1` | Opening external web resource links |
| **Logging** | `logger` | `^2.7.0` | Structured debug logging |
| **Dev Tools** | `build_runner`, `isar_generator`, `riverpod_generator` | `any` | Code generator tools |

### Key Dependency Analysis:
1. **Freezed is NOT present**: All domain entities are hand-written Dart classes using custom `copyWith`, `operator ==`, and `hashCode`.
2. **Graph Visualization Packages**: No external graph visualizer package (e.g. `graphview`) is present in `pubspec.yaml`. Graph node rendering is implemented as custom responsive vertical/horizontal node trees with Flutter flex layout and custom connectors.

---

## 4. Isar Database & Storage Conventions

- **Initialization**: `Isar.open([...], directory: dir.path)` in `lib/core/di/injection.dart`.
- **Primary Key Strategy**: Isar uses 64-bit integer `Id`. `IsarStorageRepository` converts String IDs (`sessionId`, `roadmapId`) into 64-bit integer IDs via a deterministic 64-bit FNV-1a hash function (`_fastHash(String value)`).
- **Multi-Session Schema**: `ChatSessionIsar` stores session metadata indexed by unique `sessionId`.
- **New Schemas Needed for Skill Builder**:
  1. `SkillSessionIsar` (or extending `ChatSessionIsar` with `feature: 'skill_builder'`).
  2. `SkillRoadmapIsar` to store serialized DAG node states, prerequisite links, completion status, and Tavily resources.

---

## 5. Riverpod Provider Conventions

- Singletons registered in `GetIt` (`setupInjection()`) are exposed to Riverpod via simple `Provider`:
  ```dart
  final storageRepositoryProvider = Provider<IsarStorageRepository>((ref) => getIt<IsarStorageRepository>());
  final aiProviderClientProvider = Provider<AIProviderClient>((ref) => getIt<AIProviderClient>());
  ```
- Screen state managed by `StateNotifier<T>` with immutable state classes containing `copyWith` methods:
  ```dart
  class SkillRoadmapState { ... }
  class SkillRoadmapNotifier extends StateNotifier<SkillRoadmapState> { ... }
  ```
- Widgets select fine-grained fields to avoid unnecessary rebuilds:
  ```dart
  final isLoading = ref.watch(skillRoadmapNotifierProvider.select((s) => s.isLoading));
  ```

---

## 6. UI Theme & Navigation Integration Points

- **Theme Engine**: `AppTheme` in `lib/core/theme/app_theme.dart` provides Light & Dark ThemeData with `GoogleFonts.jetBrainsMonoTextTheme()`.
- **Convenience Extension**: `CcaiThemeExtension` on `ThemeData` exposes:
  - `theme.accent` (Emerald Green `#22C55E` / `#16A34A`)
  - `theme.fgMuted` (`#9CA3AF` / `#6B7280`)
  - `theme.fgSubtle` (`#6B7280` / `#9CA3AF`)
  - `theme.fgFaint` (`#374151` / `#D1D5DB`)
  - `theme.bubbleUserBg`, `theme.bubbleUserFg`
- **HomeScreen Integration**:
  - Location: `lib/features/home/presentation/home_screen.dart`
  - Action: Add a new `_FeatureCard` entry for **Skill Builder Agent** (Teal/Amber accent color, `Icons.account_tree_rounded` or `Icons.hub_rounded`).
- **ChatSidebar Integration**:
  - Location: `lib/features/chat_history/presentation/widgets/chat_sidebar.dart`
  - Action: Add `'skill_builder'` accent color in `_accentForFeature()` and icon mapping in `_iconForSession()`.
- **Career Path Handoff Integration**:
  - Location: `lib/features/career_path/presentation/career_path_screen.dart`
  - Action: In the bottom section (`PATH ACTIONS & HISTORY`), add prominent CTA: *"Generate Targeted Skill Path for [Role]"*.
- **Router Integration**:
  - Location: `lib/core/router/app_router.dart`
  - Action: Add `/skill-builder` route.

---

## 7. Test Suite Infrastructure

- Location: `app/test`
- Infrastructure: Uses `FakeStorageRepository` in `app/test/helpers/fake_storage_repository.dart` to simulate Isar transactions in memory without needing native binary bindings.
- Baseline Test Results:
  - `flutter analyze`: **0 issues**
  - `flutter test`: **97/97 tests passed**

---

## 8. Architectural Recommendations for Implementation Phase

1. **Entities**: Implement `SkillNode` and `SkillRoadmap` in pure Dart inside `lib/features/skill_builder/domain/entities/`. Include `prerequisiteIds`, `isUnlocked`, `isCompleted`, and `TavilyResource` objects.
2. **Storage**: Add `SkillRoadmapIsar` and `SkillSessionIsar` (or reuse `ChatSessionIsar` with `feature: 'skill_builder'`) in `data/models/`.
3. **Use Case**: Implement `GenerateSkillRoadmapUseCase` combining AI structured JSON prompt + `TavilySearchProvider` enrichment.
4. **State Management**: Create `SkillRoadmapNotifier` providing actions for `markNodeCompleted(id)`, `unlockDownstreamNodes()`, `launchQuiz(id)`, `switchSession(id)`.
5. **UI Componentry**: Build `SkillBuilderScreen`, `SkillBuilderWizard`, and `SkillQuizModal` adhering strictly to `AppTheme` and `GoogleFonts.jetBrainsMono`.
6. **Tests**: Create `skill_roadmap_notifier_test.dart`, `skill_session_isar_test.dart`, and `skill_builder_screen_test.dart` in `app/test/features/skill_builder/`.
