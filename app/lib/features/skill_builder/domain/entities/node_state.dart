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

  /// Alias for [toJson] returning string name.
  String toMap() => name;

  /// Parses a raw string into a [NodeState], defaulting to [NodeState.notStarted] if invalid or null.
  static NodeState fromJson(String? value) {
    if (value == null) return NodeState.notStarted;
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
        return NodeState.notStarted;
      default:
        return NodeState.values.firstWhere(
          (e) => e.name == value,
          orElse: () => NodeState.notStarted,
        );
    }
  }

  /// Alias for [fromJson] for string-based deserialization.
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

  /// Helper getter to check if node prerequisite condition is satisfied (completed or skipped).
  bool get isSatisfied => isCompleted || isSkipped;
}

/// Extension providing backwards-compatible static accessors for NodeState deserialization.
extension NodeStateX on NodeState {
  static NodeState fromString(String? value) => NodeState.fromString(value);
  static NodeState fromJson(String? value) => NodeState.fromJson(value);
}
