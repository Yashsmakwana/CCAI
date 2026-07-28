# Technical Implementation Specification: Milestone 1 — Domain, Data & State Layer

## 1. Observation

A detailed inspection of the `app/lib/` codebase was conducted. The following exact locations and structures were identified:

1. **Service Locator & Dependency Injection**:
   - Location: `app/lib/core/di/injection.dart` (lines 28–34)
   - Current Isar setup:
     ```dart
     final isar = await Isar.open(
       [CareerDnaIsarSchema, RoadmapIsarSchema, ChatHistoryIsarSchema, PacingPreferencesIsarSchema],
       directory: dir.path,
     );
     ```
   - Standard Riverpod providers wrap `GetIt` singletons (e.g. `storageRepositoryProvider = Provider<StorageRepository>(...)`).

2. **Storage Repository Interface & Persistence**:
   - Location: `app/lib/features/career_path/domain/repositories/storage_repository.dart`
   - Current methods are global singletons (`getRoadmap()`, `saveRoadmap()`, `getChatState()`, `saveChatState()`), lacking per-session `sessionId` parameters.
   - Location: `app/lib/features/career_path/data/local/isar_storage_repository.dart`
   - Uses `_fastHash(String value)` to map String IDs to 64-bit signed integers for Isar `Id` keys.

3. **Interview Controller & LLM Context**:
   - Location: `app/lib/features/career_path/presentation/interview_controller.dart` (lines 257–263)
   - Currently defined as a non-family provider `interviewControllerProvider = StateNotifierProvider.autoDispose<InterviewController, InterviewState>`.
   - Hardcodes global storage calls (`_storageRepo.getCareerDNA()`, `_storageRepo.getChatState()`), causing cross-session state pollution.

4. **Roadmap Notifier & Pacing State**:
   - Location: `app/lib/features/career_path/application/roadmap_notifier.dart` (lines 258–265)
   - Currently defined as `roadmapNotifierProvider = StateNotifierProvider.autoDispose<RoadmapNotifier, RoadmapState>`.
   - Operates on global roadmap storage without `sessionId` scoping.

5. **RepoGraph Metadata Rule**:
   - Every Dart component modified or created must include `@repograph` annotations with explicit `depends_on:` and `owns:` headers reflecting clean architectural boundaries.

---

## 2. Logic Chain

1. **Multi-Session Isolation**:
   - To support multi-session chat across features (`career_path`, `job_hunter`, `deep_research`), `ChatSession` must store `id`, `feature`, `title`, `iconName`, `createdAt`, `updatedAt`, `messages`, `parentSessionId`, `currentVersion`, and `isArchived`.
   - Storing `parentSessionId` enables session forking (🔀), preserving line-of-descent metadata when a user branches a conversation.

2. **In-Place Version History**:
   - In-place path modifications require version tracking without creating redundant sidebar icons.
   - `PathVersion` entity and `PathVersionIsar` model store immutable snapshots (`roadmapJson`, `versionNumber`, `changeSummary`, `createdAt`) linked via `sessionId`.
   - `ChatSession.currentVersion` increments when a path is modified, keeping sidebar UI lean while allowing version retrieval from archives.

3. **Isar Persistence Mapping**:
   - `ChatSessionIsar` and `PathVersionIsar` implement Isar `@collection` schemas.
   - Fast-hashing (`_fastHash`) or indexed `sessionId` / `versionId` guarantees fast, indexed $O(1)$ lookups.
   - Registering `ChatSessionIsarSchema` and `PathVersionIsarSchema` in `injection.dart` initializes database tables on startup.

4. **Family Provider Context Scoping**:
   - `interviewControllerFamilyProvider(String sessionId)` and `roadmapNotifierFamilyProvider(String sessionId)` instantiate dedicated controller instances per session.
   - Controllers interact with `StorageRepository` using `sessionId`, insulating AI context, chat history, and roadmap state per thread.

---

## 3. Caveats

1. **Backward Compatibility**: Existing global data (stored with `id = 1` in Isar) should fall back to a default `sessionId` (`'default_career_path'`) during initial migration so existing sessions are not orphaned.
2. **Schema Generation**: Modifying/adding Isar models requires running `dart run build_runner build --delete-conflicting-outputs` before compilation.
3. **UI Integration Scope**: UI widgets (`SlimChatHistorySidebar`, `ForkSessionButton`, `PathVersionHistoryModal`) belong to Milestones 2-4 and will consume the `ChatSessionNotifier` and family providers defined in Milestone 1.

