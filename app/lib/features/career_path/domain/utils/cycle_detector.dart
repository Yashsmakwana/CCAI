class CycleDetector {
  static void rejectCycles(Map<String, List<String>> prerequisites) {
    final visiting = <String>{};
    final visited = <String>{};

    void visit(String nodeId) {
      if (visited.contains(nodeId)) return;
      if (!visiting.add(nodeId)) {
        throw const FormatException('Roadmap prerequisites contain a cycle.');
      }
      // Make sure we handle potential missing keys gracefully, though standard use case should have them.
      final deps = prerequisites[nodeId] ?? const [];
      for (final prerequisite in deps) {
        visit(prerequisite);
      }
      visiting.remove(nodeId);
      visited.add(nodeId);
    }

    for (final nodeId in prerequisites.keys) {
      visit(nodeId);
    }
  }
}
