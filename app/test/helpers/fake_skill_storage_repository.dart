import 'package:careercraft/features/skill_builder/domain/entities/skill_session.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_roadmap.dart';
import 'package:careercraft/features/skill_builder/domain/repositories/i_skill_storage_repository.dart';

/// In-memory test double for [ISkillStorageRepository].
///
/// Used in unit and widget tests to avoid Isar initialization.
class FakeSkillStorageRepository implements ISkillStorageRepository {
  final Map<String, SkillSession> _sessions = {};
  final Map<String, SkillRoadmap> _roadmaps = {};

  @override
  Future<List<SkillSession>> getSessions() async {
    final list = _sessions.values.toList();
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  @override
  Future<SkillSession?> getSession(String sessionId) async {
    return _sessions[sessionId];
  }

  @override
  Future<void> saveSession(SkillSession session) async {
    _sessions[session.id] = session;
  }

  @override
  Future<void> deleteSession(String sessionId) async {
    _sessions.remove(sessionId);
    _roadmaps.remove(sessionId);
  }

  @override
  Future<SkillRoadmap?> getRoadmapForSession(String sessionId) async {
    return _roadmaps[sessionId];
  }

  @override
  Future<void> saveRoadmapForSession(
      String sessionId, SkillRoadmap roadmap) async {
    _roadmaps[sessionId] = roadmap;
  }

  @override
  Future<void> clearAll() async {
    _sessions.clear();
    _roadmaps.clear();
  }
}
