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
  // Legacy / Global methods
  Future<void> saveCareerDNA(CareerDNA dna);
  Future<CareerDNA?> getCareerDNA();

  Future<void> saveRoadmap(Roadmap roadmap);
  Future<Roadmap?> getRoadmap();

  Future<void> saveChatState(List<Map<String, String>> history, String status);
  Future<Map<String, dynamic>> getChatState();

  Future<void> savePacingPreferences(PacingPreferences preferences);
  Future<PacingPreferences?> getPacingPreferences();

  // Multi-Session & Scoped Storage
  Future<List<ChatSession>> getChatSessions({String? feature, bool includeArchived = false}) async => [];
  Future<ChatSession?> getChatSession(String id) async => null;
  Future<void> saveChatSession(ChatSession session) async {}
  Future<ChatSession> forkSession(String sourceSessionId) async => ChatSession(
        id: 'session_${DateTime.now().millisecondsSinceEpoch}',
        feature: 'career_path',
        title: 'Forked Session',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
  Future<void> deleteChatSession(String id) async {}

  // Scoped Session Entities
  Future<void> saveRoadmapForSession(String sessionId, Roadmap roadmap) async => saveRoadmap(roadmap);
  Future<Roadmap?> getRoadmapForSession(String sessionId) async => getRoadmap();
  Future<void> saveCareerDNAForSession(String sessionId, CareerDNA dna) async => saveCareerDNA(dna);
  Future<CareerDNA?> getCareerDNAForSession(String sessionId) async => getCareerDNA();

  // Version Archives
  Future<List<PathVersion>> getPathVersions(String sessionId) async => [];
  Future<void> savePathVersion(PathVersion version) async {}

  Future<void> clearAll();
}
