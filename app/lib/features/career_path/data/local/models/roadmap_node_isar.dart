import 'package:isar/isar.dart';
import '../../../domain/entities/node_completion_state.dart';
import '../../../domain/entities/roadmap_node.dart';
import 'learning_resource_isar.dart';

part 'roadmap_node_isar.g.dart';

@embedded
class RoadmapNodeIsar {
  String? nodeId;
  String? title;
  String? briefDescription;
  String? whyThisMatters;
  String? estimatedDuration;
  List<String>? skillTags;
  List<String>? prerequisiteIds;
  String? status;

  String? deepDetail;
  List<LearningResourceIsar>? resources;
  List<String>? tasks;
  List<String>? milestones;
  List<String>? taskCompletionKeys;
  List<bool>? taskCompletionValues;
  List<String>? milestoneCompletionKeys;
  List<bool>? milestoneCompletionValues;
  DateTime? startedAt;
  DateTime? completedAt;
  DateTime? scheduledStartDate;
  DateTime? scheduledEndDate;
  int? estimatedEffortHours;
  int? refinedEffortHours;

  static RoadmapNodeIsar fromEntity(RoadmapNode entity) {
    return RoadmapNodeIsar()
      ..nodeId = entity.id
      ..title = entity.title
      ..briefDescription = entity.briefDescription
      ..whyThisMatters = entity.whyThisMatters
      ..estimatedDuration = entity.estimatedDuration
      ..skillTags = entity.skillTags
      ..prerequisiteIds = entity.prerequisiteIds
      ..status = entity.status.name
      ..deepDetail = entity.deepDetail
      ..resources = entity.resources.map(LearningResourceIsar.fromEntity).toList()
      ..tasks = entity.tasks
      ..milestones = entity.milestones
      ..taskCompletionKeys = entity.taskCompletionStates.keys.toList()
      ..taskCompletionValues = entity.taskCompletionStates.values.toList()
      ..milestoneCompletionKeys = entity.milestoneCompletionStates.keys.toList()
      ..milestoneCompletionValues = entity.milestoneCompletionStates.values.toList()
      ..startedAt = entity.startedAt
      ..completedAt = entity.completedAt
      ..scheduledStartDate = entity.scheduledStartDate
      ..scheduledEndDate = entity.scheduledEndDate
      ..estimatedEffortHours = entity.estimatedEffortHours
      ..refinedEffortHours = entity.refinedEffortHours;
  }

  RoadmapNode toEntity() {
    final taskMap = <String, bool>{};
    if (taskCompletionKeys != null && taskCompletionValues != null) {
      final len = taskCompletionKeys!.length < taskCompletionValues!.length
          ? taskCompletionKeys!.length
          : taskCompletionValues!.length;
      for (var i = 0; i < len; i++) {
        taskMap[taskCompletionKeys![i]] = taskCompletionValues![i];
      }
    }

    final milestoneMap = <String, bool>{};
    if (milestoneCompletionKeys != null && milestoneCompletionValues != null) {
      final len = milestoneCompletionKeys!.length < milestoneCompletionValues!.length
          ? milestoneCompletionKeys!.length
          : milestoneCompletionValues!.length;
      for (var i = 0; i < len; i++) {
        milestoneMap[milestoneCompletionKeys![i]] = milestoneCompletionValues![i];
      }
    }

    return RoadmapNode(
      id: nodeId ?? '',
      title: title ?? '',
      briefDescription: briefDescription ?? '',
      whyThisMatters: whyThisMatters ?? '',
      estimatedDuration: estimatedDuration ?? '',
      skillTags: skillTags ?? [],
      prerequisiteIds: prerequisiteIds ?? [],
      status: NodeCompletionState.values.firstWhere(
        (e) => e.name == status,
        orElse: () => NodeCompletionState.locked,
      ),
      deepDetail: deepDetail,
      resources: resources?.map((r) => r.toEntity()).toList() ?? [],
      tasks: tasks ?? [],
      milestones: milestones ?? [],
      taskCompletionStates: taskMap,
      milestoneCompletionStates: milestoneMap,
      startedAt: startedAt,
      completedAt: completedAt,
      scheduledStartDate: scheduledStartDate,
      scheduledEndDate: scheduledEndDate,
      estimatedEffortHours: estimatedEffortHours,
      refinedEffortHours: refinedEffortHours,
    );
  }
}
