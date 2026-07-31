import 'dart:convert';
import 'dart:math';
import 'package:isar/isar.dart';
import '../../domain/entities/career_dna.dart';
import '../../domain/entities/roadmap.dart';
import '../../domain/entities/pacing_preferences.dart';
import '../../../chat_history/domain/entities/chat_session.dart';
import '../../../chat_history/domain/entities/path_version.dart';
import '../../../chat_history/data/models/chat_session_isar.dart';
import '../../../chat_history/data/models/path_version_isar.dart';
import 'models/career_dna_isar.dart';
import 'models/chat_history_isar.dart';
import 'models/roadmap_isar.dart';
import 'models/pacing_preferences_isar.dart';

class IsarStorageRepository {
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
  Future<List<ChatSession>> getChatSessions({String? feature, bool includeArchived = false}) async {
    final query = isar.chatSessionIsars.where();
    final results = await query.findAll();
    return results
        .where((s) => (feature == null || s.feature == feature) && (includeArchived || !s.isArchived))
        .map((s) => s.toEntity())
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<ChatSession?> getChatSession(String id) async {
    final isarSession = await isar.chatSessionIsars.get(_fastHash(id));
    return isarSession?.toEntity();
  }

  Future<void> saveChatSession(ChatSession session) async {
    final isarSession = ChatSessionIsar.fromEntity(session, _fastHash(session.id));
    await isar.writeTxn(() async {
      await isar.chatSessionIsars.put(isarSession);
    });
  }

  Future<ChatSession> forkSession(String sourceSessionId) async {
    final sourceSession = await getChatSession(sourceSessionId);
    final now = DateTime.now();
    final randomSuffix = Random().nextInt(10000);
    final newId = 'session_${now.microsecondsSinceEpoch}_$randomSuffix';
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
      final sourceVersions = await getPathVersions(sourceSessionId);
      for (final version in sourceVersions) {
        final versionRandom = Random().nextInt(10000);
        final newVerId = 'ver_${now.microsecondsSinceEpoch}_$versionRandom';
        final copiedVersion = PathVersion(
          id: newVerId,
          sessionId: newId,
          versionNumber: version.versionNumber,
          roadmapJson: version.roadmapJson,
          changeSummary: version.changeSummary,
          createdAt: version.createdAt,
        );
        await savePathVersion(copiedVersion);
      }
    }

    return forkedSession;
  }

  Future<void> deleteChatSession(String id) async {
    await isar.writeTxn(() async {
      await isar.chatSessionIsars.delete(_fastHash(id));
    });
  }

  // --- Session-Scoped Entities ---
  Future<void> saveRoadmapForSession(String sessionId, Roadmap roadmap) async {
    final isarRoadmap = RoadmapIsar.fromEntity(roadmap);
    isarRoadmap.id = _fastHash(sessionId);
    await isar.writeTxn(() async {
      await isar.roadmapIsars.put(isarRoadmap);
    });
  }

  Future<Roadmap?> getRoadmapForSession(String sessionId) async {
    final isarRoadmap = await isar.roadmapIsars.get(_fastHash(sessionId));
    return isarRoadmap?.toEntity();
  }

  Future<void> saveCareerDNAForSession(String sessionId, CareerDNA dna) async {
    final isarDna = CareerDnaIsar.fromEntity(dna);
    isarDna.id = _fastHash(sessionId);
    await isar.writeTxn(() async {
      await isar.careerDnaIsars.put(isarDna);
    });
  }

  Future<CareerDNA?> getCareerDNAForSession(String sessionId) async {
    final isarDna = await isar.careerDnaIsars.get(_fastHash(sessionId));
    return isarDna?.toEntity();
  }

  // --- Version History ---
  Future<List<PathVersion>> getPathVersions(String sessionId) async {
    final results = await isar.pathVersionIsars.filter().sessionIdEqualTo(sessionId).findAll();
    return results
        .map((v) => v.toEntity())
        .toList()
      ..sort((a, b) => a.versionNumber.compareTo(b.versionNumber));
  }

  Future<void> savePathVersion(PathVersion version) async {
    final isarVersion = PathVersionIsar.fromEntity(version, _fastHash(version.id));
    await isar.writeTxn(() async {
      await isar.pathVersionIsars.put(isarVersion);
    });
  }

  // --- Legacy / Global Methods ---
  Future<void> saveCareerDNA(CareerDNA dna) async {
    final isarDna = CareerDnaIsar.fromEntity(dna);
    isarDna.id = 1;
    await isar.writeTxn(() async {
      await isar.careerDnaIsars.put(isarDna);
    });
  }

  Future<CareerDNA?> getCareerDNA() async {
    final isarDna = await isar.careerDnaIsars.get(1);
    return isarDna?.toEntity();
  }

  Future<void> saveRoadmap(Roadmap roadmap) async {
    final isarRoadmap = RoadmapIsar.fromEntity(roadmap);
    isarRoadmap.id = _fastHash(roadmap.id);
    await isar.writeTxn(() async {
      await isar.roadmapIsars.put(isarRoadmap);
    });
  }

  Future<Roadmap?> getRoadmap() async {
    final isarRoadmaps = await isar.roadmapIsars.where().findAll();
    if (isarRoadmaps.isEmpty) return null;
    return isarRoadmaps.last.toEntity();
  }

  Future<void> saveChatState(List<Map<String, String>> history, String status) async {
    final flatList = ChatSerialization.serialize(history);
    final isarHistory = ChatHistoryIsar()..id = 1..messages = flatList..status = status;
    await isar.writeTxn(() async {
      await isar.chatHistoryIsars.put(isarHistory);
    });
  }

  Future<Map<String, dynamic>> getChatState() async {
    final isarHistory = await isar.chatHistoryIsars.get(1);
    if (isarHistory == null || isarHistory.messages == null) {
      return {'history': <Map<String, String>>[], 'status': 'interviewing'};
    }
    final history = ChatSerialization.deserialize(isarHistory.messages!);
    return {'history': history, 'status': isarHistory.status};
  }

  Future<void> savePacingPreferences(PacingPreferences preferences) async {
    final isarPreferences = PacingPreferencesIsar.fromEntity(preferences);
    isarPreferences.id = 1;
    await isar.writeTxn(() async {
      await isar.pacingPreferencesIsars.put(isarPreferences);
    });
  }

  Future<PacingPreferences?> getPacingPreferences() async {
    final isarPreferences = await isar.pacingPreferencesIsars.get(1);
    return isarPreferences?.toEntity();
  }

  Future<void> clearAll() async {
    await isar.writeTxn(() async {
      await isar.clear();
    });
  }
}

class ChatSerialization {
  static List<String> serialize(List<Map<String, String>> history) {
    return history.map((e) => jsonEncode(e)).toList();
  }

  static List<Map<String, String>> deserialize(List<String> messages) {
    return messages.map((msg) {
      try {
        final decoded = jsonDecode(msg);
        if (decoded is Map) {
          return {
            'role': decoded['role']?.toString() ?? '',
            'content': decoded['content']?.toString() ?? '',
          };
        }
      } catch (_) {
        final parts = msg.split('|');
        if (parts.isNotEmpty) {
          return {
            'role': parts.first,
            'content': parts.length > 1 ? parts.sublist(1).join('|') : '',
          };
        }
      }
      return {'role': 'user', 'content': ''};
    }).toList();
  }
}

