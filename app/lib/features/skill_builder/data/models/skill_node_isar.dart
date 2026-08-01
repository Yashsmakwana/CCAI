import 'package:isar/isar.dart';
import '../../domain/entities/node_state.dart';
import '../../domain/entities/skill_node.dart';
import 'skill_resource_isar.dart';
import 'skill_quiz_question_isar.dart';

part 'skill_node_isar.g.dart';

/// Isar embedded model for [SkillNode].
///
/// Stored as an @embedded object inside [SkillRoadmapIsar].
/// Maps preserve string keys and values via parallel key/value lists,
/// following the established pattern in [RoadmapNodeIsar].
@embedded
class SkillNodeIsar {
  String? nodeId;
  String? title;
  String? description;
  int? estimatedHours;
  String? state;
  List<String>? prerequisiteIds;
  List<SkillResourceIsar>? resources;
  List<String>? keyTopics;
  List<SkillQuizQuestionIsar>? quizQuestions;

  static SkillNodeIsar fromEntity(SkillNode entity) {
    return SkillNodeIsar()
      ..nodeId = entity.id
      ..title = entity.title
      ..description = entity.description
      ..estimatedHours = entity.estimatedHours
      ..state = entity.state.name
      ..prerequisiteIds = List<String>.from(entity.prerequisiteIds)
      ..resources = entity.resources.map(SkillResourceIsar.fromEntity).toList()
      ..keyTopics = List<String>.from(entity.keyTopics)
      ..quizQuestions =
          entity.quizQuestions.map(SkillQuizQuestionIsar.fromEntity).toList();
  }

  SkillNode toEntity() {
    return SkillNode(
      id: nodeId ?? '',
      title: title ?? '',
      description: description ?? '',
      estimatedHours: estimatedHours ?? 0,
      state: NodeState.fromString(state),
      prerequisiteIds: prerequisiteIds ?? const [],
      resources: resources?.map((r) => r.toEntity()).toList() ?? const [],
      keyTopics: keyTopics ?? const [],
      quizQuestions:
          quizQuestions?.map((q) => q.toEntity()).toList() ?? const [],
    );
  }
}
