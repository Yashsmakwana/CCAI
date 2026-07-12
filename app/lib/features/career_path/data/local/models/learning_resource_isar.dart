import 'package:isar/isar.dart';
import '../../../domain/entities/learning_resource.dart';

part 'learning_resource_isar.g.dart';

@embedded
class LearningResourceIsar {
  String? id;
  String? title;
  String? type;
  String? searchQuery;
  String? description;

  static LearningResourceIsar fromEntity(LearningResource entity) {
    return LearningResourceIsar()
      ..id = entity.id
      ..title = entity.title
      ..type = entity.type
      ..searchQuery = entity.searchQuery
      ..description = entity.description;
  }

  LearningResource toEntity() {
    return LearningResource(
      id: id ?? '',
      title: title ?? '',
      type: type ?? '',
      searchQuery: searchQuery ?? '',
      description: description ?? '',
    );
  }
}
