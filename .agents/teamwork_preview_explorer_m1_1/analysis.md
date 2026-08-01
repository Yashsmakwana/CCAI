# Architectural Design: Core Primitive Domain Value Objects & Enums

> **Author**: M1 Domain Explorer 1  
> **Target Path**: `lib/features/skill_builder/domain/entities/`  
> **Status**: Comprehensive Analysis & Implementation Specification  
> **Milestone**: M1 - Domain Models & Entities  

---

## 1. Executive Summary & Overview

This document presents the detailed architectural design and production-grade Dart specification for the core primitive domain value objects and enums of the **Skill Builder Agent** in CareerCraft AI (CCAI).

The three primitive domain components designed herein are:
1. **`NodeState` Enum**: Represents the completion state of an individual DAG skill node (`notStarted`, `inProgress`, `completed`, `skipped`) with string serialization helpers and convenience extension methods.
2. **`SkillResource` Entity**: Immutable entity representing learning resources attached to skill nodes, supporting both static AI knowledge and real-time Tavily search web results (`id`, `title`, `url`, `snippet`/`description`, `type`, `isRealtimeWebResult`).
3. **`SkillQuizQuestion` Entity**: Immutable entity representing AI-generated competency assessment questions used in the interactive Skill Grind modal (`id`, `question`, `options`, `correctAnswerIndex`, `explanation`).

These primitives serve as foundational building blocks for higher-order domain entities (`SkillNode`, `SkillRoadmap`, `SkillSession`) and Isar data storage layers (`SkillRoadmapIsar`, `SkillSessionIsar`).

---

## 2. Component Design & Technical Specifications

### 2.1 NodeState Enum (`node_state.dart`)

#### Purpose
`NodeState` captures the four valid lifecycle states of a DAG node in a Skill Builder roadmap. Node states drive the progression engine: unlocking downstream dependent nodes when upstream dependencies reach a finished state (`completed` or `skipped`).

#### String Serialization Rationale
Isar and JSON data layers store enum values as raw strings (or indices). String-based serialization (`'notStarted'`, `'inProgress'`, `'completed'`, `'skipped'`) is chosen over ordinal indices to prevent data corruption during future enum re-orderings or additions.

#### Code Specification
```dart
/// Represents the completion/progression state of a single DAG node in a Skill Roadmap.
enum NodeState {
  /// Node has not been started yet by the user.
  notStarted,

  /// Node is currently being actively studied/pursued.
  inProgress,

  /// Node has been completed (either directly or via quiz grind).
  completed,

  /// Node was manually skipped by the user.
  skipped;

  /// Serializes [NodeState] to a raw string for JSON/Isar storage.
  String toJson() => name;

  /// Parses a raw string into a [NodeState], defaulting to [NodeState.notStarted] if invalid or null.
  static NodeState fromJson(String? value) {
    if (value == null) return NodeState.notStarted;
    return NodeState.values.firstWhere(
      (e) => e.name == value,
      orElse: () => NodeState.notStarted,
    );
  }

  /// Alias for [fromJson] for string-based serialization/deserialization.
  static NodeState fromString(String? value) => fromJson(value);

  /// Helper getter to check if node is completed.
  bool get isCompleted => this == NodeState.completed;

  /// Helper getter to check if node is in progress.
  bool get isInProgress => this == NodeState.inProgress;

  /// Helper getter to check if node is skipped.
  bool get isSkipped => this == NodeState.skipped;

  /// Helper getter to check if node is not started.
  bool get isNotStarted => this == NodeState.notStarted;

  /// Helper getter to check if node counts towards roadmap completion (completed or skipped).
  bool get isFinished => isCompleted || isSkipped;
}
```

---

### 2.2 SkillResource Entity (`skill_resource.dart`)

#### Purpose
`SkillResource` represents a reference link or educational document attached to a skill node. It includes an `isRealtimeWebResult` flag to distinguish between offline model knowledge and live Tavily Web Search results.

