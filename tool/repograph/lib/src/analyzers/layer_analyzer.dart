import '../graph.dart';
import '../models.dart';

class LayerViolation {
  final String fromNode;
  final String toNode;
  final String fromLayer;
  final String toLayer;
  final String ruleViolated;
  final String message;

  LayerViolation({
    required this.fromNode,
    required this.toNode,
    required this.fromLayer,
    required this.toLayer,
    required this.ruleViolated,
    required this.message,
  });

  Map<String, dynamic> toJson() {
    return {
      'from_node': fromNode,
      'to_node': toNode,
      'from_layer': fromLayer,
      'to_layer': toLayer,
      'rule_violated': ruleViolated,
      'message': message,
    };
  }
}

class LayerAnalysisResult {
  final Map<String, int> layerDistribution;
  final Map<String, String> nodeLayers;
  final List<LayerViolation> violations;
  final List<List<String>> circularLayerDependencies;

  LayerAnalysisResult({
    required this.layerDistribution,
    required this.nodeLayers,
    required this.violations,
    required this.circularLayerDependencies,
  });

  Map<String, dynamic> toJson() {
    return {
      'layer_distribution': layerDistribution,
      'node_layers': nodeLayers,
      'violations': violations.map((v) => v.toJson()).toList(),
      'circular_layer_dependencies': circularLayerDependencies,
    };
  }
}

class LayerAnalyzer {
  final RepoGraph graph;

  static const Map<String, int> defaultLayerRanks = {
    'core': 0,
    'domain': 1,
    'data': 2,
    'application': 3,
    'presentation': 4,
  };

  LayerAnalyzer(this.graph);

  LayerAnalysisResult analyze() {
    final nodes = graph.nodes;
    final nodeLayers = <String, String>{};
    final layerDistribution = <String, int>{
      'presentation': 0,
      'application': 0,
      'domain': 0,
      'data': 0,
      'core': 0,
      'unassigned': 0,
    };

    for (final entry in nodes.entries) {
      final layer = _inferLayer(entry.value);
      nodeLayers[entry.key] = layer;
      layerDistribution[layer] = (layerDistribution[layer] ?? 0) + 1;
    }

    final violations = <LayerViolation>[];
    final layerAdjacency = <String, Set<String>>{};

    for (final entry in nodes.entries) {
      final fromNode = entry.key;
      final fromLayer = nodeLayers[fromNode]!;
      final targets = {...entry.value.dependsOn, ...entry.value.implements};

      for (final toNode in targets) {
        final toLayer = nodeLayers[toNode] ?? 'unassigned';
        if (fromLayer != 'unassigned' && toLayer != 'unassigned') {
          layerAdjacency.putIfAbsent(fromLayer, () => <String>{}).add(toLayer);
        }

        // Validate layer directional rules
        final violation = _checkViolation(fromNode, toNode, fromLayer, toLayer);
        if (violation != null) {
          violations.add(violation);
        }
      }
    }

    final circularLayerDeps = _detectLayerCycles(layerAdjacency);

    return LayerAnalysisResult(
      layerDistribution: layerDistribution,
      nodeLayers: nodeLayers,
      violations: violations,
      circularLayerDependencies: circularLayerDeps,
    );
  }

