import '../entities/career_dna.dart';
import '../entities/roadmap.dart';
import '../entities/pacing_preferences.dart';

abstract class StorageRepository {
  Future<void> saveCareerDNA(CareerDNA dna);
  Future<CareerDNA?> getCareerDNA();

  Future<void> saveRoadmap(Roadmap roadmap);
  Future<Roadmap?> getRoadmap();
  
  Future<void> saveChatState(List<Map<String, String>> history, String status);
  Future<Map<String, dynamic>> getChatState();

  Future<void> savePacingPreferences(PacingPreferences preferences);
  Future<PacingPreferences?> getPacingPreferences();
  
  Future<void> clearAll();
}
