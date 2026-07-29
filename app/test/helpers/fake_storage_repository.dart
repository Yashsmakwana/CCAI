import 'dart:math';
import 'package:isar/isar.dart';
import 'package:careercraft/features/career_path/domain/entities/career_dna.dart';
import 'package:careercraft/features/career_path/domain/entities/roadmap.dart';
import 'package:careercraft/features/career_path/domain/entities/pacing_preferences.dart';
import 'package:careercraft/features/career_path/data/local/isar_storage_repository.dart';
import 'package:careercraft/features/chat_history/domain/entities/chat_session.dart';
import 'package:careercraft/features/chat_history/domain/entities/path_version.dart';

class FakeStorageRepository implements IsarStorageRepository {
  @override
  Isar get isar => throw UnimplementedError();

  CareerDNA? _dna;
  Roadmap? _roadmap;
  PacingPreferences? _preferences;
  List<Map<String, String>> _history = [];
  final Map<String, ChatSession> _sessions = {};
  final Map<String, Roadmap> _sessionRoadmaps = {};
  final Map<String, CareerDNA> _sessionDnas = {};
  final Map<String, List<PathVersion>> _versions = {};

  @override
  Future<void> saveCareerDNA(CareerDNA dna) async {
    _dna = dna;
  }

  @override
  Future<CareerDNA?> getCareerDNA() async {
    return _dna;
  }

  @override
  Future<void> saveRoadmap(Roadmap roadmap) async {
    _roadmap = roadmap;
  }

  @override
  Future<Roadmap?> getRoadmap() async {
    return _roadmap;
  }

  String _status = 'interviewing';

  @override
  Future<void> saveChatState(List<Map<String, String>> history, String status) async {
    _history = List.from(history);
    _status = status;
  }

  @override
  Future<Map<String, dynamic>> getChatState() async {
    return {'history': _history, 'status': _status};
  }

  @override
  Future<void> savePacingPreferences(PacingPreferences preferences) async {
    _preferences = preferences;
  }

  @override
  Future<PacingPreferences?> getPacingPreferences() async {
    return _preferences;
  }

  @override
  Future<List<ChatSession>> getChatSessions({String? feature, bool includeArchived = false}) async {
    return _sessions.values
        .where((s) => (feature == null || s.feature == feature) && (includeArchived || !s.isArchived))
        .toList();
  }

  @override
  Future<ChatSession?> getChatSession(String id) async {
    return _sessions[id];
  }

  @override
  Future<void> saveChatSession(ChatSession session) async {
    _sessions[session.id] = session;
  }

  @override
  Future<ChatSession> forkSession(String sourceSessionId) async {
    final sourceSession = _sessions[sourceSessionId];
    final now = DateTime.now();
    final randomSuffix = Random().nextInt(10000);
    final newId = 'session_${now.microsecondsSinceEpoch}_$randomSuffix';
    final forked = ChatSession(
      id: newId,
      feature: sourceSession?.feature ?? 'career_path',
      title: '${sourceSession?.title ?? "Session"} (Fork)',
      createdAt: now,
      updatedAt: now,
      messages: sourceSession != null ? List.from(sourceSession.messages) : [],
      parentSessionId: sourceSessionId,
      currentVersion: sourceSession?.currentVersion ?? 1,
      isArchived: false,
    );
    _sessions[newId] = forked;
    if (_sessionRoadmaps.containsKey(sourceSessionId)) {
      _sessionRoadmaps[newId] = _sessionRoadmaps[sourceSessionId]!;
    }
    if (_sessionDnas.containsKey(sourceSessionId)) {
      _sessionDnas[newId] = _sessionDnas[sourceSessionId]!;
    }
    final sourceVersions = _versions[sourceSessionId] ?? [];
    if (sourceVersions.isNotEmpty) {
      _versions[newId] = sourceVersions.map((v) {
        final vRandom = Random().nextInt(10000);
        return PathVersion(
          id: 'ver_${now.microsecondsSinceEpoch}_$vRandom',
          sessionId: newId,
          versionNumber: v.versionNumber,
          roadmapJson: v.roadmapJson,
          changeSummary: v.changeSummary,
          createdAt: v.createdAt,
        );
      }).toList();
    }
    return forked;
  }

  @override
  Future<void> deleteChatSession(String id) async {
    _sessions.remove(id);
    _sessionRoadmaps.remove(id);
    _sessionDnas.remove(id);
  }

  @override
  Future<void> saveRoadmapForSession(String sessionId, Roadmap roadmap) async {
    _sessionRoadmaps[sessionId] = roadmap;
  }

  @override
  Future<Roadmap?> getRoadmapForSession(String sessionId) async {
    return _sessionRoadmaps[sessionId];
  }

  @override
  Future<void> saveCareerDNAForSession(String sessionId, CareerDNA dna) async {
    _sessionDnas[sessionId] = dna;
  }

  @override
  Future<CareerDNA?> getCareerDNAForSession(String sessionId) async {
    return _sessionDnas[sessionId];
  }

  @override
  Future<List<PathVersion>> getPathVersions(String sessionId) async {
    return _versions[sessionId] ?? [];
  }

  @override
  Future<void> savePathVersion(PathVersion version) async {
    _versions.putIfAbsent(version.sessionId, () => []).add(version);
  }

  @override
  Future<void> clearAll() async {
    _dna = null;
    _roadmap = null;
    _preferences = null;
    _history = [];
    _sessions.clear();
    _sessionRoadmaps.clear();
    _sessionDnas.clear();
    _versions.clear();
  }
}