#### Dual Naming Compatibility (`snippet` vs `description`)
To guarantee compatibility across LLM JSON outputs and downstream UI components, `snippet` is the primary field, while a convenience getter `description` and `fromMap` fallback map key `description` are included.

#### Code Specification
```dart
import 'package:flutter/foundation.dart';

/// Immutable domain entity representing a learning resource attached to a skill node.
/// Can be sourced from model knowledge or fetched in real-time via Tavily Web Search.
@immutable
class SkillResource {
  /// Unique identifier for the resource.
  final String id;

  /// Title or heading of the learning resource.
  final String title;

  /// Direct web URL to access the resource.
  final String url;

  /// Short snippet or summary description of the resource content.
  final String snippet;

  /// Type category of the resource (e.g., 'documentation', 'tutorial', 'video', 'github', 'article').
  final String type;

  /// Indicates whether this resource was fetched via real-time Tavily Web Search.
  final bool isRealtimeWebResult;

  /// Creates a new immutable [SkillResource] instance.
  const SkillResource({
    required this.id,
    required this.title,
    required this.url,
    required this.snippet,
    required this.type,
    this.isRealtimeWebResult = false,
  });

  /// Convenience getter providing backward compatibility for callers expecting `description`.
  String get description => snippet;

  /// Creates a copy of this [SkillResource] with the given fields updated.
  SkillResource copyWith({
    String? id,
    String? title,
    String? url,
    String? snippet,
    String? description,
    String? type,
    bool? isRealtimeWebResult,
  }) {
    return SkillResource(
      id: id ?? this.id,
      title: title ?? this.title,
      url: url ?? this.url,
      snippet: snippet ?? description ?? this.snippet,
      type: type ?? this.type,
      isRealtimeWebResult: isRealtimeWebResult ?? this.isRealtimeWebResult,
    );
  }

  /// Converts this [SkillResource] into a serializable Map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'url': url,
      'snippet': snippet,
      'type': type,
      'isRealtimeWebResult': isRealtimeWebResult,
    };
  }

  /// Factory constructor to construct a [SkillResource] from a Map.
  factory SkillResource.fromMap(Map<String, dynamic> map) {
    return SkillResource(
      id: (map['id'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      url: (map['url'] as String?) ?? '',
      snippet: (map['snippet'] as String?) ?? (map['description'] as String?) ?? '',
      type: (map['type'] as String?) ?? 'documentation',
      isRealtimeWebResult: (map['isRealtimeWebResult'] as bool?) ?? false,
    );
  }

  /// Alias for JSON serialization to Map.
  Map<String, dynamic> toJson() => toMap();

  /// Alias for JSON deserialization from Map.
  factory SkillResource.fromJson(Map<String, dynamic> json) => SkillResource.fromMap(json);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SkillResource &&
        other.runtimeType == runtimeType &&
        other.id == id &&
        other.title == title &&
        other.url == url &&
        other.snippet == snippet &&
        other.type == type &&
        other.isRealtimeWebResult == isRealtimeWebResult;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      title,
      url,
      snippet,
      type,
      isRealtimeWebResult,
    );
  }

  @override
  String toString() {
    return 'SkillResource(id: $id, title: $title, url: $url, snippet: $snippet, type: $type, isRealtimeWebResult: $isRealtimeWebResult)';
  }
}
```

---

### 2.3 SkillQuizQuestion Entity (`skill_quiz_question.dart`)

#### Purpose
`SkillQuizQuestion` models individual questions in the interactive AI competency test modal (`QuizGrindModal`). Deep equality for `options` list is handled via Flutter's `listEquals` utility, and deep hashing via `Object.hashAll`.

