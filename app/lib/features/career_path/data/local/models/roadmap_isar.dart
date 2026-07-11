import 'package:isar/isar.dart';
import '../../../domain/entities/roadmap.dart';
import 'roadmap_node_isar.dart';

part 'roadmap_isar.g.dart';

@collection
class RoadmapIsar {
  Id id = 1;
  
  String? roadmapId;
  String? generatedForRole;
  List<RoadmapNodeIsar>? nodes;

  static RoadmapIsar fromEntity(Roadmap roadmap) {
    return RoadmapIsar()
      ..roadmapId = roadmap.id
      ..generatedForRole = roadmap.generatedForRole
      ..nodes = roadmap.nodes.map((n) => RoadmapNodeIsar.fromEntity(n)).toList();
  }

  Roadmap toEntity() {
    return Roadmap(
      id: roadmapId ?? '',
      generatedForRole: generatedForRole ?? '',
      nodes: nodes?.map((n) => n.toEntity()).toList() ?? [],
    );
  }
}