---

## 4. Conclusion & Technical Implementation Design

Below are the complete technical implementation specifications for Milestone 1.

### 4.1. Entities

#### `ChatSession` (`app/lib/features/chat_history/domain/entities/chat_session.dart`)
```dart
/// @repograph
/// version: 1
/// node: ChatSession
/// type: entity
/// depends_on: []
/// owns: []
/// @end
class ChatSession {
  final String id;
  final String feature; // 'career_path' | 'job_hunter' | 'deep_research'
  final String title;
  final String iconName;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Map<String, String>> messages;
  final String? parentSessionId;
  final int currentVersion;
  final bool isArchived;

  const ChatSession({
    required this.id,
    required this.feature,
    required this.title,
    this.iconName = 'chat',
    required this.createdAt,
    required this.updatedAt,
    this.messages = const [],
    this.parentSessionId,
    this.currentVersion = 1,
    this.isArchived = false,
  });

  ChatSession copyWith({
    String? id,
    String? feature,
    String? title,
    String? iconName,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<Map<String, String>>? messages,
    String? parentSessionId,
    int? currentVersion,
    bool? isArchived,
  }) {
    return ChatSession(
      id: id ?? this.id,
      feature: feature ?? this.feature,
      title: title ?? this.title,
      iconName: iconName ?? this.iconName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      messages: messages ?? this.messages,
      parentSessionId: parentSessionId ?? this.parentSessionId,
      currentVersion: currentVersion ?? this.currentVersion,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'feature': feature,
      'title': title,
      'iconName': iconName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'messages': messages,
      'parentSessionId': parentSessionId,
      'currentVersion': currentVersion,
      'isArchived': isArchived,
    };
  }

  factory ChatSession.fromMap(Map<String, dynamic> map) {
    return ChatSession(
      id: map['id'] as String,
      feature: map['feature'] as String,
      title: map['title'] as String,
      iconName: map['iconName'] as String? ?? 'chat',
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      messages: (map['messages'] as List<dynamic>?)
              ?.map((e) => Map<String, String>.from(e as Map))
              .toList() ??
          const [],
      parentSessionId: map['parentSessionId'] as String?,
      currentVersion: map['currentVersion'] as int? ?? 1,
      isArchived: map['isArchived'] as bool? ?? false,
    );
  }
}
```

#### `PathVersion` (`app/lib/features/chat_history/domain/entities/path_version.dart`)
```dart
/// @repograph
/// version: 1
/// node: PathVersion
/// type: entity
/// depends_on: []
/// owns: []
/// @end
class PathVersion {
  final String id;
  final String sessionId;
  final int versionNumber;
  final String roadmapJson;
  final String changeSummary;
  final DateTime createdAt;

  const PathVersion({
    required this.id,
    required this.sessionId,
    required this.versionNumber,
    required this.roadmapJson,
    required this.changeSummary,
    required this.createdAt,
  });

  PathVersion copyWith({
    String? id,
    String? sessionId,
    int? versionNumber,
    String? roadmapJson,
    String? changeSummary,
    DateTime? createdAt,
  }) {
    return PathVersion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      versionNumber: versionNumber ?? this.versionNumber,
      roadmapJson: roadmapJson ?? this.roadmapJson,
      changeSummary: changeSummary ?? this.changeSummary,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sessionId': sessionId,
      'versionNumber': versionNumber,
      'roadmapJson': roadmapJson,
      'changeSummary': changeSummary,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PathVersion.fromMap(Map<String, dynamic> map) {
    return PathVersion(
      id: map['id'] as String,
      sessionId: map['sessionId'] as String,
      versionNumber: map['versionNumber'] as int,
      roadmapJson: map['roadmapJson'] as String,
      changeSummary: map['changeSummary'] as String? ?? '',
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
```

---

### 4.2. Isar Models

