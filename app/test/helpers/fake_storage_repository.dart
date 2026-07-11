import 'package:careercraft/features/career_path/domain/entities/career_dna.dart';
import 'package:careercraft/features/career_path/domain/entities/roadmap.dart';
import 'package:careercraft/features/career_path/domain/repositories/storage_repository.dart';

class FakeStorageRepository implements StorageRepository {
  CareerDNA? _dna;
  Roadmap? _roadmap;
  List<Map<String, String>> _history = [];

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

  @override
  Future<void> saveChatHistory(List<Map<String, String>> history) async {
    _history = List.from(history);
  }

  @override
  Future<List<Map<String, String>>> getChatHistory() async {
    return _history;
  }

  @override
  Future<void> clearAll() async {
    _dna = null;
    _roadmap = null;
    _history = [];
  }
}
