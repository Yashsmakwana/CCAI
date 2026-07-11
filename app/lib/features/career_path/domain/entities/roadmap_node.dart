class RoadmapNode {
  final String id;
  final String title;
  final String summary;
  final bool isUnlocked;
  final bool isCompleted;
  
  // Expanded details (populated later)
  final String? deepDetail;
  final List<String> tasks;
  
  RoadmapNode({
    required this.id,
    required this.title,
    required this.summary,
    this.isUnlocked = false,
    this.isCompleted = false,
    this.deepDetail,
    this.tasks = const [],
  });

  RoadmapNode copyWith({
    String? id,
    String? title,
    String? summary,
    bool? isUnlocked,
    bool? isCompleted,
    String? deepDetail,
    List<String>? tasks,
  }) {
    return RoadmapNode(
      id: id ?? this.id,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      isCompleted: isCompleted ?? this.isCompleted,
      deepDetail: deepDetail ?? this.deepDetail,
      tasks: tasks ?? this.tasks,
    );
  }
}