#### `ChatSessionIsar` (`app/lib/features/chat_history/data/models/chat_session_isar.dart`)
```dart
import 'package:isar/isar.dart';
import '../../domain/entities/chat_session.dart';
import '../../../career_path/data/local/isar_storage_repository.dart';

part 'chat_session_isar.g.dart';

/// @repograph
/// version: 1
/// node: ChatSessionIsar
/// type: model
/// depends_on:
///   - ChatSession
/// owns: []
/// @end
@collection
class ChatSessionIsar {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  String? sessionId;

  String? feature;
  String? title;
  String? iconName;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<String>? messages;
  String? parentSessionId;
  int currentVersion = 1;
  bool isArchived = false;

  static ChatSessionIsar fromEntity(ChatSession session, int isarId) {
    return ChatSessionIsar()
      ..id = isarId
      ..sessionId = session.id
      ..feature = session.feature
      ..title = session.title
      ..iconName = session.iconName
      ..createdAt = session.createdAt
      ..updatedAt = session.updatedAt
      ..messages = ChatSerialization.serialize(session.messages)
      ..parentSessionId = session.parentSessionId
      ..currentVersion = session.currentVersion
      ..isArchived = session.isArchived;
  }

  ChatSession toEntity() {
    return ChatSession(
      id: sessionId ?? '',
      feature: feature ?? 'career_path',
      title: title ?? 'Untitled Session',
      iconName: iconName ?? 'chat',
      createdAt: createdAt ?? DateTime.now(),
      updatedAt: updatedAt ?? DateTime.now(),
      messages: messages != null ? ChatSerialization.deserialize(messages!) : const [],
      parentSessionId: parentSessionId,
      currentVersion: currentVersion,
      isArchived: isArchived,
    );
  }
}
```

#### `PathVersionIsar` (`app/lib/features/chat_history/data/models/path_version_isar.dart`)
```dart
import 'package:isar/isar.dart';
import '../../domain/entities/path_version.dart';

part 'path_version_isar.g.dart';

/// @repograph
/// version: 1
/// node: PathVersionIsar
/// type: model
/// depends_on:
///   - PathVersion
/// owns: []
/// @end
@collection
class PathVersionIsar {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  String? versionId;

  @Index()
  String? sessionId;

  int versionNumber = 1;
  String? roadmapJson;
  String? changeSummary;
  DateTime? createdAt;

  static PathVersionIsar fromEntity(PathVersion version, int isarId) {
    return PathVersionIsar()
      ..id = isarId
      ..versionId = version.id
      ..sessionId = version.sessionId
      ..versionNumber = version.versionNumber
      ..roadmapJson = version.roadmapJson
      ..changeSummary = version.changeSummary
      ..createdAt = version.createdAt;
  }

  PathVersion toEntity() {
    return PathVersion(
      id: versionId ?? '',
      sessionId: sessionId ?? '',
      versionNumber: versionNumber,
      roadmapJson: roadmapJson ?? '{}',
      changeSummary: changeSummary ?? '',
      createdAt: createdAt ?? DateTime.now(),
    );
  }
}
```

---

### 4.3. Repositories

#### `StorageRepository` Interface (`app/lib/features/career_path/domain/repositories/storage_repository.dart`)
```dart
import '../entities/career_dna.dart';
import '../entities/roadmap.dart';
import '../entities/pacing_preferences.dart';
import '../../../chat_history/domain/entities/chat_session.dart';
import '../../../chat_history/domain/entities/path_version.dart';

/// @repograph
/// version: 1
/// node: StorageRepository
/// type: repository_interface
/// depends_on:
///   - ChatSession
///   - PathVersion
///   - Roadmap
///   - CareerDNA
///   - PacingPreferences
/// owns: []
/// @end
abstract class StorageRepository {
  // Global / Legacy methods
  Future<void> saveCareerDNA(CareerDNA dna);
  Future<CareerDNA?> getCareerDNA();
  Future<void> saveRoadmap(Roadmap roadmap);
  Future<Roadmap?> getRoadmap();
  Future<void> saveChatState(List<Map<String, String>> history, String status);
  Future<Map<String, dynamic>> getChatState();
  Future<void> savePacingPreferences(PacingPreferences preferences);
  Future<PacingPreferences?> getPacingPreferences();

  // Multi-Session & Scoped Storage
  Future<List<ChatSession>> getChatSessions({String? feature, bool includeArchived = false});
  Future<ChatSession?> getChatSession(String id);
  Future<void> saveChatSession(ChatSession session);
  Future<ChatSession> forkSession(String sourceSessionId);
  Future<void> deleteChatSession(String id);

  // Scoped Session Entities
  Future<void> saveRoadmapForSession(String sessionId, Roadmap roadmap);
  Future<Roadmap?> getRoadmapForSession(String sessionId);
  Future<void> saveCareerDNAForSession(String sessionId, CareerDNA dna);
  Future<CareerDNA?> getCareerDNAForSession(String sessionId);

  // Version Archives
  Future<List<PathVersion>> getPathVersions(String sessionId);
  Future<void> savePathVersion(PathVersion version);

  Future<void> clearAll();
}
```

