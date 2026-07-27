import '../graph.dart';
import '../query.dart';
import 'layer_analyzer.dart';

class ImpactAnalysisResult {
  final String targetNode;
  final List<String> directImpact;
  final List<String> indirectImpact;
  final int totalImpactedCount;
  final List<String> ownershipImpact;
  final List<String> architecturalBoundariesCrossed;

  ImpactAnalysisResult({
    required this.targetNode,
    required this.directImpact,
    required this.indirectImpact,
    required this.totalImpactedCount,
    required this.ownershipImpact,
    required this.architecturalBoundariesCrossed,
  });

  Map<String, dynamic> toJson() {
    return {
      'target_node': targetNode,
      'direct_impact': directImpact,
      'indirect_impact': indirectImpact,
      'total_impacted_count': totalImpactedCount,
      'ownership_impact': ownershipImpact,
      'architectural_boundaries_crossed': architecturalBoundariesCrossed,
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

    final layerAnalyzer = LayerAnalyzer(graph);
    final layerResult = layerAnalyzer.analyze();
    final nodeLayers = layerResult.nodeLayers;

    final directSet = <String>{};
    final allImpacted = <String>{};
    final ownershipSet = <String>{};
    final boundariesCrossedSet = <String>{};

    final queue = <String>[targetNode];
    final visited = <String>{targetNode};

    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      final query = queryEngine.queryNode(current);
      if (query == null) continue;

      final currentLayer = nodeLayers[current] ?? 'unassigned';

      // Owners specifically affect ownership impact
      for (final owner in query.owners) {
        ownershipSet.add(owner);
      }

      // Dependents, owners, and implementers are impacted by changes to current
      final affectedNodes = {
        ...query.dependents,
        ...query.owners,
        ...query.implementers,
      };

      for (final affected in affectedNodes) {
        final affectedLayer = nodeLayers[affected] ?? 'unassigned';

        if (currentLayer != affectedLayer && currentLayer != 'unassigned' && affectedLayer != 'unassigned') {
          boundariesCrossedSet.add('$currentLayer -> $affectedLayer');
        }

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

    final sortedDirect = directSet.toList()..sort();
    final sortedIndirect = indirectSet.toList()..sort();
    final sortedOwnership = ownershipSet.toList()..sort();
    final sortedBoundaries = boundariesCrossedSet.toList()..sort();

    return ImpactAnalysisResult(
      targetNode: targetNode,
      directImpact: sortedDirect,
      indirectImpact: sortedIndirect,
      totalImpactedCount: allImpacted.length,
      ownershipImpact: sortedOwnership,
      architecturalBoundariesCrossed: sortedBoundaries,
    );
  }
}
