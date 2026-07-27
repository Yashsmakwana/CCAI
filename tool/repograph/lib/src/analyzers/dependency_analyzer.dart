import '../graph.dart';

class NodeDependencyStats {
  final String nodeName;
  final int incomingCount;
  final int outgoingCount;
  final int depth;
  final List<String> transitiveClosure;

  NodeDependencyStats({
    required this.nodeName,
    required this.incomingCount,
    required this.outgoingCount,
    required this.depth,
    required this.transitiveClosure,
  });

  Map<String, dynamic> toJson() {
    return {
      'node_name': nodeName,
      'incoming_count': incomingCount,
      'outgoing_count': outgoingCount,
      'depth': depth,
      'transitive_closure': transitiveClosure,
    };
  }
}

class DependencyAnalysisResult {
  final Map<String, NodeDependencyStats> nodeStats;
  final List<List<String>> stronglyConnectedComponents;
  final List<List<String>> cycles;
  final double averageDependencyDepth;
  final int maxDependencyDepth;
  final int totalDependencies;

  DependencyAnalysisResult({
    required this.nodeStats,
    required this.stronglyConnectedComponents,
    required this.cycles,
    required this.averageDependencyDepth,
    required this.maxDependencyDepth,
    required this.totalDependencies,
  });

  Map<String, dynamic> toJson() {
    return {
      'node_stats': nodeStats.map((k, v) => MapEntry(k, v.toJson())),
      'strongly_connected_components': stronglyConnectedComponents,
      'cycles': cycles,
      'average_dependency_depth': averageDependencyDepth,
      'max_dependency_depth': maxDependencyDepth,
      'total_dependencies': totalDependencies,
    };
  }
}

class DependencyAnalyzer {
  final RepoGraph graph;

  DependencyAnalyzer(this.graph);

  DependencyAnalysisResult analyze() {
    final nodes = graph.nodes;

    // Build outgoing adjacency map (depends_on + implements)
    final outgoing = <String, Set<String>>{};
    final incoming = <String, Set<String>>{};

    for (final name in nodes.keys) {
      outgoing[name] = <String>{};
      incoming[name] = <String>{};
    }

    int totalDeps = 0;
    for (final entry in nodes.entries) {
      final name = entry.key;
      final node = entry.value;

      final targets = {...node.dependsOn, ...node.implements};
      for (final target in targets) {
        outgoing[name]!.add(target);
        incoming.putIfAbsent(target, () => <String>{}).add(name);
        totalDeps++;
      }
    }

    // Compute Transitive Closures
    final transitiveClosures = <String, List<String>>{};
    for (final name in nodes.keys) {
      final closure = <String>{};
      final queue = [...outgoing[name]!];

      while (queue.isNotEmpty) {
        final current = queue.removeAt(0);
        if (!closure.contains(current)) {
          closure.add(current);
          if (outgoing.containsKey(current)) {
            queue.addAll(outgoing[current]!);
          }
        }
      }
      final sortedClosure = closure.toList()..sort();
      transitiveClosures[name] = sortedClosure;
    }

    // Compute Depths
    final depths = <String, int>{};
    for (final name in nodes.keys) {
      depths[name] = _computeDepth(name, outgoing, <String>{});
    }

    // Node Stats
    final nodeStats = <String, NodeDependencyStats>{};
    for (final name in nodes.keys) {
      nodeStats[name] = NodeDependencyStats(
        nodeName: name,
        incomingCount: incoming[name]?.length ?? 0,
        outgoingCount: outgoing[name]?.length ?? 0,
        depth: depths[name] ?? 0,
        transitiveClosure: transitiveClosures[name] ?? [],
      );
    }

    // Strongly Connected Components (Tarjan's algorithm)
    final sccs = _computeSCCs(outgoing);
    final cycles = sccs.where((scc) => scc.length > 1).toList();

    int maxDepth = 0;
    int depthSum = 0;
    for (final d in depths.values) {
      if (d > maxDepth) maxDepth = d;
      depthSum += d;
    }
    final avgDepth = nodes.isEmpty ? 0.0 : depthSum / nodes.length;

    return DependencyAnalysisResult(
      nodeStats: nodeStats,
      stronglyConnectedComponents: sccs,
      cycles: cycles,
      averageDependencyDepth: double.parse(avgDepth.toStringAsFixed(2)),
      maxDependencyDepth: maxDepth,
      totalDependencies: totalDeps,
    );
  }

  int _computeDepth(String name, Map<String, Set<String>> outgoing, Set<String> visited) {
    if (visited.contains(name)) return 0; // Avoid infinite recursion on cycles
    final deps = outgoing[name] ?? {};
    if (deps.isEmpty) return 0;

    visited.add(name);
    int maxChildDepth = 0;
    for (final dep in deps) {
      final childDepth = _computeDepth(dep, outgoing, Set.from(visited));
      if (childDepth > maxChildDepth) {
        maxChildDepth = childDepth;
      }
    }
    return 1 + maxChildDepth;
  }

  List<List<String>> _computeSCCs(Map<String, Set<String>> adjacency) {
    int index = 0;
    final indices = <String, int>{};
    final lowLink = <String, int>{};
    final stack = <String>[];
    final onStack = <String>{};
    final sccs = <List<String>>[];

    void strongConnect(String v) {
      indices[v] = index;
      lowLink[v] = index;
      index++;
      stack.add(v);
      onStack.add(v);

      final neighbors = adjacency[v] ?? {};
      for (final w in neighbors) {
        if (!indices.containsKey(w)) {
          strongConnect(w);
          lowLink[v] = lowLink[v]! < lowLink[w]! ? lowLink[v]! : lowLink[w]!;
        } else if (onStack.contains(w)) {
          lowLink[v] = lowLink[v]! < indices[w]! ? lowLink[v]! : indices[w]!;
        }
      }

      if (lowLink[v] == indices[v]) {
        final scc = <String>[];
        String w;
        do {
          w = stack.removeLast();
          onStack.remove(w);
          scc.add(w);
        } while (w != v);
        scc.sort();
        sccs.add(scc);
      }
    }

    final sortedKeys = adjacency.keys.toList()..sort();
    for (final node in sortedKeys) {
      if (!indices.containsKey(node)) {
        strongConnect(node);
      }
    }

    return sccs;
  }
}