#### `IsarStorageRepository` (`app/lib/features/career_path/data/local/isar_storage_repository.dart`)
```dart
import 'dart:convert';
import 'package:isar/isar.dart';
import '../../domain/entities/career_dna.dart';
import '../../domain/entities/roadmap.dart';
import '../../domain/entities/pacing_preferences.dart';
import '../../domain/repositories/storage_repository.dart';
import '../../../chat_history/domain/entities/chat_session.dart';
import '../../../chat_history/domain/entities/path_version.dart';
import '../../../chat_history/data/models/chat_session_isar.dart';
import '../../../chat_history/data/models/path_version_isar.dart';
import 'models/career_dna_isar.dart';
import 'models/chat_history_isar.dart';
import 'models/roadmap_isar.dart';
import 'models/pacing_preferences_isar.dart';

/// @repograph
/// version: 1
/// node: IsarStorageRepository
/// type: repository_impl
/// depends_on:
///   - StorageRepository
///   - ChatSessionIsar
///   - PathVersionIsar
///   - RoadmapIsar
///   - CareerDnaIsar
/// owns:
///   - ChatSessionIsar
///   - PathVersionIsar
/// @end
class IsarStorageRepository implements StorageRepository {
  final Isar isar;

  IsarStorageRepository(this.isar);

  int _fastHash(String value) {
    var hash = 0xcbf29ce484222325;
    var prime = 0x00000100000001B3;
    for (var i = 0; i < value.length; i++) {
      hash ^= value.codeUnitAt(i);
      hash *= prime;
    }
    return hash.toUnsigned(64).toSigned(64);
  }

  // --- Multi-Session Methods ---
  @override
  Future<List<ChatSession>> getChatSessions({String? feature, bool includeArchived = false}) async {
    final query = isar.chatSessionIsars.where();
    final results = await query.findAll();
    return results
        .where((s) => (feature == null || s.feature == feature) && (includeArchived || !s.isArchived))
        .map((s) => s.toEntity())
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  @override
  Future<ChatSession?> getChatSession(String id) async {
    final isarSession = await isar.chatSessionIsars.get(_fastHash(id));
    return isarSession?.toEntity();
  }

  @override
  Future<void> saveChatSession(ChatSession session) async {
    final isarSession = ChatSessionIsar.fromEntity(session, _fastHash(session.id));
    await isar.writeTxn(() async {
      await isar.chatSessionIsars.put(isarSession);
    });
  }

  @override
  Future<ChatSession> forkSession(String sourceSessionId) async {
    final sourceSession = await getChatSession(sourceSessionId);
    final now = DateTime.now();
    final newId = 'session_${now.millisecondsSinceEpoch}';
    final forkedTitle = sourceSession != null ? '${sourceSession.title} (Fork)' : 'Forked Session';

    final forkedSession = ChatSession(
      id: newId,
      feature: sourceSession?.feature ?? 'career_path',
      title: forkedTitle,
      iconName: sourceSession?.iconName ?? 'chat',
      createdAt: now,
      updatedAt: now,
      messages: sourceSession != null ? List.from(sourceSession.messages) : const [],
      parentSessionId: sourceSessionId,
      currentVersion: sourceSession?.currentVersion ?? 1,
      isArchived: false,
    );

    await saveChatSession(forkedSession);

    if (sourceSessionId.isNotEmpty) {
      final sourceRoadmap = await getRoadmapForSession(sourceSessionId);
      if (sourceRoadmap != null) {
        await saveRoadmapForSession(newId, sourceRoadmap);
      }
      final sourceDna = await getCareerDNAForSession(sourceSessionId);
      if (sourceDna != null) {
        await saveCareerDNAForSession(newId, sourceDna);
      }
    }

    return forkedSession;
  }

  @override
  Future<void> deleteChatSession(String id) async {
    await isar.writeTxn(() async {
      await isar.chatSessionIsars.delete(_fastHash(id));
    });
  }

  // --- Session-Scoped Entities ---
  @override
  Future<void> saveRoadmapForSession(String sessionId, Roadmap roadmap) async {
    final isarRoadmap = RoadmapIsar.fromEntity(roadmap);
    isarRoadmap.id = _fastHash(sessionId);
    await isar.writeTxn(() async {
      await isar.roadmapIsars.put(isarRoadmap);
    });
  }

  @override
  Future<Roadmap?> getRoadmapForSession(String sessionId) async {
    final isarRoadmap = await isar.roadmapIsars.get(_fastHash(sessionId));
    return isarRoadmap?.toEntity() ?? await getRoadmap();
  }

  @override
  Future<void> saveCareerDNAForSession(String sessionId, CareerDNA dna) async {
    final isarDna = CareerDnaIsar.fromEntity(dna);
    isarDna.id = _fastHash(sessionId);
    await isar.writeTxn(() async {
      await isar.careerDnaIsars.put(isarDna);
    });
  }

  @override
  Future<CareerDNA?> getCareerDNAForSession(String sessionId) async {
    final isarDna = await isar.careerDnaIsars.get(_fastHash(sessionId));
    return isarDna?.toEntity() ?? await getCareerDNA();
  }

  // --- Version History ---
  @override
  Future<List<PathVersion>> getPathVersions(String sessionId) async {
    final results = await isar.pathVersionIsars.where().findAll();
    return results
        .where((v) => v.sessionId == sessionId)
        .map((v) => v.toEntity())
        .toList()
      ..sort((a, b) => a.versionNumber.compareTo(b.versionNumber));
  }

  @override
  Future<void> savePathVersion(PathVersion version) async {
    final isarVersion = PathVersionIsar.fromEntity(version, _fastHash(version.id));
    await isar.writeTxn(() async {
      await isar.pathVersionIsars.put(isarVersion);
    });
  }

  // --- Legacy Methods ---
  @override
  Future<void> saveCareerDNA(CareerDNA dna) async {
    final isarDna = CareerDnaIsar.fromEntity(dna);
    isarDna.id = 1;
    await isar.writeTxn(() async {
      await isar.careerDnaIsars.put(isarDna);
    });
  }

  @override
  Future<CareerDNA?> getCareerDNA() async {
    final isarDna = await isar.careerDnaIsars.get(1);
    return isarDna?.toEntity();
  }

  @override
  Future<void> saveRoadmap(Roadmap roadmap) async {
    final isarRoadmap = RoadmapIsar.fromEntity(roadmap);
    isarRoadmap.id = _fastHash(roadmap.id);
    await isar.writeTxn(() async {
      await isar.roadmapIsars.put(isarRoadmap);
    });
  }

  @override
  Future<Roadmap?> getRoadmap() async {
    final isarRoadmaps = await isar.roadmapIsars.where().findAll();
    if (isarRoadmaps.isEmpty) return null;
    return isarRoadmaps.last.toEntity();
  }

  @override
  Future<void> saveChatState(List<Map<String, String>> history, String status) async {
    final flatList = ChatSerialization.serialize(history);
    final isarHistory = ChatHistoryIsar()..id = 1..messages = flatList..status = status;
    await isar.writeTxn(() async {
      await isar.chatHistoryIsars.put(isarHistory);
    });
  }

  @override
  Future<Map<String, dynamic>> getChatState() async {
    final isarHistory = await isar.chatHistoryIsars.get(1);
    if (isarHistory == null || isarHistory.messages == null) {
      return {'history': <Map<String, String>>[], 'status': 'interviewing'};
    }
    final history = ChatSerialization.deserialize(isarHistory.messages!);
    return {'history': history, 'status': isarHistory.status};
  }

  @override
  Future<void> savePacingPreferences(PacingPreferences preferences) async {
    final isarPreferences = PacingPreferencesIsar.fromEntity(preferences);
    isarPreferences.id = 1;
    await isar.writeTxn(() async {
      await isar.pacingPreferencesIsars.put(isarPreferences);
    });
  }

  @override
  Future<PacingPreferences?> getPacingPreferences() async {
    final isarPreferences = await isar.pacingPreferencesIsars.get(1);
    return isarPreferences?.toEntity();
  }

  @override
  Future<void> clearAll() async {
    await isar.writeTxn(() async {
      await isar.clear();
    });
  }
}
```

