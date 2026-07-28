/// @repograph
/// version: 1
/// node: PathVersion
/// type: entity
/// depends_on: []
/// owns: []
/// @end
class PathVersion {
  final String id;
  final String sessionId;
  final int versionNumber;
  final String roadmapJson;
  final String changeSummary;
  final DateTime createdAt;

  const PathVersion({
    required this.id,
    required this.sessionId,
    required this.versionNumber,
    required this.roadmapJson,
    required this.changeSummary,
    required this.createdAt,
  });

  PathVersion copyWith({
    String? id,
    String? sessionId,
    int? versionNumber,
    String? roadmapJson,
    String? changeSummary,
    DateTime? createdAt,
  }) {
    return PathVersion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      versionNumber: versionNumber ?? this.versionNumber,
      roadmapJson: roadmapJson ?? this.roadmapJson,
      changeSummary: changeSummary ?? this.changeSummary,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sessionId': sessionId,
      'versionNumber': versionNumber,
      'roadmapJson': roadmapJson,
      'changeSummary': changeSummary,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PathVersion.fromMap(Map<String, dynamic> map) {
    return PathVersion(
      id: map['id'] as String,
      sessionId: map['sessionId'] as String,
      versionNumber: map['versionNumber'] as int,
      roadmapJson: map['roadmapJson'] as String,
      changeSummary: map['changeSummary'] as String? ?? '',
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
