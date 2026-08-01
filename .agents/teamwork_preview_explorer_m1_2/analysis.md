# Technical Design & Analysis: `SkillNode` Domain Entity (Skill Builder Agent)

> **Agent**: M1 Domain Explorer 2  
> **Workspace**: `D:\Projects\CCAI\.agents\teamwork_preview_explorer_m1_2`  
> **Target Module**: `lib/features/skill_builder/domain/entities/skill_node.dart`  
> **Date**: 2026-08-01  

---

## 1. Executive Summary

This document provides the production-grade domain entity design for `SkillNode` within the **Skill Builder Agent** feature of CareerCraft AI (CCAI).

The `SkillNode` entity represents a discrete skill milestone in a Directed Acyclic Graph (DAG) skill roadmap. It encapsulates core node properties, prerequisite links, learning resources, key topic checklists, competency quiz questions, interactive completion states, DAG unlock logic, copy-with immutability, JSON serialization/deserialization, and value equality.

---

## 2. Architecture & Domain Model Hierarchy

```
                    ┌─────────────────────────┐
                    │        NodeState        │
                    │         (Enum)          │
                    │  - notStarted           │
                    │  - inProgress           │
                    │  - completed            │
                    │  - skipped              │
                    └────────────▲────────────┘
                                 │
                                 │ state
                                 │
┌────────────────────────┐  1  * │ *  1 ┌─────────────────────────┐
│     SkillResource      │───────┼─────│        SkillNode        │
│  - title               │       │     │  - id                   │
│  - url                 │       │     │  - title                │
│  - type                │       │     │  - description          │
│  - isGrounded          │       │     │  - estimatedHours       │
│  - snippet             │       │     │  - prerequisiteIds      │
└────────────────────────┘       │     │  - keyTopics            │
                                 │     └────────────▲────────────┘
                                 │                  │
┌────────────────────────┐  1  * │                  │ 1  *
│   SkillQuizQuestion    │───────┘                  │
│  - id                  │                          │
│  - question            │                          │
│  - options             │                          │
│  - correctOptionIndex  │                          │
│  - explanation         │                          │
└────────────────────────┘                          │
                                                    │ nodes (Map<String, SkillNode>)
                                                    │
                                       ┌────────────┴────────────┐
                                       │      SkillRoadmap       │
                                       │  - id                   │
                                       │  - sessionId            │
                                       │  - targetSkill          │
                                       │  - targetRole           │
                                       │  - nodes                │
                                       └─────────────────────────┘
```

---

## 3. Supporting Value Objects & Entities

### 3.1 `NodeState` Enum
File: `lib/features/skill_builder/domain/entities/node_state.dart`

```dart
enum NodeState {
  notStarted,
  inProgress,
  completed,
  skipped;

  /// Returns true if this state counts as satisfied for prerequisite checks.
  bool get isSatisfied => this == NodeState.completed || this == NodeState.skipped;

  /// Serialization helper to string.
  String toMap() => name;

  /// Deserialization factory from String.
  static NodeState fromString(String? value) {
    switch (value) {
      case 'inProgress':
      case 'in_progress':
        return NodeState.inProgress;
      case 'completed':
        return NodeState.completed;
      case 'skipped':
        return NodeState.skipped;
      case 'notStarted':
      case 'not_started':
      default:
        return NodeState.notStarted;
    }
  }
}
```

### 3.2 `SkillResource` Entity
File: `lib/features/skill_builder/domain/entities/skill_resource.dart`

```dart
import 'package:flutter/foundation.dart';

@immutable
class SkillResource {
  final String title;
  final String url;
  final String type; // e.g. "documentation", "video", "article", "repository"
  final bool isGrounded; // true if fetched via Tavily Web Search
  final String? snippet;

  const SkillResource({
    required this.title,
    required this.url,
    this.type = 'documentation',
    this.isGrounded = false,
    this.snippet,
  });

  SkillResource copyWith({
    String? title,
    String? url,
    String? type,
    bool? isGrounded,
    String? snippet,
  }) {
    return SkillResource(
      title: title ?? this.title,
      url: url ?? this.url,
      type: type ?? this.type,
      isGrounded: isGrounded ?? this.isGrounded,
      snippet: snippet ?? this.snippet,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'url': url,
      'type': type,
      'isGrounded': isGrounded,
      'snippet': snippet,
    };
  }

  factory SkillResource.fromMap(Map<String, dynamic> map) {
    return SkillResource(
      title: map['title'] as String? ?? '',
      url: map['url'] as String? ?? '',
      type: map['type'] as String? ?? 'documentation',
      isGrounded: map['isGrounded'] as bool? ?? false,
      snippet: map['snippet'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SkillResource &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          url == other.url &&
          type == other.type &&
          isGrounded == other.isGrounded &&
          snippet == other.snippet;

  @override
  int get hashCode =>
      title.hashCode ^
      url.hashCode ^
      type.hashCode ^
      isGrounded.hashCode ^
      snippet.hashCode;
}
```

### 3.3 `SkillQuizQuestion` Entity
File: `lib/features/skill_builder/domain/entities/skill_quiz_question.dart`