  String _inferLayer(RepoNode node) {
    // 1. Tags check
    for (final tag in node.tags) {
      final lowerTag = tag.toLowerCase();
      if (lowerTag.startsWith('layer:')) {
        return lowerTag.substring(6).trim();
      }
      if (defaultLayerRanks.containsKey(lowerTag)) {
        return lowerTag;
      }
    }

    // 2. Type check
    final lowerType = node.type.toLowerCase();
    switch (lowerType) {
      case 'ui':
      case 'widget':
      case 'view':
      case 'page':
      case 'controller':
      case 'screen':
      case 'component':
        return 'presentation';
      case 'usecase':
      case 'service':
      case 'bloc':
      case 'cubit':
      case 'interactor':
      case 'manager':
        return 'application';
      case 'entity':
      case 'domain_interface':
      case 'value_object':
      case 'specification':
      case 'interface':
        return 'domain';
      case 'repository':
      case 'datasource':
      case 'api_client':
      case 'database':
      case 'dto':
      case 'dao':
        return 'data';
      case 'utility':
      case 'helper':
      case 'core':
      case 'config':
      case 'common':
        return 'core';
    }

    // 3. Name check heuristics
    final lowerName = node.name.toLowerCase();
    if (lowerName.endsWith('controller') || lowerName.endsWith('view') || lowerName.endsWith('page') || lowerName.endsWith('screen')) {
      return 'presentation';
    }
    if (lowerName.endsWith('usecase') || lowerName.endsWith('service') || lowerName.endsWith('bloc')) {
      return 'application';
    }
    if (lowerName.endsWith('repository') || lowerName.endsWith('datasource') || lowerName.endsWith('database') || lowerName.endsWith('client')) {
      return 'data';
    }
    if (lowerName.endsWith('entity') || lowerName.endsWith('model')) {
      return 'domain';
    }
    if (lowerName.endsWith('util') || lowerName.endsWith('helper') || lowerName.endsWith('core')) {
      return 'core';
    }

    return 'unassigned';
  }

  LayerViolation? _checkViolation(String fromNode, String toNode, String fromLayer, String toLayer) {
    if (fromLayer == 'unassigned' || toLayer == 'unassigned' || fromLayer == toLayer) {
      return null;
    }

    final fromRank = defaultLayerRanks[fromLayer];
    final toRank = defaultLayerRanks[toLayer];

    if (fromRank == null || toRank == null) return null;

    // Rule 1: Domain layer cannot depend on presentation, application, or data layers
    if (fromLayer == 'domain' && toLayer != 'core') {
      return LayerViolation(
        fromNode: fromNode,
        toNode: toNode,
        fromLayer: fromLayer,
        toLayer: toLayer,
        ruleViolated: 'Domain Isolation',
        message: 'Domain node "$fromNode" cannot depend on $toLayer node "$toNode". Domain must remain independent.',
      );
    }

    // Rule 2: Core layer cannot depend on any higher layer
    if (fromLayer == 'core' && toLayer != 'core') {
      return LayerViolation(
        fromNode: fromNode,
        toNode: toNode,
        fromLayer: fromLayer,
        toLayer: toLayer,
        ruleViolated: 'Core Isolation',
        message: 'Core node "$fromNode" cannot depend on $toLayer node "$toNode". Core must have zero external layer dependencies.',
      );
    }

    // Rule 3: General rank ordering (Lower rank cannot depend on higher rank)
    if (fromRank < toRank) {
      return LayerViolation(
        fromNode: fromNode,
        toNode: toNode,
        fromLayer: fromLayer,
        toLayer: toLayer,
        ruleViolated: 'Layer Direction Constraint',
        message: 'Invalid directional dependency: $fromLayer node "$fromNode" depends on higher-level $toLayer node "$toNode".',
      );
    }

    return null;
  }

  List<List<String>> _detectLayerCycles(Map<String, Set<String>> adjacency) {
    final visited = <String>{};
    final recStack = <String>[];
    final recStackSet = <String>{};
    final cycles = <List<String>>[];

    void dfs(String layer) {
      visited.add(layer);
      recStack.add(layer);
      recStackSet.add(layer);

      final targets = adjacency[layer] ?? {};
      for (final target in targets) {
        if (target == layer) continue; // Ignore self loops within same layer
        if (!recStackSet.contains(target)) {
          if (!visited.contains(target)) {
            dfs(target);
          }
        } else {
          final startIdx = recStack.indexOf(target);
          final cyclePath = [...recStack.sublist(startIdx), target];
          cycles.add(cyclePath);
        }
      }

      recStackSet.remove(layer);
      recStack.removeLast();
    }

    final sortedLayers = adjacency.keys.toList()..sort();
    for (final l in sortedLayers) {
      if (!visited.contains(l)) {
        dfs(l);
      }
    }

    return cycles;
  }
}
