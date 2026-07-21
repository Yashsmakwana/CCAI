import 'models.dart';
import 'graph.dart';
import 'query.dart';

class ImpactAnalysisResult {
  final String targetNode;
  final List<String> directImpact;
  final List<String> indirectImpact;
  final int totalImpactedCount;

  ImpactAnalysisResult({
    required this.targetNode,
    required this.directImpact,
    required this.indirectImpact,
    required this.totalImpactedCount,
  });

  Map<String, dynamic> toJson() {
    return {
      'target_node': targetNode,
      'direct_impact': directImpact,
      'indirect_impact': indirectImpact,
      'total_impacted_count': totalImpactedCount,
    };
  }
}

class ImpactAnalyzer {
  final RepoGraph graph;
  final QueryEngine queryEngine;

  ImpactAnalyzer(this.graph) : queryEngine = QueryEngine(graph);

  /// Calculates the full blast radius / impact graph if [targetNode] is changed or broken.
  ImpactAnalysisResult? analyzeImpact(String targetNode) {
    if (!graph.nodes.containsKey(targetNode)) return null;

    final directSet = <String>{};
    final allImpacted = <String>{};
    final queue = <String>[targetNode];
    final visited = <String>{targetNode};

    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      final query = queryEngine.queryNode(current);
      if (query == null) continue;

      // Dependents, owners, and implementers are impacted by changes to current
      final affectedNodes = {
        ...query.dependents,
        ...query.owners,
        ...query.implementers,
      };

      for (final affected in affectedNodes) {
        if (current == targetNode) {
          directSet.add(affected);
        }
        allImpacted.add(affected);

        if (!visited.contains(affected)) {
          visited.add(affected);
          queue.add(affected);
        }
      }
    }

    final indirectSet = allImpacted.difference(directSet);

    return ImpactAnalysisResult(
      targetNode: targetNode,
      directImpact: directSet.toList()..sort(),
      indirectImpact: indirectSet.toList()..sort(),
      totalImpactedCount: allImpacted.length,
    );
  }
}
