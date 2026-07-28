import 'package:isar/isar.dart';
import '../../domain/entities/path_version.dart';

part 'path_version_isar.g.dart';

/// @repograph
/// version: 1
/// node: PathVersionIsar
/// type: model
/// depends_on:
///   - PathVersion
/// owns: []
/// @end
@collection
class PathVersionIsar {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  String? versionId;

  @Index()
  String? sessionId;

  int versionNumber = 1;
  String? roadmapJson;
  String? changeSummary;
  DateTime? createdAt;

  static PathVersionIsar fromEntity(PathVersion version, int isarId) {
    return PathVersionIsar()
      ..id = isarId
      ..versionId = version.id
      ..sessionId = version.sessionId
      ..versionNumber = version.versionNumber
      ..roadmapJson = version.roadmapJson
      ..changeSummary = version.changeSummary
      ..createdAt = version.createdAt;
  }

  PathVersion toEntity() {
    return PathVersion(
      id: versionId ?? '',
      sessionId: sessionId ?? '',
      versionNumber: versionNumber,
      roadmapJson: roadmapJson ?? '{}',
      changeSummary: changeSummary ?? '',
      createdAt: createdAt ?? DateTime.now(),
    );
  }
}
