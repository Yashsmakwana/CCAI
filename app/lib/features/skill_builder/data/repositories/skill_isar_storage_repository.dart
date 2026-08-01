import 'package:isar/isar.dart';
import '../../domain/entities/skill_session.dart';
import '../../domain/entities/skill_roadmap.dart';
import '../../domain/repositories/i_skill_storage_repository.dart';
import '../models/skill_session_isar.dart';
import '../models/skill_roadmap_isar.dart';

/// Isar-backed implementation of [ISkillStorageRepository].
///
/// Uses the same [_fastHash] strategy as [IsarStorageRepository]:
/// an FNV-1a 64-bit hash of the string session ID is used as the Isar integer
/// primary key, allowing O(1) lookup without a secondary index scan.
class SkillIsarStorageRepository implements ISkillStorageRepository {
  final Isar isar;

  SkillIsarStorageRepository(this.isar);

  int _fastHash(String value) {
    var hash = 0xcbf29ce484222325;
    var prime = 0x00000100000001B3;
    for (var i = 0; i < value.length; i++) {
      hash ^= value.codeUnitAt(i);
      hash *= prime;
    }
    return hash.toUnsigned(64).toSigned(64);
  }

  @override
  Future<List<SkillSession>> getSessions() async {
    final results = await isar.skillSessionIsars.where().findAll();
    final sessions = results.map((s) => s.toEntity()).toList();
    sessions.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return sessions;
  }

  @override
  Future<SkillSession?> getSession(String sessionId) async {
    final isarSession = await isar.skillSessionIsars.get(_fastHash(sessionId));
    return isarSession?.toEntity();
  }

  @override
  Future<void> saveSession(SkillSession session) async {
    final isarSession =
        SkillSessionIsar.fromEntity(session, _fastHash(session.id));
    await isar.writeTxn(() async {
      await isar.skillSessionIsars.put(isarSession);
    });
  }

  @override
  Future<void> deleteSession(String sessionId) async {
    await isar.writeTxn(() async {
      await isar.skillSessionIsars.delete(_fastHash(sessionId));
    });
  }

  @override
  Future<SkillRoadmap?> getRoadmapForSession(String sessionId) async {
    final isarSession = await isar.skillSessionIsars.get(_fastHash(sessionId));
    return isarSession?.roadmap?.toEntity();
  }

  @override
  Future<void> saveRoadmapForSession(
      String sessionId, SkillRoadmap roadmap) async {
    final existing =
        await isar.skillSessionIsars.get(_fastHash(sessionId));
    if (existing == null) return;
    existing.roadmap = SkillRoadmapIsar.fromEntity(roadmap);
    existing.updatedAt = DateTime.now();
    await isar.writeTxn(() async {
      await isar.skillSessionIsars.put(existing);
    });
  }

  @override
  Future<void> clearAll() async {
    await isar.writeTxn(() async {
      await isar.skillSessionIsars.clear();
    });
  }
}
