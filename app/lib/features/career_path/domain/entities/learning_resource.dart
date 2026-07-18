class LearningResource {
  final String id;
  final String title;
  final String type;
  final String searchQuery;
  final String description;

  const LearningResource({
    required this.id,
    required this.title,
    required this.type,
    required this.searchQuery,
    required this.description,
  });
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LearningResource &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          type == other.type &&
          searchQuery == other.searchQuery &&
          description == other.description;

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      type.hashCode ^
      searchQuery.hashCode ^
      description.hashCode;
}
