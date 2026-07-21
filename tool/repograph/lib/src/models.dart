/// @repograph
/// version: 1
/// node: RepoNode
/// type: class
/// tags:
///   - model
/// @end
class RepoNode {
  final int version;
  final String name;
  final String type;
  final List<String> dependsOn;
  final List<String> owns;
  final List<String> implements;
  final List<String> invariants;
  final List<String> tags;
  final String sourceFile;

  RepoNode({
    required this.version,
    required this.name,
    required this.type,
    this.dependsOn = const [],
    this.owns = const [],
    this.implements = const [],
    this.invariants = const [],
    this.tags = const [],
    required this.sourceFile,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      'depends_on': dependsOn,
      'owns': owns,
      'implements': implements,
      'invariants': invariants,
      'tags': tags,
    };
  }
}

class ValidationError {
  final String message;
  final String? sourceFile;

  ValidationError(this.message, [this.sourceFile]);

  @override
  String toString() {
    if (sourceFile != null) {
      return 'Error in $sourceFile: $message';
    }
    return 'Error: $message';
  }
}

class ValidationWarning {
  final String message;
  final String? sourceFile;

  ValidationWarning(this.message, [this.sourceFile]);

  @override
  String toString() {
    if (sourceFile != null) {
      return 'Warning in $sourceFile: $message';
    }
    return 'Warning: $message';
  }
}
