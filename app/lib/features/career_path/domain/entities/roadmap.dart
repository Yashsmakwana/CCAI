import 'roadmap_node.dart';

class Roadmap {
  final String id;
  final String generatedForRole;
  final List<RoadmapNode> nodes;

  Roadmap({
    required this.id,
    required this.generatedForRole,
    this.nodes = const [],
  });

  Roadmap copyWith({
    String? id,
    String? generatedForRole,
    List<RoadmapNode>? nodes,
  }) {
    return Roadmap(
      id: id ?? this.id,
      generatedForRole: generatedForRole ?? this.generatedForRole,
      nodes: nodes ?? this.nodes,
    );
  }
}
