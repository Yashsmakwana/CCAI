class RoadmapDraft {
  final String title;
  final String summary;
  final String estimatedDuration;
  final List<RoadmapStageDraft> stages;

  const RoadmapDraft({
    required this.title,
    required this.summary,
    required this.estimatedDuration,
    required this.stages,
  });
}

class RoadmapStageDraft {
  final String title;
  final String objective;
  final List<RoadmapNodeDraft> nodes;

  const RoadmapStageDraft({
    required this.title,
    required this.objective,
    required this.nodes,
  });
}

class RoadmapNodeDraft {
  final String title;
  final String briefDescription;
  final String whyThisMatters;
  final String estimatedDuration;
  final List<String> skillTags;
  final List<String> prerequisiteReferences;

  const RoadmapNodeDraft({
    required this.title,
    required this.briefDescription,
    required this.whyThisMatters,
    required this.estimatedDuration,
    required this.skillTags,
    required this.prerequisiteReferences,
  });
}
