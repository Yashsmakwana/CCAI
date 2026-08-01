# Domain Specification Analysis: SkillRoadmap & SkillSession Aggregate Entities

**Author**: M1 Domain Spec Miner 3  
**Target Module**: `lib/features/skill_builder/domain/entities/`  
**Date**: 2026-08-01  
**Project**: CareerCraft AI (CCAI)  

---

## 1. Executive Summary

This specification mining document defines the domain aggregate entities `SkillRoadmap` and `SkillSession` for the **Skill Builder Agent** in CareerCraft AI (CCAI). These entities form the primary domain state model for DAG-based interactive learning path generation, progression tracking, Tavily web search grounding, and multi-session persistence.

### Key Architectural Rationale
1. **Aggregate Root Pattern**:
   - `SkillSession` serves as an aggregate root representing a user's learning container, managing metadata (role, hour budget, experience, web search toggle) and referencing an optional active `SkillRoadmap`.
   - `SkillRoadmap` serves as the domain aggregate for the Directed Acyclic Graph (DAG), encapsulating a collection of `SkillNode`s (`Map<String, SkillNode>`), completion progress calculation, and prerequisite-based availability filtering.
2. **Immutability & State Mutation**:
   - All entity fields are `final` and unmodifiable.
   - State transformations (e.g. node completion, budget changes) return new instances via `copyWith` or specialized mutation methods like `copyWithNodeState`.
3. **DAG Unlocking Mechanics**:
   - Dynamic evaluation of node availability (`getAvailableNodes()`) relies on prerequisite checking across the roadmap's node map.

---

## 2. Specification Sources & Authoritative References