---

### 4.4. Dependency Injection Updates (`app/lib/core/di/injection.dart`)

```dart
/// @repograph
/// version: 1
/// node: InjectionDI
/// type: di
/// depends_on:
///   - IsarStorageRepository
///   - ChatSessionIsar
///   - PathVersionIsar
/// owns: []
/// @end
import 'package:careercraft/features/chat_history/data/models/chat_session_isar.dart';
import 'package:careercraft/features/chat_history/data/models/path_version_isar.dart';

Future<void> setupInjection() async {
  final dir = await getApplicationDocumentsDirectory();
  final isar = await Isar.open(
    [
      CareerDnaIsarSchema,
      RoadmapIsarSchema,
      ChatHistoryIsarSchema,
      PacingPreferencesIsarSchema,
      ChatSessionIsarSchema,
      PathVersionIsarSchema,
    ],
    directory: dir.path,
  );
  getIt.registerSingleton<Isar>(isar);
  // ... rest of setupInjection continues unchanged ...
}
```

---

### 4.5. `ChatSessionNotifier` (`app/lib/features/chat_history/presentation/providers/chat_session_notifier.dart`)

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/injection.dart';
import '../../../career_path/domain/repositories/storage_repository.dart';
import '../../../career_path/domain/entities/roadmap.dart';
import '../../domain/entities/chat_session.dart';
import '../../domain/entities/path_version.dart';

