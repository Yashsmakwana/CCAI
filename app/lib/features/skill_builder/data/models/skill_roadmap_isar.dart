import 'package:isar/isar.dart';
import '../../domain/entities/skill_roadmap.dart';
import '../../domain/entities/skill_node.dart';
import 'skill_node_isar.dart';

part 'skill_roadmap_isar.g.dart';

/// Isar embedded model for [SkillRoadmap].
///
/// The [nodes] map (String → SkillNode) is serialized as two parallel lists:
/// [nodeKeys] (node IDs) and [nodeValues] (embedded [SkillNodeIsar] objects),
/// following the established pattern in [RoadmapNodeIsar] for Map serialization.
@embedded
class SkillRoadmapIsar {
  String? roadmapId;
  String? sessionId;
  String? targetSkill;
  String? targetRole;
  List<String>? nodeKeys;
  List<SkillNodeIsar>? nodeValues;
  DateTime? createdAt;
  DateTime? updatedAt;

  static SkillRoadmapIsar fromEntity(SkillRoadmap entity) {
    return SkillRoadmapIsar()
      ..roadmapId = entity.id
      ..sessionId = entity.sessionId
      ..targetSkill = entity.targetSkill
      ..targetRole = entity.targetRole
      ..nodeKeys = entity.nodes.keys.toList()
      ..nodeValues =
          entity.nodes.values.map(SkillNodeIsar.fromEntity).toList()
      ..createdAt = entity.createdAt
      ..updatedAt = entity.updatedAt;
  }

  SkillRoadmap toEntity() {
    final Map<String, SkillNode> nodesMap = {};
    if (nodeKeys != null && nodeValues != null) {
      final len = nodeKeys!.length < nodeValues!.length
          ? nodeKeys!.length
          : nodeValues!.length;
      for (var i = 0; i < len; i++) {
        nodesMap[nodeKeys![i]] = nodeValues![i].toEntity();
      }
    }
    return SkillRoadmap(
      id: roadmapId ?? '',
      sessionId: sessionId ?? '',
      targetSkill: targetSkill ?? '',
      targetRole: targetRole ?? '',
      nodes: nodesMap,
      createdAt: createdAt ?? DateTime.now(),
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
