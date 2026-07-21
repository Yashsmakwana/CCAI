import 'graph.dart';

class MermaidExporter {
  /// Exports the [graph] into a Mermaid flowchart string representation.
  static String export(RepoGraph graph) {
    final sb = StringBuffer();
    sb.writeln('graph TD');

    // 1. Declare Node representations with custom formatting based on type
    final sortedNodes = graph.nodes.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    for (final node in sortedNodes) {
      final formatted = _formatNodeLabel(node.name, node.type);
      sb.writeln('  $formatted');
    }

    sb.writeln('');

    // 2. Declare Edges/Relationships
    for (final node in sortedNodes) {
      for (final dep in node.dependsOn) {
        sb.writeln('  ${node.name} -->|depends_on| $dep');
      }
      for (final owned in node.owns) {
        sb.writeln('  ${node.name} ==>|owns| $owned');
      }
      for (final impl in node.implements) {
        sb.writeln('  ${node.name} -.->|implements| $impl');
      }
    }

    return sb.toString();
  }

  static String _formatNodeLabel(String name, String type) {
    switch (type.toLowerCase()) {
      case 'interface':
        return '$name["$name ‹interface›"]';
      case 'repository':
        return '$name[("$name")]';
      case 'controller':
        return '$name([$name])';
      case 'service':
        return '$name{{$name}}';
      default:
        return '$name["$name"]';
    }
  }
}
