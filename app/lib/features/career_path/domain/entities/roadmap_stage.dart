import 'roadmap_node.dart';

class RoadmapStage {
  final String id;
  final String title;
  final String objective;
  final List<RoadmapNode> nodes;

  const RoadmapStage({
    required this.id,
    required this.title,
    required this.objective,
    required this.nodes,
  });

  RoadmapStage copyWith({
    String? id,
    String? title,
    String? objective,
    List<RoadmapNode>? nodes,
  }) {
    return RoadmapStage(
      id: id ?? this.id,
      title: title ?? this.title,
      objective: objective ?? this.objective,
      nodes: nodes ?? this.nodes,
    );
  }
}