#### Code Specification
```dart
import 'package:flutter/foundation.dart';

/// Immutable domain entity representing a single quiz question used in the Skill Grind competency test.
@immutable
class SkillQuizQuestion {
  /// Unique identifier for the quiz question.
  final String id;

  /// The text prompt of the question.
  final String question;

  /// List of multiple choice options.
  final List<String> options;

  /// Zero-based index of the correct answer within [options].
  final int correctAnswerIndex;

  /// Detailed explanation of why the correct answer is right.
  final String explanation;

  /// Creates a new immutable [SkillQuizQuestion] instance.
  const SkillQuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.explanation,
  });

  /// Creates a copy of this [SkillQuizQuestion] with the given fields updated.
  SkillQuizQuestion copyWith({
    String? id,
    String? question,
    List<String>? options,
    int? correctAnswerIndex,
    String? explanation,
  }) {
    return SkillQuizQuestion(
      id: id ?? this.id,
      question: question ?? this.question,
      options: options ?? this.options,
      correctAnswerIndex: correctAnswerIndex ?? this.correctAnswerIndex,
      explanation: explanation ?? this.explanation,
    );
  }

  /// Converts this [SkillQuizQuestion] into a serializable Map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'question': question,
      'options': options,
      'correctAnswerIndex': correctAnswerIndex,
      'explanation': explanation,
    };
  }

  /// Factory constructor to construct a [SkillQuizQuestion] from a Map.
  factory SkillQuizQuestion.fromMap(Map<String, dynamic> map) {
    return SkillQuizQuestion(
      id: (map['id'] as String?) ?? '',
      question: (map['question'] as String?) ?? '',
      options: (map['options'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const <String>[],
      correctAnswerIndex: (map['correctAnswerIndex'] as int?) ?? 0,
      explanation: (map['explanation'] as String?) ?? '',
    );
  }

  /// Alias for JSON serialization to Map.
  Map<String, dynamic> toJson() => toMap();

  /// Alias for JSON deserialization from Map.
  factory SkillQuizQuestion.fromJson(Map<String, dynamic> json) => SkillQuizQuestion.fromMap(json);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SkillQuizQuestion &&
        other.runtimeType == runtimeType &&
        other.id == id &&
        other.question == question &&
        listEquals(other.options, options) &&
        other.correctAnswerIndex == correctAnswerIndex &&
        other.explanation == explanation;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      question,
      Object.hashAll(options),
      correctAnswerIndex,
      explanation,
    );
  }

  @override
  String toString() {
    return 'SkillQuizQuestion(id: $id, question: $question, options: ${options.length} items, correctAnswerIndex: $correctAnswerIndex, explanation: $explanation)';
  }
}
```

---

## 3. Data Flow & Integration Matrix

```
+-------------------------------------------------------------------------------+
|                             Domain Primitives                                 |
|  +------------------+     +--------------------+     +---------------------+  |
|  |    NodeState     |     |   SkillResource    |     |  SkillQuizQuestion  |  |
|  +--------+---------+     +---------+----------+     +----------+----------+  |
+-----------|-------------------------|---------------------------|-------------+
            |                         |                           |
            v                         v                           v
+-------------------------------------------------------------------------------+
|                            Higher Domain Entities                             |
|  +-------------------------------------------------------------------------+  |
|  | SkillNode (state: NodeState, resources: List<SkillResource>,             |  |
|  |            quizQuestions: List<SkillQuizQuestion>)                      |  |
|  +-------------------------------------------------------------------------+  |
|  | SkillRoadmap (nodes: Map<String, SkillNode>)                            |  |
|  +-------------------------------------------------------------------------+  |
+-------------------------------------------------------------------------------+
            |
            v
+-------------------------------------------------------------------------------+
|                               Isar Data Layer                                 |
|  SkillRoadmapIsar, SkillSessionIsar JSON & Embedded Mappers                   |
+-------------------------------------------------------------------------------+
```

---

## 4. Verification & Testing Strategy

To ensure 100% compliance with CCAI quality gates:
1. **Serialization Roundtrip Verification**: Verify that `entity.toMap()` -> `Entity.fromMap()` preserves exact object state and equality (`entity == restoredEntity`).
2. **Enum String Verification**: Ensure `NodeState.fromJson('inProgress') == NodeState.inProgress` and invalid string `'invalid'` defaults to `NodeState.notStarted`.
3. **Deep List Equality Verification**: Test `SkillQuizQuestion` equality when options lists are identical vs modified.
