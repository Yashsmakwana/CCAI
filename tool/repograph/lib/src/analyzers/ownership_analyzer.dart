import '../graph.dart';

class OwnershipTreeNode {
  final String name;
  final String type;
  final List<OwnershipTreeNode> children;

  OwnershipTreeNode({
    required this.name,
    required this.type,
    required this.children,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      'children': children.map((c) => c.toJson()).toList(),
    };
  }
}

class OwnershipAnalysisResult {
  final List<String> orphanNodes;
  final Map<String, List<String>> duplicatedOwnership;
  final List<List<String>> ownershipCycles;
  final List<OwnershipTreeNode> hierarchyTrees;
  final int totalOwnedNodes;
  final int totalRootOwners;

  OwnershipAnalysisResult({
    required this.orphanNodes,
    required this.duplicatedOwnership,
    required this.ownershipCycles,
    required this.hierarchyTrees,
    required this.totalOwnedNodes,
    required this.totalRootOwners,
  });

  Map<String, dynamic> toJson() {
    return {
      'orphan_nodes': orphanNodes,
      'duplicated_ownership': duplicatedOwnership,
      'ownership_cycles': ownershipCycles,
      'hierarchy_trees': hierarchyTrees.map((t) => t.toJson()).toList(),
      'total_owned_nodes': totalOwnedNodes,
      'total_root_owners': totalRootOwners,
    };
  }
}

class OwnershipAnalyzer {
  final RepoGraph graph;

  OwnershipAnalyzer(this.graph);

  OwnershipAnalysisResult analyze() {
    final nodes = graph.nodes;
    final ownersMap = <String, Set<String>>{}; // child -> parents who own it
    final ownsMap = <String, List<String>>{}; // parent -> children it owns

    for (final name in nodes.keys) {
      ownersMap[name] = <String>{};
      ownsMap[name] = <String>[];
    }

    for (final entry in nodes.entries) {
      final parentName = entry.key;
      final node = entry.value;

      for (final childName in node.owns) {
        ownsMap[parentName]!.add(childName);
        ownersMap.putIfAbsent(childName, () => <String>{}).add(parentName);
      }
    }

    // 1. Orphan Nodes: Unowned nodes that also do not own any nodes (or 0 incoming owners and 0 outgoing owned)
    final orphanNodes = <String>[];
    for (final entry in nodes.entries) {
      final name = entry.key;
      final ownersCount = ownersMap[name]?.length ?? 0;
      final ownsCount = ownsMap[name]?.length ?? 0;
      if (ownersCount == 0 && ownsCount == 0) {
        orphanNodes.add(name);
      }
    }
    orphanNodes.sort();

    // 2. Duplicated Ownership: child nodes owned by 2 or more parent nodes
    final duplicatedOwnership = <String, List<String>>{};
    for (final entry in ownersMap.entries) {
      if (entry.value.length > 1) {
        final parents = entry.value.toList()..sort();
        duplicatedOwnership[entry.key] = parents;
      }
    }

    // 3. Ownership Cycles: Cycles in the `owns` graph
    final ownershipCycles = _detectOwnershipCycles(ownsMap);

    // 4. Hierarchy Trees: Root owners (nodes that own at least 1 child, and have 0 owners)
    final rootOwners = <String>[];
    for (final name in nodes.keys) {
      final ownersCount = ownersMap[name]?.length ?? 0;
      final ownsCount = ownsMap[name]?.length ?? 0;
      if (ownersCount == 0 && ownsCount > 0) {
        rootOwners.add(name);
      }
    }
    rootOwners.sort();

    final hierarchyTrees = <OwnershipTreeNode>[];
    for (final root in rootOwners) {
      hierarchyTrees.add(_buildTree(root, ownsMap, <String>{}));
    }

    final allOwnedSet = <String>{};
    for (final children in ownsMap.values) {
      allOwnedSet.addAll(children);
    }

    return OwnershipAnalysisResult(
      orphanNodes: orphanNodes,
      duplicatedOwnership: duplicatedOwnership,
      ownershipCycles: ownershipCycles,
      hierarchyTrees: hierarchyTrees,
      totalOwnedNodes: allOwnedSet.length,
      totalRootOwners: rootOwners.length,
    );
  }

  OwnershipTreeNode _buildTree(String name, Map<String, List<String>> ownsMap, Set<String> visited) {
    final node = graph.nodes[name];
    final type = node?.type ?? 'unknown';

    if (visited.contains(name)) {
      return OwnershipTreeNode(name: name, type: type, children: []);
    }

    visited.add(name);
    final childrenNodes = <OwnershipTreeNode>[];
    final childrenNames = ownsMap[name] ?? [];
    for (final child in childrenNames) {
      childrenNodes.add(_buildTree(child, ownsMap, Set.from(visited)));
    }

    return OwnershipTreeNode(
      name: name,
      type: type,
      children: childrenNodes,
    );
  }

  List<List<String>> _detectOwnershipCycles(Map<String, List<String>> ownsMap) {
    final visited = <String>{};
    final recStack = <String>[];
    final recStackSet = <String>{};
    final cycles = <List<String>>[];

    void dfs(String nodeName) {
      visited.add(nodeName);
      recStack.add(nodeName);
      recStackSet.add(nodeName);

      final children = ownsMap[nodeName] ?? [];
      for (final child in children) {
        if (!recStackSet.contains(child)) {
          if (!visited.contains(child)) {
            dfs(child);
          }
        } else {
          final startIdx = recStack.indexOf(child);
          final cyclePath = [...recStack.sublist(startIdx), child];
          cycles.add(cyclePath);
        }
      }

      recStackSet.remove(nodeName);
      recStack.removeLast();
    }

    final sortedNames = ownsMap.keys.toList()..sort();
    for (final name in sortedNames) {
      if (!visited.contains(name)) {
        dfs(name);
      }
    }

    return cycles;
  }
}
