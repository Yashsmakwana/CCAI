import 'package:isar/isar.dart';
import '../../../domain/entities/roadmap_node.dart';

part 'roadmap_node_isar.g.dart';

@embedded
class RoadmapNodeIsar {
  String? nodeId;
  String? title;
  String? summary;
  bool? isUnlocked;
  bool? isCompleted;
  String? deepDetail;
  List<String>? tasks;

  static RoadmapNodeIsar fromEntity(RoadmapNode entity) {
    return RoadmapNodeIsar()
      ..nodeId = entity.id
      ..title = entity.title
      ..summary = entity.summary
      ..isUnlocked = entity.isUnlocked
      ..isCompleted = entity.isCompleted
      ..deepDetail = entity.deepDetail
      ..tasks = entity.tasks;
  }

  RoadmapNode toEntity() {
    return RoadmapNode(
      id: nodeId ?? '',
      title: title ?? '',
      summary: summary ?? '',
      isUnlocked: isUnlocked ?? false,
      isCompleted: isCompleted ?? false,
      deepDetail: deepDetail,
      tasks: tasks ?? [],
    );
  }
}
