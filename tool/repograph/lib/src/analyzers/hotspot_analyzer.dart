import '../graph.dart';

class UnstableDependencyInfo {
  final String nodeName;
  final int fanIn;
  final int fanOut;
  final double instability;
  final bool isUnstable;

  UnstableDependencyInfo({
    required this.nodeName,
    required this.fanIn,
    required this.fanOut,
    required this.instability,
    required this.isUnstable,
  });

  Map<String, dynamic> toJson() {
    return {
      'node_name': nodeName,
      'fan_in': fanIn,
      'fan_out': fanOut,
      'instability': instability,
      'is_unstable': isUnstable,
    };
  }
}

class HotspotNodeInfo {
  final String nodeName;
  final int fanIn;
  final int fanOut;
  final double instability;
  final double hotspotScore;
  final bool isBottleneck;
  final bool isSinglePointOfFailure;

  HotspotNodeInfo({
    required this.nodeName,
    required this.fanIn,
    required this.fanOut,
    required this.instability,
    required this.hotspotScore,
    required this.isBottleneck,
    required this.isSinglePointOfFailure,
  });

  Map<String, dynamic> toJson() {
    return {
      'node_name': nodeName,
      'fan_in': fanIn,
      'fan_out': fanOut,
      'instability': instability,
      'hotspot_score': hotspotScore,
      'is_bottleneck': isBottleneck,
      'is_single_point_of_failure': isSinglePointOfFailure,
    };
  }
}

class HotspotAnalysisResult {
  final List<String> bottleneckNodes;
  final List<UnstableDependencyInfo> unstableDependencies;
  final List<String> singlePointsOfFailure;
  final List<HotspotNodeInfo> hotspots;

  HotspotAnalysisResult({
    required this.bottleneckNodes,
    required this.unstableDependencies,
    required this.singlePointsOfFailure,
    required this.hotspots,
  });

  Map<String, dynamic> toJson() {
    return {
      'bottleneck_nodes': bottleneckNodes,
      'unstable_dependencies': unstableDependencies.map((u) => u.toJson()).toList(),
      'single_points_of_failure': singlePointsOfFailure,
      'hotspots': hotspots.map((h) => h.toJson()).toList(),
    };
  }
}

class HotspotAnalyzer {
  final RepoGraph graph;

  HotspotAnalyzer(this.graph);

  HotspotAnalysisResult analyze() {
    final nodes = graph.nodes;
    final fanInMap = <String, int>{};
    final fanOutMap = <String, int>{};
    final implementersCount = <String, int>{};

    for (final name in nodes.keys) {
      fanInMap[name] = 0;
      fanOutMap[name] = 0;
      implementersCount[name] = 0;
    }

    for (final entry in nodes.entries) {
      final name = entry.key;
      final node = entry.value;

      fanOutMap[name] = node.dependsOn.length;

      for (final dep in node.dependsOn) {
        fanInMap[dep] = (fanInMap[dep] ?? 0) + 1;
      }

      for (final impl in node.implements) {
        implementersCount[impl] = (implementersCount[impl] ?? 0) + 1;
      }
    }

    final bottleneckNodes = <String>[];
    final unstableDependencies = <UnstableDependencyInfo>[];
    final singlePointsOfFailure = <String>[];
    final hotspots = <HotspotNodeInfo>[];

    for (final name in nodes.keys) {
      final fanIn = fanInMap[name] ?? 0;
      final fanOut = fanOutMap[name] ?? 0;
      final totalCoupling = fanIn + fanOut;

      final instability = totalCoupling == 0 ? 0.0 : fanOut / totalCoupling;
      final formattedInstability = double.parse(instability.toStringAsFixed(2));

      // Bottleneck: node with fanIn >= 2 (or high fanIn relative to graph)
      final isBottleneck = fanIn >= 2;
      if (isBottleneck) {
        bottleneckNodes.add(name);
      }

      // Unstable dependency: node with instability >= 0.7 and fanOut > 0
      final isUnstable = formattedInstability >= 0.7 && fanOut > 0;
      if (isUnstable) {
        unstableDependencies.add(UnstableDependencyInfo(
          nodeName: name,
          fanIn: fanIn,
          fanOut: fanOut,
          instability: formattedInstability,
          isUnstable: true,
        ));
      }

      // Single point of failure: node with fanIn >= 2 and zero alternative implementers or high dependency count
      final nodeType = nodes[name]?.type.toLowerCase() ?? '';
      final isSPOF = fanIn >= 2 && (nodeType == 'interface' ? (implementersCount[name] ?? 0) <= 1 : true);
      if (isSPOF) {
        singlePointsOfFailure.add(name);
      }

      final score = (fanIn * 2.0) + (fanOut * 1.0) + (formattedInstability * 3.0);
      final formattedScore = double.parse(score.toStringAsFixed(2));

      hotspots.add(HotspotNodeInfo(
        nodeName: name,
        fanIn: fanIn,
        fanOut: fanOut,
        instability: formattedInstability,
        hotspotScore: formattedScore,
        isBottleneck: isBottleneck,
        isSinglePointOfFailure: isSPOF,
      ));
    }

    bottleneckNodes.sort();
    singlePointsOfFailure.sort();
    hotspots.sort((a, b) => b.hotspotScore.compareTo(a.hotspotScore));

    return HotspotAnalysisResult(
      bottleneckNodes: bottleneckNodes,
      unstableDependencies: unstableDependencies,
      singlePointsOfFailure: singlePointsOfFailure,
      hotspots: hotspots,
    );
  }
}
