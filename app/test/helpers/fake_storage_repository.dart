import 'package:careercraft/features/career_path/domain/entities/career_dna.dart';
import 'package:careercraft/features/career_path/domain/entities/roadmap.dart';
import 'package:careercraft/features/career_path/domain/entities/pacing_preferences.dart';
import 'package:careercraft/features/career_path/domain/repositories/storage_repository.dart';

class FakeStorageRepository implements StorageRepository {
  CareerDNA? _dna;
  Roadmap? _roadmap;
  PacingPreferences? _preferences;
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
  Future<void> clearAll() async {
    _dna = null;
    _roadmap = null;
    _preferences = null;
    _history = [];
  }
}
