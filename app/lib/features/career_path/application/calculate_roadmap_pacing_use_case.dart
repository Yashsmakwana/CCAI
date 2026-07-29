import '../domain/entities/roadmap.dart';
import '../domain/entities/pacing_preferences.dart';
import '../domain/entities/node_completion_state.dart';
import '../data/local/isar_storage_repository.dart';
import '../domain/utils/cycle_detector.dart';

/// @repograph
/// version: 1
/// node: CalculateRoadmapPacingUseCase
/// type: use_case
/// depends_on:
///   - IsarStorageRepository
///   - Roadmap
/// owns: []
/// @end
class CalculateRoadmapPacingUseCase {
  final IsarStorageRepository _storageRepo;

  CalculateRoadmapPacingUseCase(this._storageRepo);

  Future<Roadmap> execute(Roadmap roadmap, PacingPreferences preferences) async {
    final nodes = roadmap.stages.expand((s) => s.nodes).toList();

    // 1. Referential integrity and cycle detection
    final nodeIds = nodes.map((n) => n.id).toSet();
    final prerequisites = <String, List<String>>{};
    for (final node in nodes) {
      for (final reqId in node.prerequisiteIds) {
        if (!nodeIds.contains(reqId)) {
          throw ArgumentError('Prerequisite ID "$reqId" referenced by node "${node.id}" does not exist.');
        }
      }
      prerequisites[node.id] = node.prerequisiteIds;
    }
    CycleDetector.rejectCycles(prerequisites);

    // 2. Topological Sort (Linear sequence)
    final sortedIds = _topologicalSort(prerequisites);

    // 3. Sequential Scheduling calculations
    final hoursPerWeek = preferences.availableHoursPerWeek >= 1 ? preferences.availableHoursPerWeek : 10;
    final today = DateTime.now();

    final scheduledStartDateMap = <String, DateTime>{};
    final scheduledEndDateMap = <String, DateTime>{};

    for (final nodeId in sortedIds) {
      final node = nodes.firstWhere((n) => n.id == nodeId);

      if (node.status == NodeCompletionState.completed) {
        scheduledStartDateMap[nodeId] = node.startedAt ?? today;
        scheduledEndDateMap[nodeId] = node.completedAt ?? today;
      } else {
        var calculatedStart = today;
        for (final reqId in node.prerequisiteIds) {
          final reqNode = nodes.firstWhere((n) => n.id == reqId);
          DateTime prereqEndDate;
          if (reqNode.status == NodeCompletionState.completed) {
            prereqEndDate = reqNode.completedAt ?? today;
          } else {
            prereqEndDate = scheduledEndDateMap[reqId] ?? today;
          }
          if (prereqEndDate.isAfter(calculatedStart)) {
            calculatedStart = prereqEndDate;
          }
        }

        final durationDays = (node.effectiveEffort / hoursPerWeek) * 7.0;
        final calculatedEnd = calculatedStart.add(Duration(days: durationDays.round()));

        scheduledStartDateMap[nodeId] = calculatedStart;
        scheduledEndDateMap[nodeId] = calculatedEnd;
      }
    }

    // 4. Map schedules back to Roadmap stages
    final updatedStages = roadmap.stages.map((stage) {
      final updatedNodes = stage.nodes.map((node) {
        return node.copyWith(
          scheduledStartDate: scheduledStartDateMap[node.id],
          scheduledEndDate: scheduledEndDateMap[node.id],
        );
      }).toList();
      return stage.copyWith(nodes: updatedNodes);
    }).toList();

    final updatedRoadmap = roadmap.copyWith(stages: updatedStages);
    await _storageRepo.saveRoadmap(updatedRoadmap);
    return updatedRoadmap;
  }

  List<String> _topologicalSort(Map<String, List<String>> prerequisites) {
    final visited = <String>{};
    final order = <String>[];

    void visit(String nodeId) {
      if (visited.contains(nodeId)) return;
      for (final prereq in prerequisites[nodeId] ?? const []) {
        visit(prereq);
      }
      visited.add(nodeId);
      order.add(nodeId);
    }

    for (final id in prerequisites.keys) {
      visit(id);
    }
    return order;
  }
}
