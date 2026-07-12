import 'package:isar/isar.dart';
import '../../../domain/entities/roadmap_node.dart';

part 'roadmap_node_isar.g.dart';

@embedded
class RoadmapNodeIsar {
  String? nodeId;
  String? title;
  String? briefDescription;
  String? whyThisMatters;
  String? estimatedDuration;
  List<String>? skillTags;
  List<String>? prerequisiteIds;
  bool? isUnlocked;
  bool? isCompleted;
  String? deepDetail;
  List<String>? tasks;

  static RoadmapNodeIsar fromEntity(RoadmapNode entity) {
    return RoadmapNodeIsar()
      ..nodeId = entity.id
      ..title = entity.title
      ..briefDescription = entity.briefDescription
      ..whyThisMatters = entity.whyThisMatters
      ..estimatedDuration = entity.estimatedDuration
      ..skillTags = entity.skillTags
      ..prerequisiteIds = entity.prerequisiteIds
      ..isUnlocked = entity.isUnlocked
      ..isCompleted = entity.isCompleted
      ..deepDetail = entity.deepDetail
      ..tasks = entity.tasks;
  }

  RoadmapNode toEntity() {
    return RoadmapNode(
      id: nodeId ?? '',
      title: title ?? '',
      briefDescription: briefDescription ?? '',
      whyThisMatters: whyThisMatters ?? '',
      estimatedDuration: estimatedDuration ?? '',
      skillTags: skillTags ?? [],
      prerequisiteIds: prerequisiteIds ?? [],
      isUnlocked: isUnlocked ?? false,
      isCompleted: isCompleted ?? false,
      deepDetail: deepDetail,
      tasks: tasks ?? [],
    );
  }
}
