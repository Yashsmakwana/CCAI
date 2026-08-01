import '../entities/skill_node.dart';

/// Utility functions and class for Directed Acyclic Graph (DAG) validation
/// and processing on [SkillNode] roadmaps.
abstract class DagUtils {
  /// Returns `true` if the graph of [SkillNode]s in [nodes] contains any cycle.
  ///
  /// Handles self-references, multi-node cycles, and orphan prerequisite references.
  static bool hasCycle(Map<String, SkillNode> nodes) {
    if (nodes.isEmpty) return false;

    final visiting = <String>{};
    final visited = <String>{};

    bool dfs(String nodeId) {
      if (visiting.contains(nodeId)) {
        return true; // Cycle detected
      }
      if (visited.contains(nodeId)) {
        return false; // Already verified acyclic subgraph
      }

      visiting.add(nodeId);

      final node = nodes[nodeId];
      if (node != null) {
        for (final prereqId in node.prerequisiteIds) {
          if (dfs(prereqId)) {
            return true;
          }
        }
      }

      visiting.remove(nodeId);
      visited.add(nodeId);
      return false;
    }

    for (final nodeId in nodes.keys) {
      if (!visited.contains(nodeId)) {
        if (dfs(nodeId)) {
          return true;
        }
      }
    }

    return false;
  }

  /// Computes a topological ordering of node IDs where prerequisite nodes
  /// precede dependent nodes.
  ///
  /// Throws a [StateError] if the graph contains any cycle.
  static List<String> getTopologicalSort(Map<String, SkillNode> nodes) {
    if (nodes.isEmpty) return const [];
    if (hasCycle(nodes)) {
      throw StateError(
          'Cannot perform topological sort: graph contains a cycle.');
    }

    final inDegree = <String, int>{};
    final dependents = <String, List<String>>{};

    for (final nodeId in nodes.keys) {
      inDegree[nodeId] = 0;
      dependents[nodeId] = [];
    }

    for (final entry in nodes.entries) {
      final nodeId = entry.key;
      for (final prereqId in entry.value.prerequisiteIds) {
        if (nodes.containsKey(prereqId)) {
          inDegree[nodeId] = (inDegree[nodeId] ?? 0) + 1;
          dependents[prereqId]?.add(nodeId);
        }
      }
    }

    final zeroInDegree =
        nodes.keys.where((id) => (inDegree[id] ?? 0) == 0).toList()..sort();

    final result = <String>[];

    while (zeroInDegree.isNotEmpty) {
      final current = zeroInDegree.removeAt(0);
      result.add(current);

      final nextNodes = dependents[current] ?? const [];
      for (final next in nextNodes) {
        inDegree[next] = (inDegree[next] ?? 0) - 1;
        if (inDegree[next] == 0) {
          zeroInDegree.add(next);
          zeroInDegree.sort();
        }
      }
    }

    if (result.length != nodes.length) {
      throw StateError(
          'Cannot perform topological sort: graph contains a cycle.');
    }

    return result;
  }

  /// Returns `true` if the [SkillNode] graph in [nodes] is acyclic.
  static bool validateAcyclic(Map<String, SkillNode> nodes) =>
      !hasCycle(nodes);

  /// Returns a list of unique prerequisite IDs referenced by nodes in [nodes]
  /// that do not exist as keys in the [nodes] map.
  static List<String> getOrphanPrerequisiteIds(Map<String, SkillNode> nodes) {
    if (nodes.isEmpty) return const [];
    final orphanSet = <String>{};
    for (final node in nodes.values) {
      for (final prereqId in node.prerequisiteIds) {
        if (!nodes.containsKey(prereqId)) {
          orphanSet.add(prereqId);
        }
      }
    }
    final result = orphanSet.toList()..sort();
    return result;
  }
}

/// Top-level function wrapper for [DagUtils.hasCycle].
bool hasCycle(Map<String, SkillNode> nodes) => DagUtils.hasCycle(nodes);

/// Top-level function wrapper for [DagUtils.getTopologicalSort].
List<String> getTopologicalSort(Map<String, SkillNode> nodes) =>
    DagUtils.getTopologicalSort(nodes);

/// Top-level function wrapper for [DagUtils.validateAcyclic].
bool validateAcyclic(Map<String, SkillNode> nodes) =>
    DagUtils.validateAcyclic(nodes);

/// Top-level function wrapper for [DagUtils.getOrphanPrerequisiteIds].
List<String> getOrphanPrerequisiteIds(Map<String, SkillNode> nodes) =>
    DagUtils.getOrphanPrerequisiteIds(nodes);
