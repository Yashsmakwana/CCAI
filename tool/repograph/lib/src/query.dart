import 'models.dart';
import 'graph.dart';

class NodeQueryResult {
  final RepoNode node;
  final List<String> dependents; // Nodes that depend on this node
  final List<String> owners; // Nodes that own this node
  final List<String> implementers; // Nodes that implement this node interface

  NodeQueryResult({
    required this.node,
    required this.dependents,
    required this.owners,
    required this.implementers,
  });

  Map<String, dynamic> toJson() {
    return {
      'node': node.toJson(),
      'relationships': {
        'dependents': dependents,
        'owners': owners,
        'implementers': implementers,
      }
    };
  }
}

class QueryEngine {
  final RepoGraph graph;

  QueryEngine(this.graph);

  /// Queries details for a specific node by [nodeName].
  NodeQueryResult? queryNode(String nodeName) {
    final node = graph.nodes[nodeName];
    if (node == null) return null;

    final dependents = <String>[];
    final owners = <String>[];
    final implementers = <String>[];

    for (final other in graph.nodes.values) {
      if (other.name == nodeName) continue;

      if (other.dependsOn.contains(nodeName)) {
        dependents.add(other.name);
      }
      if (other.owns.contains(nodeName)) {
        owners.add(other.name);
      }
      if (other.implements.contains(nodeName)) {
        implementers.add(other.name);
      }
    }

    return NodeQueryResult(
      node: node,
      dependents: dependents..sort(),
      owners: owners..sort(),
      implementers: implementers..sort(),
    );
  }

  /// Returns neighbor relations (upstream and downstream) for [nodeName].
  Map<String, List<String>>? getNeighbors(String nodeName) {
    final result = queryNode(nodeName);
    if (result == null) return null;

    return {
      'depends_on': result.node.dependsOn,
      'dependents': result.dependents,
      'owns': result.node.owns,
      'owners': result.owners,
      'implements': result.node.implements,
      'implementers': result.implementers,
    };
  }
}
