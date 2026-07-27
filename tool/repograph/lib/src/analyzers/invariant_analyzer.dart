import '../graph.dart';
import '../models.dart';

class InvariantViolation {
  final String nodeName;
  final String invariant;
  final String ruleName;
  final String message;
  final String severity; // 'error' or 'warning'

  InvariantViolation({
    required this.nodeName,
    required this.invariant,
    required this.ruleName,
    required this.message,
    this.severity = 'error',
  });

  Map<String, dynamic> toJson() {
    return {
      'node_name': nodeName,
      'invariant': invariant,
      'rule_name': ruleName,
      'message': message,
      'severity': severity,
    };
  }
}

class InvariantAnalysisResult {
  final int evaluatedInvariantsCount;
  final List<InvariantViolation> violations;
  final String status; // 'passed' or 'failed'

  InvariantAnalysisResult({
    required this.evaluatedInvariantsCount,
    required this.violations,
  }) : status = violations.isEmpty ? 'passed' : 'failed';

  Map<String, dynamic> toJson() {
    return {
      'evaluated_invariants_count': evaluatedInvariantsCount,
      'violations_count': violations.length,
      'violations': violations.map((v) => v.toJson()).toList(),
      'status': status,
    };
  }
}

class InvariantAnalyzer {
  final RepoGraph graph;

  InvariantAnalyzer(this.graph);

  InvariantAnalysisResult analyze() {
    final nodes = graph.nodes;
    final violations = <InvariantViolation>[];
    int evaluatedCount = 0;

    for (final node in nodes.values) {
      // 1. Evaluate declared invariants
      for (final invariant in node.invariants) {
        evaluatedCount++;
        final invViolation = _evaluateDeclaredInvariant(node, invariant);
        if (invViolation != null) {
          violations.add(invViolation);
        }
      }

      // 2. Evaluate built-in architectural invariants
      final builtinViolations = _evaluateBuiltinInvariants(node);
      violations.addAll(builtinViolations);
      evaluatedCount += builtinViolations.length;
    }

    return InvariantAnalysisResult(
      evaluatedInvariantsCount: evaluatedCount,
      violations: violations,
    );
  }

  InvariantViolation? _evaluateDeclaredInvariant(RepoNode node, String invariant) {
    final lowerInv = invariant.toLowerCase();

    // Check "repository never depends on UI" / "never depends on presentation"
    if (lowerInv.contains('never depends on ui') || lowerInv.contains('never depends on presentation')) {
      for (final dep in node.dependsOn) {
        final depNode = graph.nodes[dep];
        if (depNode != null && _isUiNode(depNode)) {
          return InvariantViolation(
            nodeName: node.name,
            invariant: invariant,
            ruleName: 'No UI Dependency Invariant',
            message: 'Invariant violation: Node "${node.name}" declared "$invariant", but depends on UI node "$dep".',
          );
        }
      }
    }

    // Check "domain never imports flutter" / "domain never depends on framework"
    if (lowerInv.contains('never imports flutter') || lowerInv.contains('never depends on framework')) {
      for (final dep in node.dependsOn) {
        final depNode = graph.nodes[dep];
        if (depNode != null && (_isUiNode(depNode) || depNode.tags.contains('flutter'))) {
          return InvariantViolation(
            nodeName: node.name,
            invariant: invariant,
            ruleName: 'Framework Isolation Invariant',
            message: 'Invariant violation: Node "${node.name}" declared "$invariant", but depends on framework/UI node "$dep".',
          );
        }
      }
    }

    // Check "controller never owns persistence"
    if (lowerInv.contains('controller never owns persistence') || lowerInv.contains('never owns persistence') || lowerInv.contains('never owns database')) {
      for (final owned in node.owns) {
        final ownedNode = graph.nodes[owned];
        if (ownedNode != null && _isPersistenceNode(ownedNode)) {
          return InvariantViolation(
            nodeName: node.name,
            invariant: invariant,
            ruleName: 'Controller Persistence Isolation',
            message: 'Invariant violation: Node "${node.name}" declared "$invariant", but directly owns persistence node "$owned".',
          );
        }
      }
    }

    // Pattern: "never depends on <Target>"
    final dependsOnMatch = RegExp(r'never depends on ([a-zA-Z0-9_]+)', caseSensitive: false).firstMatch(invariant);
    if (dependsOnMatch != null) {
      final targetName = dependsOnMatch.group(1)!;
      for (final dep in node.dependsOn) {
        if (dep.toLowerCase() == targetName.toLowerCase()) {
          return InvariantViolation(
            nodeName: node.name,
            invariant: invariant,
            ruleName: 'Explicit Dependency Invariant',
            message: 'Invariant violation: Node "${node.name}" declared "$invariant", but depends on "$dep".',
          );
        }
      }
    }

    // Pattern: "never owns <Target>"
    final ownsMatch = RegExp(r'never owns ([a-zA-Z0-9_]+)', caseSensitive: false).firstMatch(invariant);
    if (ownsMatch != null) {
      final targetName = ownsMatch.group(1)!;
      for (final owned in node.owns) {
        if (owned.toLowerCase() == targetName.toLowerCase()) {
          return InvariantViolation(
            nodeName: node.name,
            invariant: invariant,
            ruleName: 'Explicit Ownership Invariant',
            message: 'Invariant violation: Node "${node.name}" declared "$invariant", but owns "$owned".',
          );
        }
      }
    }

    return null;
  }

  List<InvariantViolation> _evaluateBuiltinInvariants(RepoNode node) {
    final violations = <InvariantViolation>[];

    // Built-in Rule 1: Repository or Data node must never depend on UI node
    if (_isPersistenceNode(node)) {
      for (final dep in node.dependsOn) {
        final depNode = graph.nodes[dep];
        if (depNode != null && _isUiNode(depNode)) {
          violations.add(InvariantViolation(
            nodeName: node.name,
            invariant: 'Repository never depends on UI',
            ruleName: 'Builtin Repository-UI Isolation',
            message: 'Built-in Rule Violation: Repository/Data node "${node.name}" depends on UI node "$dep".',
          ));
        }
      }
    }

    // Built-in Rule 2: Controller node should not directly own persistence/database node
    if (_isControllerNode(node)) {
      for (final owned in node.owns) {
        final ownedNode = graph.nodes[owned];
        if (ownedNode != null && _isPersistenceNode(ownedNode)) {
          violations.add(InvariantViolation(
            nodeName: node.name,
            invariant: 'Controller never owns persistence',
            ruleName: 'Builtin Controller-Persistence Isolation',
            message: 'Built-in Rule Violation: Controller node "${node.name}" directly owns persistence node "$owned".',
          ));
        }
      }
    }

    return violations;
  }

  bool _isUiNode(RepoNode node) {
    final type = node.type.toLowerCase();
    if (['ui', 'widget', 'view', 'page', 'screen', 'component'].contains(type)) return true;
    if (node.tags.contains('ui') || node.tags.contains('presentation')) return true;
    return false;
  }

  bool _isPersistenceNode(RepoNode node) {
    final type = node.type.toLowerCase();
    if (['repository', 'datasource', 'database', 'db', 'dao', 'persistence'].contains(type)) return true;
    if (node.tags.contains('db') || node.tags.contains('persistence') || node.tags.contains('data')) return true;
    return false;
  }

  bool _isControllerNode(RepoNode node) {
    final type = node.type.toLowerCase();
    if (['controller', 'bloc', 'cubit', 'presenter'].contains(type)) return true;
    return false;
  }
}
