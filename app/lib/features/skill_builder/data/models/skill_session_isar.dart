import 'package:isar/isar.dart';
import '../../domain/entities/skill_session.dart';
import '../../domain/entities/skill_roadmap.dart';
import 'skill_node_isar.dart';
import 'skill_quiz_question_isar.dart';
import 'skill_resource_isar.dart';
import 'skill_roadmap_isar.dart';

part 'skill_session_isar.g.dart';

/// Isar @collection model for [SkillSession].
///
/// - [id] is derived via `_fastHash(sessionId)` for O(1) lookup by session ID.
/// - [sessionId] carries a unique string index for secondary-key resolution.
/// - The nested [SkillRoadmap] is stored via an @embedded [SkillRoadmapIsar].
@collection
class SkillSessionIsar {
  /// Isar integer primary key — set via `_fastHash(sessionId)`.
  Id id = Isar.autoIncrement;

  /// The domain-level string session ID.
  @Index(unique: true, replace: true)
  String? sessionId;

  String? title;
  String? targetRole;
  int? weeklyHourBudget;
  String? experienceLevel;
  bool? webSearchEnabled;

  /// Embedded roadmap snapshot — null until roadmap is generated.
  SkillRoadmapIsar? roadmap;

  DateTime? createdAt;
  DateTime? updatedAt;

  static SkillSessionIsar fromEntity(SkillSession entity, Id isarId) {
    return SkillSessionIsar()
      ..id = isarId
      ..sessionId = entity.id
      ..title = entity.title
      ..targetRole = entity.targetRole
      ..weeklyHourBudget = entity.weeklyHourBudget
      ..experienceLevel = entity.experienceLevel
      ..webSearchEnabled = entity.webSearchEnabled
      ..roadmap = entity.roadmap != null
          ? SkillRoadmapIsar.fromEntity(entity.roadmap!)
          : null
      ..createdAt = entity.createdAt
      ..updatedAt = entity.updatedAt;
  }

  SkillSession toEntity() {
    return SkillSession(
      id: sessionId ?? '',
      title: title ?? '',
      targetRole: targetRole ?? '',
      weeklyHourBudget: weeklyHourBudget ?? 5,
      experienceLevel: experienceLevel ?? 'Intermediate',
      webSearchEnabled: webSearchEnabled ?? true,
      roadmap: roadmap?.toEntity(),
      createdAt: createdAt ?? DateTime.now(),
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
