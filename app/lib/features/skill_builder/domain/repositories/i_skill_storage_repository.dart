import '../../domain/entities/skill_session.dart';
import '../../domain/entities/skill_roadmap.dart';

/// Abstract interface for persisting Skill Builder Agent session and roadmap data.
abstract class ISkillStorageRepository {
  /// Returns all persisted [SkillSession]s, sorted by [SkillSession.updatedAt] descending.
  Future<List<SkillSession>> getSessions();

  /// Returns the [SkillSession] matching [sessionId], or null if not found.
  Future<SkillSession?> getSession(String sessionId);

  /// Persists or updates a [SkillSession].
  Future<void> saveSession(SkillSession session);

  /// Deletes the [SkillSession] identified by [sessionId] and its associated roadmap.
  Future<void> deleteSession(String sessionId);

  /// Returns the [SkillRoadmap] for [sessionId], or null if none exists.
  Future<SkillRoadmap?> getRoadmapForSession(String sessionId);

  /// Persists or updates a [SkillRoadmap] for the given [sessionId].
  Future<void> saveRoadmapForSession(String sessionId, SkillRoadmap roadmap);

  /// Clears all persisted Skill Builder data.
  Future<void> clearAll();
}
