import 'package:isar/isar.dart';
import '../../../domain/entities/roadmap_stage.dart';
import 'roadmap_node_isar.dart';

part 'roadmap_stage_isar.g.dart';

@embedded
class RoadmapStageIsar {
  String? stageId;
  String? title;
  String? objective;
  List<RoadmapNodeIsar>? nodes;

  static RoadmapStageIsar fromEntity(RoadmapStage stage) {
    return RoadmapStageIsar()
      ..stageId = stage.id
      ..title = stage.title
      ..objective = stage.objective
      ..nodes = stage.nodes.map(RoadmapNodeIsar.fromEntity).toList();
  }

  RoadmapStage toEntity() {
    return RoadmapStage(
      id: stageId ?? '',
      title: title ?? '',
      objective: objective ?? '',
      nodes: nodes?.map((node) => node.toEntity()).toList() ?? [],
    );
  }
}