/// @repograph
/// version: 1
/// node: ChatSessionNotifier
/// type: state_notifier
/// depends_on:
///   - StorageRepository
///   - ChatSession
/// owns:
///   - ChatSessionState
/// @end
class ChatSessionState {
  final List<ChatSession> sessions;
  final String? activeSessionId;
  final bool isLoading;
  final String? error;
  final String? selectedFeature;

  const ChatSessionState({
    this.sessions = const [],
    this.activeSessionId,
    this.isLoading = false,
    this.error,
    this.selectedFeature,
  });

  ChatSession? get activeSession {
    if (activeSessionId == null) return null;
    try {
      return sessions.firstWhere((s) => s.id == activeSessionId);
    } catch (_) {
      return null;
    }
  }

  ChatSessionState copyWith({
    List<ChatSession>? sessions,
    String? activeSessionId,
    bool? isLoading,
    String? error,
    bool clearError = false,
    String? selectedFeature,
  }) {
    return ChatSessionState(
      sessions: sessions ?? this.sessions,
      activeSessionId: activeSessionId ?? this.activeSessionId,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      selectedFeature: selectedFeature ?? this.selectedFeature,
    );
  }
}

class ChatSessionNotifier extends StateNotifier<ChatSessionState> {
  final StorageRepository _storageRepo;

  ChatSessionNotifier(this._storageRepo) : super(const ChatSessionState()) {
    loadSessions();
  }

