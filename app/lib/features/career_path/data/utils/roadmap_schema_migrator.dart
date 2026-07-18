class RoadmapSchemaMigrator {
  /// Migrates and normalizes JSON payloads from old schemas or legacy naming conventions recursively.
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

    // 3. Recursively migrate nested stages and nodes if they exist
    if (migrated.containsKey('stages') && migrated['stages'] is List) {
      final List<dynamic> rawStages = migrated['stages'];
      migrated['stages'] = rawStages.map((stage) {
        if (stage is Map) {
          final Map<String, dynamic> stageMap = Map<String, dynamic>.from(stage);
          final migratedStage = migrate(stageMap);
          if (migratedStage.containsKey('nodes') && migratedStage['nodes'] is List) {
            final List<dynamic> rawNodes = migratedStage['nodes'];
            migratedStage['nodes'] = rawNodes.map((node) {
              if (node is Map) {
                return migrate(Map<String, dynamic>.from(node));
              }
              return node;
            }).toList();
          }
          return migratedStage;
        }
        return stage;
      }).toList();
    }

    return migrated;
  }
}