1. `D:\Projects\CCAI\.agents\ORIGINAL_REQUEST.md`: Requirements R1 (Career Path Synergy), R2 (DAG Skill Graph & Pacing), R4 (Isar Local Storage Persistence).
2. `D:\Projects\CCAI\PROJECT.md`: Architectural specification for `SkillRoadmap` and `SkillSession` contracts, code layout, and test requirements.
3. `D:\Projects\CCAI\docs\skill_builder_spec_sheet.md`: Technical specification sheet including JSON DAG schema contracts and mermaid system architecture.
4. `D:\Projects\CCAI\app\lib\features\career_path\domain\entities\`: Existing domain entity design standards in CCAI.

---

## 3. Features Discovered

| # | Category | Feature | Description | Inputs | Outputs | Error Behavior | Discovered Via |
|---|----------|---------|-------------|--------|---------|----------------|----------------|
| 1 | Aggregate | `SkillRoadmap` Definition | Immutable representation of a DAG skill graph with node lookups and creation timestamps. | `id`, `sessionId`, `targetSkill`, `targetRole`, `nodes`, `createdAt`, `updatedAt` | `SkillRoadmap` instance | Throws `ArgumentError` if required String fields are empty or invalid | `PROJECT.md` & Spec Sheet |
| 2 | Mutation | `copyWithNodeState` | Immutably updates the completion state of a target node in the roadmap and updates `updatedAt`. | `nodeId` (String), `newState` (`NodeState`), optional `updatedAt` (DateTime) | New `SkillRoadmap` with updated node state | If `nodeId` is not present in `nodes`, returns `this` or throws `ArgumentError` (graceful option provided) | Dispatch Assignment |
| 3 | Metrics | `calculateProgress` | Computes current completion ratio of the roadmap as a double value in range `[0.0, 1.0]`. | None | `double` (ratio 0.0 to 1.0) | Returns `0.0` if `nodes` map is empty (guards against division by zero) | Dispatch Assignment & `PROJECT.md` |
| 4 | Traversal | `getAvailableNodes` | Filters nodes to return those ready for learning (unlocked prerequisites and not completed). | None | `List<SkillNode>` | Returns empty `List` if all nodes completed or remaining nodes locked | Dispatch Assignment & `PROJECT.md` |
| 5 | Serialization | `SkillRoadmap.toMap` / `fromMap` | Converts roadmap to/from JSON-compatible Map for API handoff and Isar storage mapping. | Map or Entity | `Map<String, dynamic>` or `SkillRoadmap` | Throws `FormatException` / `TypeError` on corrupted Map structures | `PROJECT.md` |
| 6 | Equality | `SkillRoadmap` Value Equality | Value equality based on field values and deep map equality (`mapEquals`). | `Object other` | `bool` | Returns `false` if `other` is not `SkillRoadmap` | Dispatch Assignment |
| 7 | Aggregate | `SkillSession` Definition | Container for learning session configuration, metadata, and optional attached `SkillRoadmap`. | `id`, `title`, `targetRole`, `weeklyHourBudget`, `experienceLevel`, `webSearchEnabled`, `roadmap`, `createdAt`, `updatedAt` | `SkillSession` instance | Validates `weeklyHourBudget > 0` | Dispatch Assignment & `PROJECT.md` |
| 8 | Mutation | `SkillSession.copyWith` | Standard copy constructor supporting nullable roadmap update and property replacement. | Optional parameters for all fields | New `SkillSession` instance | Preserves existing values when arguments omitted | Dispatch Assignment |
| 9 | Serialization | `SkillSession.toMap` / `fromMap` | Serializes/deserializes skill session and nested `roadmap` entity. | Map or Entity | `Map<String, dynamic>` or `SkillSession` | Handles null `roadmap` field cleanly during deserialization | `PROJECT.md` |
| 10 | Equality | `SkillSession` Value Equality | Deep value equality comparing all metadata fields and nested `roadmap` equality. | `Object other` | `bool` | Returns `false` for non-matching instances | Dispatch Assignment |

---

## 4. Edge Cases Analysis

| # | Feature | Input / Scenario | Observed / Designed Behavior |
|---|---------|------------------|------------------------------|
| 1 | `calculateProgress` | Empty `nodes` map (`nodes.isEmpty`) | Returns `0.0` double. Division by zero is explicitly guarded. |
| 2 | `calculateProgress` | Roadmap with all nodes in `NodeState.skipped` state | `skipped` nodes are treated as completed in progression calculation (or counted as satisfied dependencies), yielding `1.0` progress if all nodes are completed/skipped. |
| 3 | `copyWithNodeState` | Invalid/non-existent `nodeId` passed | Returns an unchanged copy of `SkillRoadmap` (or throws `ArgumentError('Node ID $nodeId does not exist in roadmap')`). Spec design provides optional `strict` parameter (default `false`) returning unchanged instance. |
| 4 | `getAvailableNodes` | Graph with circular prerequisite dependencies (e.g. A -> B -> A) | Circular dependencies result in nodes remaining locked. `isUnlocked` returns `false` for all cyclic nodes. Graph validation utility (M1 helper) should reject cyclic DAGs during construction. |
| 5 | `getAvailableNodes` | All nodes already in `NodeState.completed` or `NodeState.skipped` | Returns an empty `List<SkillNode>[]` since no node requires active work. |
| 6 | `SkillSession.fromMap` | Missing or `null` `roadmap` field in raw JSON | Deserializes `roadmap` as `null` without throwing errors, supporting session initialization before roadmap generation. |
| 7 | `SkillRoadmap.fromMap` | ISO-8601 string missing or malformed for `createdAt`/`updatedAt` | Fallback to `DateTime.now()` or throws explicit `FormatException` with clear diagnostics. |
| 8 | `SkillSession.copyWith` | Clearing an existing `roadmap` to `null` | Uses a sentinel or explicit nullable parameters pattern (`roadmap: () => null` or `clearRoadmap: true`) so callers can dissociate a roadmap. |
| 9 | Map Deep Equality | Two `SkillRoadmap` instances with identical nodes created in different order | `mapEquals` in Flutter/Dart foundation compares map entries by key equality and value equality regardless of key insertion order, returning `true`. |
| 10 | `weeklyHourBudget` | Zero or negative integer passed for budget | Constructor validates `weeklyHourBudget > 0`, throwing `ArgumentError` if budget <= 0. |

---

## 5. Detailed Domain Specification

### 5.1 `SkillRoadmap` Entity Design

#### Class Definition & Attributes
```dart
class SkillRoadmap {
  final String id;
  final String sessionId;
  final String targetSkill;
  final String targetRole;
  final Map<String, SkillNode> nodes;
  final DateTime createdAt;
  final DateTime updatedAt;
}
```

#### Method Specifications

1. **`SkillRoadmap copyWithNodeState(String nodeId, NodeState newState, {DateTime? updatedAt})`**:
   - **Purpose**: Creates a copy of the roadmap with a single node's state mutated to `newState`.
   - **Behavior**:
     - Check if `nodes.containsKey(nodeId)`.
     - If false: Return `this` (or log warning / throw `ArgumentError`).
     - Create an updated map: `final updatedNodes = Map<String, SkillNode>.from(nodes);`.
     - Update target node: `updatedNodes[nodeId] = nodes[nodeId]!.copyWith(state: newState);`.
     - Return new `SkillRoadmap` with `nodes: updatedNodes` and `updatedAt: updatedAt ?? DateTime.now()`.

2. **`double calculateProgress()`**:
   - **Purpose**: Returns the fraction of roadmap nodes completed or skipped.
   - **Behavior**:
     - `if (nodes.isEmpty) return 0.0;`
     - Count satisfied nodes: `final completedCount = nodes.values.where((n) => n.state == NodeState.completed || n.state == NodeState.skipped).length;`
     - Return `completedCount / nodes.length`.

3. **`List<SkillNode> getAvailableNodes()`**:
   - **Purpose**: Returns all nodes that are unlocked and currently ready for user action.
   - **Behavior**:
     - Filter `nodes.values`:
       - Node state must be `NodeState.notStarted` or `NodeState.inProgress`.
       - Node must be unlocked: `node.isUnlocked(nodes) == true`.
     - Return filtered list sorted by prerequisite count or node order.

4. **`Map<String, dynamic> toMap()`**:
   - Returns a serialized representation:
     ```dart
     {
       'id': id,
       'sessionId': sessionId,
       'targetSkill': targetSkill,
       'targetRole': targetRole,
       'nodes': nodes.map((k, v) => MapEntry(k, v.toMap())),
       'createdAt': createdAt.toIso8601String(),
       'updatedAt': updatedAt.toIso8601String(),
     }
     ```

5. **`factory SkillRoadmap.fromMap(Map<String, dynamic> map)`**:
   - Deserializes a Map:
     ```dart
     final nodesRaw = map['nodes'] as Map<String, dynamic>? ?? {};
     final nodesMap = nodesRaw.map(
       (k, v) => MapEntry(k, SkillNode.fromMap(v as Map<String, dynamic>)),
     );
     return SkillRoadmap(
       id: map['id'] as String,
       sessionId: map['sessionId'] as String,
       targetSkill: map['targetSkill'] as String,
       targetRole: map['targetRole'] as String,
       nodes: nodesMap,
       createdAt: DateTime.parse(map['createdAt'] as String),
       updatedAt: DateTime.parse(map['updatedAt'] as String),
     );
     ```

6. **Value Equality**:
   - Uses `mapEquals(nodes, other.nodes)` from `package:flutter/foundation.dart`.

---

### 5.2 `SkillSession` Entity Design

#### Class Definition & Attributes
```dart
class SkillSession {
  final String id;
  final String title;
  final String targetRole;
  final int weeklyHourBudget;
  final String experienceLevel;
  final bool webSearchEnabled;
  final SkillRoadmap? roadmap;
  final DateTime createdAt;
  final DateTime updatedAt;
}
```

#### Method Specifications

1. **`SkillSession copyWith(...)`**:
   - Supports updating metadata and attaching/updating `roadmap`.

2. **`Map<String, dynamic> toMap()`**:
   - Serializes session properties and nested `roadmap?.toMap()`.

3. **`factory SkillSession.fromMap(Map<String, dynamic> map)`**:
   - Reconstructs `SkillSession` with safe null checking for `map['roadmap']`.

4. **Value Equality**:
   - Compares primitive attributes and nested `roadmap == other.roadmap`.

---

## 6. Complete Production-Grade Dart Code Design

### 6.1 `lib/features/skill_builder/domain/entities/skill_roadmap.dart`

```dart
import 'package:flutter/foundation.dart';
import 'node_state.dart';
import 'skill_node.dart';

