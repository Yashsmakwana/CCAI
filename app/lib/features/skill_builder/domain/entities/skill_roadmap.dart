import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'node_state.dart';
import 'skill_node.dart';

/// Immutable domain aggregate entity representing a Directed Acyclic Graph (DAG) skill roadmap.
@immutable
class SkillRoadmap {
  /// Unique identifier for the skill roadmap.
  final String id;

  /// Identifier of the parent learning session.
  final String sessionId;

  /// Target skill or concept being mastered.
  final String targetSkill;

  /// Target career role associated with this skill roadmap.
  final String targetRole;

  /// Map of node ID to [SkillNode] contained in this roadmap.
  final Map<String, SkillNode> nodes;

  /// Creation timestamp.
  final DateTime createdAt;

  /// Last modification timestamp.
  final DateTime updatedAt;

  /// Creates a new immutable [SkillRoadmap] instance.
  const SkillRoadmap({
    required this.id,
    required this.sessionId,
    required this.targetSkill,
    required this.targetRole,
    required this.nodes,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Immutably updates the node state for [nodeId] and returns a new [SkillRoadmap].
  ///
  /// Updates [updatedAt] to [updatedAt] or current time. If [nodeId] does not exist,
  /// returns this instance unchanged unless [strict] is true (which throws [ArgumentError]).
  SkillRoadmap copyWithNodeState(
    String nodeId,
    NodeState newState, {
    DateTime? updatedAt,
    bool strict = false,
  }) {
    if (!nodes.containsKey(nodeId)) {
      if (strict) {
        throw ArgumentError(
            'Node ID "$nodeId" not found in SkillRoadmap ($id).');
      }
      return this;
    }

    final updatedNodes = Map<String, SkillNode>.from(nodes);
    final targetNode = nodes[nodeId]!;
    updatedNodes[nodeId] = targetNode.copyWith(state: newState);

    return copyWith(
      nodes: updatedNodes,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  /// Calculates the completion progress ratio of the roadmap as a double in range [0.0, 1.0].
  ///
  /// Both [NodeState.completed] and [NodeState.skipped] count towards completion progress.
  /// Returns 0.0 if [nodes] is empty.
  double calculateProgress() {
    if (nodes.isEmpty) return 0.0;

    final satisfiedCount = nodes.values.where((node) {
      return node.state == NodeState.completed ||
          node.state == NodeState.skipped;
    }).length;

    return satisfiedCount / nodes.length;
  }

  /// Returns a list of [SkillNode]s that are available for learning.
  ///
  /// A node is available if:
  /// 1. Its state is [NodeState.notStarted] or [NodeState.inProgress].
  /// 2. All of its prerequisite nodes are satisfied ([NodeState.completed] or [NodeState.skipped]).
  List<SkillNode> getAvailableNodes() {
    return nodes.values.where((node) {
      final isNotFinished = node.state == NodeState.notStarted ||
          node.state == NodeState.inProgress;
      final isUnlocked = node.isUnlocked(nodes);
      return isNotFinished && isUnlocked;
    }).toList();
  }

  /// Creates a copy of this [SkillRoadmap] with the given fields replaced.
  SkillRoadmap copyWith({
    String? id,
    String? sessionId,
    String? targetSkill,
    String? targetRole,
    Map<String, SkillNode>? nodes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SkillRoadmap(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      targetSkill: targetSkill ?? this.targetSkill,
      targetRole: targetRole ?? this.targetRole,
      nodes: nodes ?? this.nodes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Serializes this [SkillRoadmap] to a JSON-compatible [Map].
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'sessionId': sessionId,
      'targetSkill': targetSkill,
      'targetRole': targetRole,
      'nodes': nodes.map((key, value) => MapEntry(key, value.toMap())),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Deserializes a [Map] into a [SkillRoadmap] domain entity.
  factory SkillRoadmap.fromMap(Map<String, dynamic> map) {
    final rawNodes = map['nodes'] as Map<String, dynamic>? ?? {};
    final parsedNodes = rawNodes.map(
      (key, value) => MapEntry(
        key,
        SkillNode.fromMap(value as Map<String, dynamic>),
      ),
    );

    return SkillRoadmap(
      id: (map['id'] as String?) ?? '',
      sessionId: (map['sessionId'] as String?) ?? '',
      targetSkill: (map['targetSkill'] as String?) ?? '',
      targetRole: (map['targetRole'] as String?) ?? '',
      nodes: parsedNodes,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  /// Alias for JSON serialization.
  Map<String, dynamic> toJsonMap() => toMap();

  /// Encodes this roadmap as a JSON string.
  String toJson() => json.encode(toMap());

  /// Deserializes a JSON string or Map source into a [SkillRoadmap].
  factory SkillRoadmap.fromJson(dynamic source) {
    if (source is String) {
      return SkillRoadmap.fromMap(json.decode(source) as Map<String, dynamic>);
    } else if (source is Map<String, dynamic>) {
      return SkillRoadmap.fromMap(source);
    } else {
      throw FormatException('Invalid JSON source for SkillRoadmap');
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is SkillRoadmap &&
        other.runtimeType == runtimeType &&
        other.id == id &&
        other.sessionId == sessionId &&
        other.targetSkill == targetSkill &&
        other.targetRole == targetRole &&
        mapEquals(other.nodes, nodes) &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      sessionId,
      targetSkill,
      targetRole,
      Object.hashAll(nodes.keys),
      Object.hashAll(nodes.values),
      createdAt,
      updatedAt,
    );
  }

  @override
  String toString() {
    return 'SkillRoadmap(id: $id, sessionId: $sessionId, targetSkill: $targetSkill, nodeCount: ${nodes.length})';
  }
}
