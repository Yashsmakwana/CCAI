import 'roadmap_stage.dart';

/// @repograph
/// version: 1
/// node: Roadmap
/// type: entity
/// depends_on: []
/// owns: []
/// @end
class Roadmap {
  final String id;
  final String generatedForRole;
  final String title;
  final String summary;
  final String estimatedDuration;
  final List<RoadmapStage> stages;
  final String? researchPolicy;
  final int structuralVersion;

  const Roadmap({
    required this.id,
    required this.generatedForRole,
    required this.title,
    required this.summary,
    required this.estimatedDuration,
    this.stages = const [],
    this.researchPolicy,
    this.structuralVersion = 1,
  });

  Roadmap copyWith({
    String? id,
    String? generatedForRole,
    String? title,
    String? summary,
    String? estimatedDuration,
    List<RoadmapStage>? stages,
    String? researchPolicy,
    int? structuralVersion,
  }) {
    return Roadmap(
      id: id ?? this.id,
      generatedForRole: generatedForRole ?? this.generatedForRole,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      stages: stages ?? this.stages,
      researchPolicy: researchPolicy ?? this.researchPolicy,
      structuralVersion: structuralVersion ?? this.structuralVersion,
    );
  }
}
