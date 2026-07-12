import 'roadmap_stage.dart';

class Roadmap {
  final String id;
  final String generatedForRole;
  final String title;
  final String summary;
  final String estimatedDuration;
  final List<RoadmapStage> stages;

  const Roadmap({
    required this.id,
    required this.generatedForRole,
    required this.title,
    required this.summary,
    required this.estimatedDuration,
    this.stages = const [],
  });

  Roadmap copyWith({
    String? id,
    String? generatedForRole,
    String? title,
    String? summary,
    String? estimatedDuration,
    List<RoadmapStage>? stages,
  }) {
    return Roadmap(
      id: id ?? this.id,
      generatedForRole: generatedForRole ?? this.generatedForRole,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      stages: stages ?? this.stages,
    );
  }
}
