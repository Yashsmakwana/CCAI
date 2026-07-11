import '../entities/career_dna.dart';
import '../entities/roadmap.dart';

abstract class StorageRepository {
  Future<void> saveCareerDNA(CareerDNA dna);
  Future<CareerDNA?> getCareerDNA();

  Future<void> saveRoadmap(Roadmap roadmap);
  Future<Roadmap?> getRoadmap();
  
  Future<void> saveChatHistory(List<Map<String, String>> history);
  Future<List<Map<String, String>>> getChatHistory();
  
  Future<void> clearAll();
}