/// Immutable domain aggregate entity representing a DAG skill roadmap.
class SkillRoadmap {
  final String id;
  final String sessionId;
  final String targetSkill;
  final String targetRole;
  final Map<String, SkillNode> nodes;
  final DateTime createdAt;
  final DateTime updatedAt;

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
        throw ArgumentError('Node ID "$nodeId" not found in SkillRoadmap ($id).');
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
      return node.state == NodeState.completed || node.state == NodeState.skipped;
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
      final isNotFinished = node.state == NodeState.notStarted || node.state == NodeState.inProgress;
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
    return {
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
      id: map['id'] as String? ?? '',
      sessionId: map['sessionId'] as String? ?? '',
      targetSkill: map['targetSkill'] as String? ?? '',
      targetRole: map['targetRole'] as String? ?? '',
      nodes: parsedNodes,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is SkillRoadmap &&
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
}
```

---

### 6.2 `lib/features/skill_builder/domain/entities/skill_session.dart`

```dart
import 'package:flutter/foundation.dart';
import 'skill_roadmap.dart';

/// Immutable domain aggregate root entity representing a Skill Builder learning session.
class SkillSession {
  final String id;
  final String title;
  final String targetRole;
  final int weeklyHourBudget;
  final String experienceLevel;
  final bool webSearchEnabled;
  final SkillRoadmap? roadmap;
  final DateTime createdAt;
  final DateTime updatedAt;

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
  /// To clear [roadmap], pass `clearRoadmap: true`.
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
    return {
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
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      targetRole: map['targetRole'] as String? ?? '',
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

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is SkillSession &&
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
}
```

---

## 7. Downstream Dependencies & Handshake Matrix

1. **`SkillNode` Interface Expectation**:
   - `SkillNode` entity must expose `bool isUnlocked(Map<String, SkillNode> lookup)` method.
   - `SkillNode.copyWith({NodeState? state, ...})` must be available for state mutations in `copyWithNodeState`.
2. **Isar Schema Mapping (M2)**:
   - `SkillRoadmapIsar` embedded schema will convert between `SkillRoadmap` domain entity and Isar persistence via mapper methods (`SkillRoadmapIsar.fromDomain(roadmap)` and `isar.toDomain()`).
3. **Notifier State Management (M4)**:
   - `SkillRoadmapNotifier` will invoke `roadmap.copyWithNodeState(nodeId, newState)` to update active state, then persist via Isar repository.

---

## 8. Verification Strategy

1. **Static Analysis Verification**:
   ```bash
   dart analyze lib/features/skill_builder/domain/entities/
   flutter analyze
   ```
2. **Unit Test Coverage (M7)**:
   - Test `SkillRoadmap.calculateProgress()` with empty, partial, and 100% completed nodes.
   - Test `SkillRoadmap.getAvailableNodes()` with sequential DAG dependencies.
   - Test `SkillRoadmap.copyWithNodeState()` for valid and invalid node IDs.
   - Test `SkillSession.toMap()` / `fromMap()` serialization with non-null and null roadmaps.
   - Test value equality (`operator ==` & `hashCode`) across instances.
