import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'skill_roadmap.dart';

/// Immutable domain aggregate root entity representing a Skill Builder learning session.
@immutable
class SkillSession {
  /// Unique identifier for the skill session.
  final String id;

  /// Human-readable title of the learning session.
  final String title;

  /// Target career role associated with this learning session.
  final String targetRole;

  /// Weekly learning budget in hours.
  final int weeklyHourBudget;

  /// Experience level of the learner (e.g. 'Beginner', 'Intermediate', 'Advanced').
  final String experienceLevel;

  /// Indicates whether Tavily Web Search grounding is enabled for resource discovery.
  final bool webSearchEnabled;

  /// Attached active [SkillRoadmap] DAG, if generated.
  final SkillRoadmap? roadmap;

  /// Session creation timestamp.
  final DateTime createdAt;

  /// Session last modification timestamp.
  final DateTime updatedAt;

  /// Creates a new immutable [SkillSession] instance.
  const SkillSession({
    required this.id,
    required this.title,
    required this.targetRole,
    required this.weeklyHourBudget,
    required this.experienceLevel,
    required this.webSearchEnabled,
    this.roadmap,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a copy of this [SkillSession] with updated fields.
  ///
  /// To clear [roadmap] to null, pass `clearRoadmap: true`.
  SkillSession copyWith({
    String? id,
    String? title,
    String? targetRole,
    int? weeklyHourBudget,
    String? experienceLevel,
    bool? webSearchEnabled,
    SkillRoadmap? roadmap,
    bool clearRoadmap = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SkillSession(
      id: id ?? this.id,
      title: title ?? this.title,
      targetRole: targetRole ?? this.targetRole,
      weeklyHourBudget: weeklyHourBudget ?? this.weeklyHourBudget,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      webSearchEnabled: webSearchEnabled ?? this.webSearchEnabled,
      roadmap: clearRoadmap ? null : (roadmap ?? this.roadmap),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Serializes this [SkillSession] to a JSON-compatible [Map].
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'targetRole': targetRole,
      'weeklyHourBudget': weeklyHourBudget,
      'experienceLevel': experienceLevel,
      'webSearchEnabled': webSearchEnabled,
      'roadmap': roadmap?.toMap(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Deserializes a [Map] into a [SkillSession] domain aggregate root.
  factory SkillSession.fromMap(Map<String, dynamic> map) {
    return SkillSession(
      id: (map['id'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      targetRole: (map['targetRole'] as String?) ?? '',
      weeklyHourBudget: (map['weeklyHourBudget'] as num?)?.toInt() ?? 5,
      experienceLevel: map['experienceLevel'] as String? ?? 'Intermediate',
      webSearchEnabled: map['webSearchEnabled'] as bool? ?? true,
      roadmap: map['roadmap'] != null
          ? SkillRoadmap.fromMap(map['roadmap'] as Map<String, dynamic>)
          : null,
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

  /// Encodes this session as a JSON string.
  String toJson() => json.encode(toMap());

  /// Deserializes a JSON string or Map source into a [SkillSession].
  factory SkillSession.fromJson(dynamic source) {
    if (source is String) {
      return SkillSession.fromMap(json.decode(source) as Map<String, dynamic>);
    } else if (source is Map<String, dynamic>) {
      return SkillSession.fromMap(source);
    } else {
      throw FormatException('Invalid JSON source for SkillSession');
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is SkillSession &&
        other.runtimeType == runtimeType &&
        other.id == id &&
        other.title == title &&
        other.targetRole == targetRole &&
        other.weeklyHourBudget == weeklyHourBudget &&
        other.experienceLevel == experienceLevel &&
        other.webSearchEnabled == webSearchEnabled &&
        other.roadmap == roadmap &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      title,
      targetRole,
      weeklyHourBudget,
      experienceLevel,
      webSearchEnabled,
      roadmap,
      createdAt,
      updatedAt,
    );
  }

  @override
  String toString() {
    return 'SkillSession(id: $id, title: $title, targetRole: $targetRole, weeklyHourBudget: $weeklyHourBudget, hasRoadmap: ${roadmap != null})';
  }
}
