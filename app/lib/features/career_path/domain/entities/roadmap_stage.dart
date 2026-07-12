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
}
