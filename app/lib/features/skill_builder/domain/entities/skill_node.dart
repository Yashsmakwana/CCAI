import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'node_state.dart';
import 'skill_quiz_question.dart';
import 'skill_resource.dart';

/// Immutable domain entity representing a single node in a Skill DAG Roadmap.
@immutable
class SkillNode {
  /// Unique identifier for the skill node.
  final String id;

  /// Title of the skill node.
  final String title;

  /// Detailed description of the skill node content.
  final String description;

  /// Estimated time commitment in hours.
  final int estimatedHours;

  /// Current completion state of the node.
  final NodeState state;

  /// Identifiers of prerequisite nodes that must be satisfied before this node unlocks.
  final List<String> prerequisiteIds;

  /// Educational resources associated with this node.
  final List<SkillResource> resources;

  /// Key learning topic bullet points.
  final List<String> keyTopics;

  /// Assessment quiz questions attached to this node.
  final List<SkillQuizQuestion> quizQuestions;

  /// Creates a new immutable [SkillNode] instance.
  const SkillNode({
    required this.id,
    required this.title,
    required this.description,
    required this.estimatedHours,
    this.state = NodeState.notStarted,
    this.prerequisiteIds = const [],
    this.resources = const [],
    this.keyTopics = const [],
    this.quizQuestions = const [],
  });

  // ===========================================================================
  // Domain Behavior & DAG Methods
  // ===========================================================================

  /// Verifies if all prerequisite nodes in [nodeLookup] are satisfied
  /// (either [NodeState.completed] or [NodeState.skipped]).
  ///
  /// Returns `true` if [prerequisiteIds] is empty.
  /// Returns `false` if any prerequisite node is missing from [nodeLookup] or
  /// is neither completed nor skipped.
  bool isUnlocked(Map<String, SkillNode> nodeLookup) {
    if (prerequisiteIds.isEmpty) return true;
    for (final prereqId in prerequisiteIds) {
      final prereqNode = nodeLookup[prereqId];
      if (prereqNode == null) return false;
      if (!prereqNode.state.isSatisfied) return false;
    }
    return true;
  }

  /// Helper getter to check if node is completed.
  bool get isCompleted => state.isCompleted;

  /// Helper getter to check if node is skipped.
  bool get isSkipped => state.isSkipped;

  /// Helper getter to check if node is in progress.
  bool get isInProgress => state.isInProgress;

  /// Helper getter to check if node is not started.
  bool get isNotStarted => state.isNotStarted;

  /// Helper getter to check if node is satisfied (completed or skipped).
  bool get isSatisfied => state.isSatisfied;

  // ===========================================================================
  // Immutability: copyWith
  // ===========================================================================

  /// Creates a copy of this [SkillNode] with updated values.
  SkillNode copyWith({
    String? id,
    String? title,
    String? description,
    int? estimatedHours,
    NodeState? state,
    List<String>? prerequisiteIds,
    List<SkillResource>? resources,
    List<String>? keyTopics,
    List<SkillQuizQuestion>? quizQuestions,
  }) {
    return SkillNode(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      state: state ?? this.state,
      prerequisiteIds: prerequisiteIds ?? this.prerequisiteIds,
      resources: resources ?? this.resources,
      keyTopics: keyTopics ?? this.keyTopics,
      quizQuestions: quizQuestions ?? this.quizQuestions,
    );
  }

  // ===========================================================================
  // Serialization: toMap / fromMap / toJson / fromJson
  // ===========================================================================

  /// Serializes this [SkillNode] to a Map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'estimatedHours': estimatedHours,
      'state': state.toMap(),
      'prerequisiteIds': prerequisiteIds,
      'resources': resources.map((x) => x.toMap()).toList(),
      'keyTopics': keyTopics,
      'quizQuestions': quizQuestions.map((x) => x.toMap()).toList(),
    };
  }

  /// Constructs a [SkillNode] from a Map.
  factory SkillNode.fromMap(Map<String, dynamic> map) {
    return SkillNode(
      id: (map['id'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      estimatedHours: (map['estimatedHours'] as num?)?.toInt() ?? 0,
      state: NodeState.fromString(map['state'] as String?),
      prerequisiteIds: (map['prerequisiteIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const <String>[],
      resources: (map['resources'] as List<dynamic>?)
              ?.map((x) => SkillResource.fromMap(x as Map<String, dynamic>))
              .toList() ??
          const <SkillResource>[],
      keyTopics: (map['keyTopics'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const <String>[],
      quizQuestions: (map['quizQuestions'] as List<dynamic>?)
              ?.map((x) => SkillQuizQuestion.fromMap(x as Map<String, dynamic>))
              .toList() ??
          const <SkillQuizQuestion>[],
    );
  }

  /// Alias for JSON serialization to Map.
  Map<String, dynamic> toJsonMap() => toMap();

  /// Encodes this node as a JSON string.
  String toJson() => json.encode(toMap());

  /// Constructs a [SkillNode] from a JSON string or JSON Map source.
  factory SkillNode.fromJson(dynamic source) {
    if (source is String) {
      return SkillNode.fromMap(json.decode(source) as Map<String, dynamic>);
    } else if (source is Map<String, dynamic>) {
      return SkillNode.fromMap(source);
    } else {
      throw FormatException('Invalid JSON source for SkillNode');
    }
  }

  // ===========================================================================
  // Value Equality: operator == and hashCode
  // ===========================================================================

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is SkillNode &&
        other.runtimeType == runtimeType &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.estimatedHours == estimatedHours &&
        other.state == state &&
        listEquals(other.prerequisiteIds, prerequisiteIds) &&
        listEquals(other.resources, resources) &&
        listEquals(other.keyTopics, keyTopics) &&
        listEquals(other.quizQuestions, quizQuestions);
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      title,
      description,
      estimatedHours,
      state,
      Object.hashAll(prerequisiteIds),
      Object.hashAll(resources),
      Object.hashAll(keyTopics),
      Object.hashAll(quizQuestions),
    );
  }

  @override
  String toString() {
    return 'SkillNode(id: $id, title: $title, state: ${state.name}, prerequisiteIds: $prerequisiteIds)';
  }
}