  Future<void> loadSessions({String? feature}) async {
    state = state.copyWith(isLoading: true, clearError: true, selectedFeature: feature);
    try {
      final sessions = await _storageRepo.getChatSessions(feature: feature);
      String? activeId = state.activeSessionId;
      if (activeId == null && sessions.isNotEmpty) {
        activeId = sessions.first.id;
      }
      state = state.copyWith(
        sessions: sessions,
        activeSessionId: activeId,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  void setActiveSession(String sessionId) {
    state = state.copyWith(activeSessionId: sessionId);
  }

  Future<ChatSession> createNewSession({
    required String feature,
    required String title,
    String iconName = 'chat',
  }) async {
    final now = DateTime.now();
    final newSession = ChatSession(
      id: 'session_${now.millisecondsSinceEpoch}',
      feature: feature,
      title: title,
      iconName: iconName,
      createdAt: now,
      updatedAt: now,
      messages: const [],
      parentSessionId: null,
      currentVersion: 1,
      isArchived: false,
    );

    await _storageRepo.saveChatSession(newSession);
    final updatedList = [newSession, ...state.sessions];
    state = state.copyWith(sessions: updatedList, activeSessionId: newSession.id);
    return newSession;
  }

  /// Explicit Session Forking (🔀)
  Future<ChatSession?> forkActiveSession() async {
    final activeId = state.activeSessionId;
    if (activeId == null) return null;

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final forked = await _storageRepo.forkSession(activeId);
      final updatedList = [forked, ...state.sessions];
      state = state.copyWith(
        sessions: updatedList,
        activeSessionId: forked.id,
        isLoading: false,
      );
      return forked;
    } catch (e) {
      state = state.copyWith(error: 'Failed to fork session: $e', isLoading: false);
      return null;
    }
  }

  Future<void> updateActiveSessionMessages(List<Map<String, String>> messages) async {
    final active = state.activeSession;
    if (active == null) return;

    final updated = active.copyWith(
      messages: messages,
      updatedAt: DateTime.now(),
    );
    await _storageRepo.saveChatSession(updated);

    final updatedList = state.sessions.map((s) => s.id == updated.id ? updated : s).toList();
    state = state.copyWith(sessions: updatedList);
  }

  Future<void> incrementActiveSessionVersion({
    required String changeSummary,
    required String roadmapJsonSnapshot,
  }) async {
    final active = state.activeSession;
    if (active == null) return;

    final newVersionNum = active.currentVersion + 1;
    final versionSnapshot = PathVersion(
      id: 'ver_${DateTime.now().millisecondsSinceEpoch}',
      sessionId: active.id,
      versionNumber: newVersionNum,
      roadmapJson: roadmapJsonSnapshot,
      changeSummary: changeSummary,
      createdAt: DateTime.now(),
    );

    await _storageRepo.savePathVersion(versionSnapshot);

    final updatedSession = active.copyWith(
      currentVersion: newVersionNum,
      updatedAt: DateTime.now(),
    );
    await _storageRepo.saveChatSession(updatedSession);

    final updatedList = state.sessions.map((s) => s.id == updatedSession.id ? updatedSession : s).toList();
    state = state.copyWith(sessions: updatedList);
  }

  Future<void> toggleArchiveSession(String sessionId) async {
    final session = state.sessions.firstWhere((s) => s.id == sessionId);
    final updated = session.copyWith(isArchived: !session.isArchived, updatedAt: DateTime.now());
    await _storageRepo.saveChatSession(updated);

    await loadSessions(feature: state.selectedFeature);
  }
}

final chatSessionNotifierProvider =
    StateNotifierProvider<ChatSessionNotifier, ChatSessionState>((ref) {
  return ChatSessionNotifier(ref.watch(storageRepositoryProvider));
});
```

---

### 4.6. Scoped Family Providers

#### Family Provider Signature Updates for `InterviewController`
- File: `app/lib/features/career_path/presentation/interview_controller.dart`
- `@repograph` header:
  ```dart
  /// @repograph
  /// version: 1
  /// node: InterviewController
  /// type: state_notifier
  /// depends_on:
  ///   - AICoachRepository
  ///   - StorageRepository
  ///   - GenerateRoadmapUseCase
  ///   - InterviewCompletionPolicy
  /// owns:
  ///   - InterviewState
  /// @end
  ```
- Change constructor and family provider definition:
  ```dart
  class InterviewController extends StateNotifier<InterviewState> {
    final String sessionId;
    final AICoachRepository _aiCoachRepo;
    final StorageRepository _storageRepo;
    final GenerateRoadmapUseCase _generateRoadmap;
    final InterviewCompletionPolicy _policy = InterviewCompletionPolicy();

    InterviewController(
      this.sessionId,
      this._aiCoachRepo,
      this._storageRepo,
      this._generateRoadmap,
    ) : super(InterviewState(dna: CareerDNA())) {
      _init();
    }

    Future<void> _init() async {
      state = state.copyWith(isLoading: true, clearError: true);
      try {
        final savedDna = await _storageRepo.getCareerDNAForSession(sessionId);
        final chatSession = await _storageRepo.getChatSession(sessionId);
        final history = chatSession?.messages ?? [];
        var status = InterviewStatus.interviewing;

        final roadmap = await _storageRepo.getRoadmapForSession(sessionId);
        if (roadmap != null) {
          status = InterviewStatus.roadmapReady;
        }

        if (!mounted) return;
        state = state.copyWith(
          dna: savedDna ?? CareerDNA(),
          chatHistory: history,
          status: savedDna == null ? InterviewStatus.interviewing : status,
        );

        if (status == InterviewStatus.interviewing &&
            history.isNotEmpty &&
            history.last['role'] == 'user') {
          await _evaluate();
        }
      } catch (error) {
        if (mounted) state = state.copyWith(error: error.toString());
      } finally {
        if (mounted) state = state.copyWith(isLoading: false);
      }
    }
    // ... rest of controller operations scoped to this.sessionId ...
  }

  final interviewControllerFamilyProvider = StateNotifierProvider.autoDispose
      .family<InterviewController, InterviewState, String>((ref, sessionId) {
    return InterviewController(
      sessionId,
      ref.watch(aiCoachRepositoryProvider),
      ref.watch(storageRepositoryProvider),
      ref.watch(generateRoadmapUseCaseProvider),
    );
  });
  ```

#### Family Provider Signature Updates for `RoadmapNotifier`
- File: `app/lib/features/career_path/application/roadmap_notifier.dart`
- `@repograph` header:
  ```dart
  /// @repograph
  /// version: 1
  /// node: RoadmapNotifier
  /// type: state_notifier
  /// depends_on:
  ///   - StorageRepository
  ///   - AICoachRepository
  ///   - CalculateRoadmapPacingUseCase
  /// owns:
  ///   - RoadmapState
  /// @end
  ```
- Change constructor and family provider definition:
  ```dart
  class RoadmapNotifier extends StateNotifier<RoadmapState> {
    final String sessionId;
    final StorageRepository _storageRepo;
    final AICoachRepository _aiCoachRepo;
    final CalculateRoadmapPacingUseCase _pacingUseCase;

    RoadmapNotifier(
      this.sessionId,
      this._storageRepo,
      this._aiCoachRepo,
      this._pacingUseCase,
    ) : super(const RoadmapState()) {
      _init();
    }

    Future<void> _init() async {
      state = state.copyWith(isLoading: true, clearError: true);
      try {
        final roadmap = await _storageRepo.getRoadmapForSession(sessionId);
        if (!mounted) return;
        state = state.copyWith(roadmap: roadmap, isLoading: false);
      } catch (error) {
        if (!mounted) return;
        state = state.copyWith(error: error.toString(), isLoading: false);
      }
    }

    Future<void> reload() async {
      state = state.copyWith(isLoading: true, clearError: true);
      try {
        final roadmap = await _storageRepo.getRoadmapForSession(sessionId);
        if (!mounted) return;
        state = state.copyWith(roadmap: roadmap, isLoading: false);
      } catch (error) {
        if (!mounted) return;
        state = state.copyWith(error: error.toString(), isLoading: false);
      }
    }

    // ... Node operations (expandNode, toggleTask, markNodeCompleted, applyPacing)
    // updated to save via _storageRepo.saveRoadmapForSession(sessionId, updatedRoadmap) ...
  }

  final roadmapNotifierFamilyProvider = StateNotifierProvider.autoDispose
      .family<RoadmapNotifier, RoadmapState, String>((ref, sessionId) {
    return RoadmapNotifier(
      sessionId,
      ref.watch(storageRepositoryProvider),
      ref.watch(aiCoachRepositoryProvider),
      ref.watch(calculateRoadmapPacingUseCaseProvider),
    );
  });
  ```

---

## 5. Verification Method

1. **Build Generator Verification**:
   - Run `dart run build_runner build --delete-conflicting-outputs` in `app/`.
   - Verify generated files: `chat_session_isar.g.dart` and `path_version_isar.g.dart` build cleanly without conflicts.

2. **Static Analysis Verification**:
   - Run `flutter analyze` or `dart analyze` in `app/`.
   - Result must return zero errors and zero warnings.

3. **RepoGraph Architecture & Health Verification**:
   - Run `dart run tool/repograph/bin/repograph.dart validate --dir app`
   - Run `dart run tool/repograph/bin/repograph.dart health --dir app`
   - Health score must remain 100/100 with zero layer/boundary violations.

4. **Unit Test Verification**:
   - Run `flutter test` in `app/`.
   - Ensure all unit tests for storage repository, session notifier, and controllers pass.
