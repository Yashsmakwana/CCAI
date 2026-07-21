import 'models.dart';

class RepoGraph {
  final Map<String, RepoNode> nodes;

  RepoGraph(this.nodes);

  /// Converts the graph to a JSON-encodable map.
  Map<String, dynamic> toJson() {
    // Return root version (usually 1, or match max node version)
    int maxVersion = 1;
    for (final node in nodes.values) {
      if (node.version > maxVersion) {
        maxVersion = node.version;
      }
    }
    return {
      'version': maxVersion,
      'nodes': nodes.values.map((node) => node.toJson()).toList(),
    };
  }
}

class GraphBuilder {
  /// Builds a [RepoGraph] from a list of [RepoNode]s.
  ///
  /// Appends validation errors to [errors] if duplicate node names are found.
  static RepoGraph build(List<RepoNode> nodeList, List<ValidationError> errors) {
    final nodes = <String, RepoNode>{};

    for (final node in nodeList) {
      if (nodes.containsKey(node.name)) {
        final existingNode = nodes[node.name]!;
        errors.add(ValidationError(
          'Duplicate node name "${node.name}" found in ${node.sourceFile} (previously defined in ${existingNode.sourceFile}).',
          node.sourceFile,
        ));
      } else {
        nodes[node.name] = node;
      }
    }

    return RepoGraph(nodes);
  }
}

class GraphValidator {
  /// Validates the [graph], appending errors to [errors] and warnings to [warnings].
  static void validate(
    RepoGraph graph,
    List<ValidationError> errors,
    List<ValidationWarning> warnings,
  ) {
    _checkCircularOwnership(graph.nodes, errors);
    _checkUnresolvedReferences(graph.nodes, warnings);
  }

  /// Detects circular ownership references (e.g. A owns B, B owns A).
  static void _checkCircularOwnership(
    Map<String, RepoNode> nodes,
    List<ValidationError> errors,
  ) {
    final visited = <String>{};
    final recStack = <String>[];
    final recStackSet = <String>{};

    void dfs(String nodeName) {
      visited.add(nodeName);
      recStack.add(nodeName);
      recStackSet.add(nodeName);

      final node = nodes[nodeName];
      if (node != null) {
        for (final ownedName in node.owns) {
          if (!recStackSet.contains(ownedName)) {
            if (!visited.contains(ownedName)) {
              dfs(ownedName);
            }
          } else {
            // Cycle detected! Find path of cycle
            final cycleStartIdx = recStack.indexOf(ownedName);
            final cyclePath = [...recStack.sublist(cycleStartIdx), ownedName];
            errors.add(ValidationError(
              'Circular ownership detected: ${cyclePath.join(" -> ")}',
              node.sourceFile,
            ));
          }
        }
      }

      recStackSet.remove(nodeName);
      recStack.removeLast();
    }

    // Sort keys to have deterministic error output order (great for testing!)
    final sortedNames = nodes.keys.toList()..sort();
    for (final name in sortedNames) {
      if (!visited.contains(name)) {
        dfs(name);
      }
    }
  }

  /// Emits informational warnings for unresolved references (depends_on, owns, implements).
  static void _checkUnresolvedReferences(
    Map<String, RepoNode> nodes,
    List<ValidationWarning> warnings,
  ) {
    final sortedNames = nodes.keys.toList()..sort();
    for (final name in sortedNames) {
      final node = nodes[name]!;

      for (final ref in node.dependsOn) {
        if (!nodes.containsKey(ref)) {
          warnings.add(ValidationWarning(
            'Node "$name" depends on "$ref", but "$ref" is not defined in the graph.',
            node.sourceFile,
          ));
        }
      }

      for (final ref in node.owns) {
        if (!nodes.containsKey(ref)) {
          warnings.add(ValidationWarning(
            'Node "$name" owns "$ref", but "$ref" is not defined in the graph.',
            node.sourceFile,
          ));
        }
      }

      for (final ref in node.implements) {
        if (!nodes.containsKey(ref)) {
          warnings.add(ValidationWarning(
            'Node "$name" implements "$ref", but "$ref" is not defined in the graph.',
            node.sourceFile,
          ));
        }
      }
    }
  }
}
