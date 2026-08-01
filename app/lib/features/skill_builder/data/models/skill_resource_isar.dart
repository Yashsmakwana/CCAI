import 'package:isar/isar.dart';
import '../../domain/entities/skill_resource.dart';

part 'skill_resource_isar.g.dart';

/// Isar embedded model for [SkillResource].
@embedded
class SkillResourceIsar {
  String? id;
  String? title;
  String? url;
  String? snippet;
  String? type;
  bool? isRealtimeWebResult;

  static SkillResourceIsar fromEntity(SkillResource entity) {
    return SkillResourceIsar()
      ..id = entity.id
      ..title = entity.title
      ..url = entity.url
      ..snippet = entity.snippet
      ..type = entity.type
      ..isRealtimeWebResult = entity.isRealtimeWebResult;
  }

  SkillResource toEntity() {
    return SkillResource(
      id: id ?? '',
      title: title ?? '',
      url: url ?? '',
      snippet: snippet ?? '',
      type: type ?? 'documentation',
      isRealtimeWebResult: isRealtimeWebResult ?? false,
    );
  }
}
