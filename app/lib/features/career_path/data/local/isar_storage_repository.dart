import 'dart:convert';
import 'package:isar/isar.dart';
import '../../domain/entities/career_dna.dart';
import '../../domain/entities/roadmap.dart';
import '../../domain/entities/pacing_preferences.dart';
import '../../domain/repositories/storage_repository.dart';
import 'models/career_dna_isar.dart';
import 'models/chat_history_isar.dart';
import 'models/roadmap_isar.dart';
import 'models/pacing_preferences_isar.dart';

class IsarStorageRepository implements StorageRepository {
  final Isar isar;

  IsarStorageRepository(this.isar);

  @override
  Future<void> saveCareerDNA(CareerDNA dna) async {
    final isarDna = CareerDnaIsar.fromEntity(dna);
    // Keep only one DNA record for MVP
    isarDna.id = 1;
    await isar.writeTxn(() async {
      await isar.careerDnaIsars.put(isarDna);
    });
  }

  @override
  Future<CareerDNA?> getCareerDNA() async {
    final isarDna = await isar.careerDnaIsars.get(1);
    return isarDna?.toEntity();
  }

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
  Future<void> saveRoadmap(Roadmap roadmap) async {
    final isarRoadmap = RoadmapIsar.fromEntity(roadmap);
    isarRoadmap.id = _fastHash(roadmap.id);
    await isar.writeTxn(() async {
      await isar.roadmapIsars.put(isarRoadmap);
    });
  }

  @override
  Future<Roadmap?> getRoadmap() async {
    final isarRoadmaps = await isar.roadmapIsars.where().findAll();
    if (isarRoadmaps.isEmpty) return null;
    return isarRoadmaps.last.toEntity();
  }

  @override
  Future<void> saveChatState(List<Map<String, String>> history, String status) async {
    final flatList = ChatSerialization.serialize(history);
    final isarHistory = ChatHistoryIsar()..id = 1..messages = flatList..status = status;
    
    await isar.writeTxn(() async {
      await isar.chatHistoryIsars.put(isarHistory);
    });
  }

  @override
  Future<Map<String, dynamic>> getChatState() async {
    final isarHistory = await isar.chatHistoryIsars.get(1);
    if (isarHistory == null || isarHistory.messages == null) return {'history': <Map<String, String>>[], 'status': 'interviewing'};
    
    final history = ChatSerialization.deserialize(isarHistory.messages!);
    return {'history': history, 'status': isarHistory.status};
  }

  @override
  Future<void> savePacingPreferences(PacingPreferences preferences) async {
    final isarPreferences = PacingPreferencesIsar.fromEntity(preferences);
    isarPreferences.id = 1;
    await isar.writeTxn(() async {
      await isar.pacingPreferencesIsars.put(isarPreferences);
    });
  }

  @override
  Future<PacingPreferences?> getPacingPreferences() async {
    final isarPreferences = await isar.pacingPreferencesIsars.get(1);
    return isarPreferences?.toEntity();
  }

  @override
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
        // Fallback for backward compatibility with old pipe-separated format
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
