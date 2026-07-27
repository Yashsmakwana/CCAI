import 'graph.dart';
import 'models.dart';
import 'analyzers/dependency_analyzer.dart';
import 'analyzers/ownership_analyzer.dart';
import 'analyzers/layer_analyzer.dart';
import 'analyzers/invariant_analyzer.dart';
import 'analyzers/hotspot_analyzer.dart';

class RepositoryHealthReport {
  final Map<String, dynamic> architectureSummary;
  final Map<String, dynamic> layerDistribution;
  final Map<String, dynamic> ownershipStatistics;
  final Map<String, dynamic> dependencyStatistics;
  final Map<String, dynamic> hotspots;
  final Map<String, dynamic> invariants;
  final List<String> warnings;
  final List<String> suggestedImprovements;

  RepositoryHealthReport({
    required this.architectureSummary,
    required this.layerDistribution,
    required this.ownershipStatistics,
    required this.dependencyStatistics,
    required this.hotspots,
    required this.invariants,
    required this.warnings,
    required this.suggestedImprovements,
  });

  factory RepositoryHealthReport.generate(RepoGraph graph, [List<ValidationWarning>? graphWarnings]) {
    final depResult = DependencyAnalyzer(graph).analyze();
    final ownResult = OwnershipAnalyzer(graph).analyze();
    final layerResult = LayerAnalyzer(graph).analyze();
    final invResult = InvariantAnalyzer(graph).analyze();
    final hotspotResult = HotspotAnalyzer(graph).analyze();

    final totalNodes = graph.nodes.length;
    final totalEdges = depResult.totalDependencies;
    final possibleEdges = totalNodes > 1 ? totalNodes * (totalNodes - 1) : 1;
    final density = totalNodes > 1 ? double.parse((totalEdges / possibleEdges).toStringAsFixed(3)) : 0.0;

    // Calculate Health Score (100 base - penalties)
    double score = 100.0;
    score -= depResult.cycles.length * 15.0;
    score -= ownResult.ownershipCycles.length * 15.0;
    score -= layerResult.violations.length * 10.0;
    score -= invResult.violations.length * 10.0;
    score -= ownResult.duplicatedOwnership.length * 5.0;
    score -= ownResult.orphanNodes.length * 2.0;
    if (score < 0.0) score = 0.0;
    if (score > 100.0) score = 100.0;
    final healthScore = double.parse(score.toStringAsFixed(1));

    final archSummary = {
      'total_nodes': totalNodes,
      'total_edges': totalEdges,
      'graph_density': density,
      'health_score': healthScore,
    };

    final layerDist = {
      'layer_counts': layerResult.layerDistribution,
      'layer_violations_count': layerResult.violations.length,
      'violations': layerResult.violations.map((v) => v.toJson()).toList(),
    };

    final ownStats = {
      'total_owned_nodes': ownResult.totalOwnedNodes,
      'orphan_count': ownResult.orphanNodes.length,
      'duplicated_ownership_count': ownResult.duplicatedOwnership.length,
      'ownership_cycles_count': ownResult.ownershipCycles.length,
      'ownership_status': (ownResult.ownershipCycles.isNotEmpty || ownResult.duplicatedOwnership.isNotEmpty) ? 'error' : (ownResult.orphanNodes.isNotEmpty ? 'warning' : 'healthy'),
    };

    final depStats = {
      'total_dependencies': depResult.totalDependencies,
      'average_dependency_depth': depResult.averageDependencyDepth,
      'max_dependency_depth': depResult.maxDependencyDepth,
      'dependency_cycles_count': depResult.cycles.length,
      'scc_count': depResult.stronglyConnectedComponents.length,
    };

    final hotspotSummary = {
      'bottleneck_count': hotspotResult.bottleneckNodes.length,
      'unstable_dependencies_count': hotspotResult.unstableDependencies.length,
      'single_points_of_failure_count': hotspotResult.singlePointsOfFailure.length,
      'top_hotspots': hotspotResult.hotspots.take(5).map((h) => h.toJson()).toList(),
    };

    final invSummary = {
      'evaluated_count': invResult.evaluatedInvariantsCount,
      'violations_count': invResult.violations.length,
      'violations': invResult.violations.map((v) => v.toJson()).toList(),
      'status': invResult.status,
    };

    final warningList = <String>[];
    if (graphWarnings != null) {
      for (final w in graphWarnings) {
        warningList.add(w.toString());
      }
    }
    for (final orphan in ownResult.orphanNodes) {
      warningList.add('Orphan node detected: "$orphan" has no owners and owns no components.');
    }

    final suggestions = <String>[];
    if (depResult.cycles.isNotEmpty) {
      suggestions.add('Break dependency cycles: found ${depResult.cycles.length} cycle(s) in the graph.');
    }
    if (layerResult.violations.isNotEmpty) {
      suggestions.add('Fix architectural layer violations: found ${layerResult.violations.length} violation(s).');
    }
    if (invResult.violations.isNotEmpty) {
      suggestions.add('Resolve invariant rule violations: found ${invResult.violations.length} failure(s).');
    }
    if (ownResult.ownershipCycles.isNotEmpty) {
      suggestions.add('Fix circular ownership hierarchy between components.');
    }
    if (ownResult.duplicatedOwnership.isNotEmpty) {
      suggestions.add('Resolve duplicated ownership: ${ownResult.duplicatedOwnership.length} component(s) are owned by multiple parents.');
    }
    if (ownResult.orphanNodes.isNotEmpty) {
      suggestions.add('Assign ownership or review orphan components: ${ownResult.orphanNodes.length} unowned standalone node(s) found.');
    }
    if (hotspotResult.bottleneckNodes.isNotEmpty) {
      suggestions.add('Refactor high-coupling bottleneck nodes (${hotspotResult.bottleneckNodes.join(", ")}).');
    }
    if (hotspotResult.singlePointsOfFailure.isNotEmpty) {
      suggestions.add('Add redundant implementations or abstractions for single points of failure (${hotspotResult.singlePointsOfFailure.join(", ")}).');
    }
    if (suggestions.isEmpty) {
      suggestions.add('Maintain current clean architecture; all health checks passed.');
    }

    return RepositoryHealthReport(
      architectureSummary: archSummary,
      layerDistribution: layerDist,
      ownershipStatistics: ownStats,
      dependencyStatistics: depStats,
      hotspots: hotspotSummary,
      invariants: invSummary,
      warnings: warningList,
      suggestedImprovements: suggestions,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'architecture_summary': architectureSummary,
      'layer_distribution': layerDistribution,
      'ownership_statistics': ownershipStatistics,
      'dependency_statistics': dependencyStatistics,
      'hotspots': hotspots,
      'invariants': invariants,
      'warnings': warnings,
      'suggested_improvements': suggestedImprovements,
    };
  }
}
