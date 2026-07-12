class RoadmapNode {
  final String id;
  final String title;
  final String briefDescription;
  final String whyThisMatters;
  final String estimatedDuration;
  final List<String> skillTags;
  final List<String> prerequisiteIds;
  final bool isUnlocked;
  final bool isCompleted;
  
  // Expanded details (populated later)
  final String? deepDetail;
  final List<String> tasks;
  
  RoadmapNode({
    required this.id,
    required this.title,
    required this.briefDescription,
    required this.whyThisMatters,
    required this.estimatedDuration,
    this.skillTags = const [],
    this.prerequisiteIds = const [],
    this.isUnlocked = false,
    this.isCompleted = false,
    this.deepDetail,
    this.tasks = const [],
  });

  RoadmapNode copyWith({
    String? id,
    String? title,
    String? briefDescription,
    String? whyThisMatters,
    String? estimatedDuration,
    List<String>? skillTags,
    List<String>? prerequisiteIds,
    bool? isUnlocked,
    bool? isCompleted,
    String? deepDetail,
    List<String>? tasks,
  }) {
    return RoadmapNode(
      id: id ?? this.id,
      title: title ?? this.title,
      briefDescription: briefDescription ?? this.briefDescription,
      whyThisMatters: whyThisMatters ?? this.whyThisMatters,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      skillTags: skillTags ?? this.skillTags,
      prerequisiteIds: prerequisiteIds ?? this.prerequisiteIds,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      isCompleted: isCompleted ?? this.isCompleted,
      deepDetail: deepDetail ?? this.deepDetail,
      tasks: tasks ?? this.tasks,
    );
  }
}
