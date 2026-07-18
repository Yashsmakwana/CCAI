class RoadmapSchemaMigrator {
  /// Migrates and normalizes JSON payloads from old schemas or legacy naming conventions.
  static Map<String, dynamic> migrate(Map<String, dynamic> raw) {
    final Map<String, dynamic> migrated = Map<String, dynamic>.from(raw);

    // 1. Support legacy 'deepDetail' in node expansion schemas, renaming to 'description'
    if (migrated.containsKey('deepDetail') && !migrated.containsKey('description')) {
      migrated['description'] = migrated['deepDetail'];
    }

    // 2. Ensure list elements (tasks, milestones, resources) are present as lists
    if (migrated.containsKey('tasks') && migrated['tasks'] == null) {
      migrated['tasks'] = <dynamic>[];
    }
    if (migrated.containsKey('milestones') && migrated['milestones'] == null) {
      migrated['milestones'] = <dynamic>[];
    }
    if (migrated.containsKey('resources') && migrated['resources'] == null) {
      migrated['resources'] = <dynamic>[];
    }

    return migrated;
  }
}
