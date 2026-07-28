import 'package:isar/isar.dart';
import '../../../domain/entities/roadmap.dart';
import 'roadmap_stage_isar.dart';
import 'roadmap_node_isar.dart';
import 'learning_resource_isar.dart';

part 'roadmap_isar.g.dart';

/// @repograph
/// version: 1
/// node: RoadmapIsar
/// type: model
/// depends_on:
///   - Roadmap
/// owns: []
/// @end
@collection
class RoadmapIsar {
  Id id = 1;
  
  String? roadmapId;
  String? generatedForRole;
  String? title;
  String? summary;
  String? estimatedDuration;
  List<RoadmapStageIsar>? stages;
  String? researchPolicy;
  int? structuralVersion;

  static RoadmapIsar fromEntity(Roadmap roadmap) {
    return RoadmapIsar()
      ..roadmapId = roadmap.id
      ..generatedForRole = roadmap.generatedForRole
      ..title = roadmap.title
      ..summary = roadmap.summary
      ..estimatedDuration = roadmap.estimatedDuration
      ..stages = roadmap.stages.map(RoadmapStageIsar.fromEntity).toList()
      ..researchPolicy = roadmap.researchPolicy
      ..structuralVersion = roadmap.structuralVersion;
  }

  Roadmap toEntity() {
    return Roadmap(
      id: roadmapId ?? '',
      generatedForRole: generatedForRole ?? '',
      title: title ?? '',
      summary: summary ?? '',
      estimatedDuration: estimatedDuration ?? '',
      stages: stages?.map((stage) => stage.toEntity()).toList() ?? [],
      researchPolicy: researchPolicy,
      structuralVersion: structuralVersion ?? 1,
    );
  }
}