```dart
import 'package:flutter/foundation.dart';

@immutable
class SkillQuizQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctOptionIndex;
  final String explanation;

  const SkillQuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctOptionIndex,
    required this.explanation,
  });

  SkillQuizQuestion copyWith({
    String? id,
    String? question,
    List<String>? options,
    int? correctOptionIndex,
    String? explanation,
  }) {
    return SkillQuizQuestion(
      id: id ?? this.id,
      question: question ?? this.question,
      options: options ?? this.options,
      correctOptionIndex: correctOptionIndex ?? this.correctOptionIndex,
      explanation: explanation ?? this.explanation,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question': question,
      'options': options,
      'correctOptionIndex': correctOptionIndex,
      'explanation': explanation,
    };
  }

  factory SkillQuizQuestion.fromMap(Map<String, dynamic> map) {
    return SkillQuizQuestion(
      id: map['id'] as String? ?? '',
      question: map['question'] as String? ?? '',
      options: (map['options'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      correctOptionIndex: (map['correctOptionIndex'] as num?)?.toInt() ?? 0,
      explanation: map['explanation'] as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SkillQuizQuestion &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          question == other.question &&
          listEquals(options, other.options) &&
          correctOptionIndex == other.correctOptionIndex &&
          explanation == other.explanation;

  @override
  int get hashCode =>
      id.hashCode ^
      question.hashCode ^
      Object.hashAll(options) ^
      correctOptionIndex.hashCode ^
      explanation.hashCode;
}
```

---

## 4. Full Design Specification: `SkillNode` Entity

File Path: `lib/features/skill_builder/domain/entities/skill_node.dart`

```dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'node_state.dart';
import 'skill_quiz_question.dart';
import 'skill_resource.dart';

/// Immutable domain entity representing a single node in a Skill DAG Roadmap.
@immutable
class SkillNode {
  final String id;
  final String title;
  final String description;
  final int estimatedHours;
  final NodeState state;
  final List<String> prerequisiteIds;
  final List<SkillResource> resources;
  final List<String> keyTopics;
  final List<SkillQuizQuestion> quizQuestions;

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

  /// Convenience getters for UI state checks
  bool get isCompleted => state == NodeState.completed;
  bool get isSkipped => state == NodeState.skipped;
  bool get isInProgress => state == NodeState.inProgress;
  bool get isNotStarted => state == NodeState.notStarted;
  bool get isSatisfied => state.isSatisfied;

  // ===========================================================================
  // Immutability: copyWith
  // ===========================================================================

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

  Map<String, dynamic> toMap() {
    return {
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

  factory SkillNode.fromMap(Map<String, dynamic> map) {
    return SkillNode(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      estimatedHours: (map['estimatedHours'] as num?)?.toInt() ?? 0,
      state: NodeStateX.fromString(map['state'] as String?),
      prerequisiteIds: (map['prerequisiteIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      resources: (map['resources'] as List<dynamic>?)
              ?.map((x) => SkillResource.fromMap(x as Map<String, dynamic>))
              .toList() ??
          const [],
      keyTopics: (map['keyTopics'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      quizQuestions: (map['quizQuestions'] as List<dynamic>?)
              ?.map((x) => SkillQuizQuestion.fromMap(x as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  String toJson() => json.encode(toMap());

  factory SkillNode.fromJson(String source) =>
      SkillNode.fromMap(json.decode(source) as Map<String, dynamic>);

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
    return id.hashCode ^
        title.hashCode ^
        description.hashCode ^
        estimatedHours.hashCode ^
        state.hashCode ^
        Object.hashAll(prerequisiteIds) ^
        Object.hashAll(resources) ^
        Object.hashAll(keyTopics) ^
        Object.hashAll(quizQuestions);
  }
}
```

---

## 5. Key Design Rationale & Requirement Verification

| Requirement | Design Verification |
|-------------|---------------------|
| **1. Fields** (`id`, `title`, `description`, `estimatedHours`, `state`, `prerequisiteIds`, `resources`, `keyTopics`, `quizQuestions`) | All 9 required fields are declared as `final` with typed collections (`List<SkillResource>`, `List<SkillQuizQuestion>`, `List<String>`). |
| **2. `isUnlocked` method** | `isUnlocked(Map<String, SkillNode> nodeLookup)` verifies every `prerequisiteId`. If any prerequisite node in `nodeLookup` is missing or has a state other than `completed` or `skipped`, it returns `false`. Returns `true` when empty. |
| **3. `copyWith` and JSON serialization** | `copyWith` returns a new immutable instance with updated values. `toMap()` / `fromMap()` convert nested entities safely using null-aware casting. |
| **4. Value equality** | Uses `listEquals` and `Object.hashAll` across all primitive and collection fields to ensure structural value equality in tests and Riverpod state diffs. |

---

## 6. Unit Testing Strategy

To verify `SkillNode` during implementation, unit tests will validate:
1. `isUnlocked` returns `true` when `prerequisiteIds` is empty.
2. `isUnlocked` returns `true` when all prerequisite nodes are `completed` or `skipped`.
3. `isUnlocked` returns `false` when any prerequisite node is `notStarted` or `inProgress`.
4. `isUnlocked` returns `false` when a prerequisite ID is missing from `nodeLookup`.
5. `copyWith` correctly copies unmodified fields and updates modified fields.
6. `toMap()` and `fromMap()` produce identical instances (round-trip serialization).
7. `operator ==` and `hashCode` report equality for structurally equal instances and inequality when any field differs.
