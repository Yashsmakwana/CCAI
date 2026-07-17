import 'node_completion_state.dart';
import 'learning_resource.dart';

class RoadmapNode {
  final String id;
  final String title;
  final String briefDescription;
  final String whyThisMatters;
  final String estimatedDuration;
  final List<String> skillTags;
  final List<String> prerequisiteIds;
  final NodeCompletionState status;
  
  // Expanded details (populated later)
  final String? deepDetail;
  final List<LearningResource> resources;
  final List<String> tasks;
  final List<String> milestones;
  final Map<String, bool> taskCompletionStates;
  final Map<String, bool> milestoneCompletionStates;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? scheduledStartDate;
  final DateTime? scheduledEndDate;
  final int? estimatedEffortHours;
  final int? refinedEffortHours;
  
  RoadmapNode({
    required this.id,
    required this.title,
    required this.briefDescription,
    required this.whyThisMatters,
    required this.estimatedDuration,
    this.skillTags = const [],
    this.prerequisiteIds = const [],
    this.status = NodeCompletionState.locked,
    this.deepDetail,
    this.resources = const [],
    this.tasks = const [],
    this.milestones = const [],
    this.taskCompletionStates = const {},
    this.milestoneCompletionStates = const {},
    this.startedAt,
    this.completedAt,
    this.scheduledStartDate,
    this.scheduledEndDate,
    this.estimatedEffortHours,
    this.refinedEffortHours,
  });

  bool get isUnlocked => status != NodeCompletionState.locked;
  bool get isCompleted => status == NodeCompletionState.completed;

  int get effectiveEffort => refinedEffortHours ?? estimatedEffortHours ?? 10;

  bool get allTasksAndMilestonesChecked {
    if (tasks.isEmpty && milestones.isEmpty) {
      return false;
    }
    for (final task in tasks) {
      if (taskCompletionStates[task] != true) {
        return false;
      }
    }
    for (final milestone in milestones) {
      if (milestoneCompletionStates[milestone] != true) {
        return false;
      }
    }
    return true;
  }

  RoadmapNode copyWith({
    String? id,
    String? title,
    String? briefDescription,
    String? whyThisMatters,
    String? estimatedDuration,
    List<String>? skillTags,
    List<String>? prerequisiteIds,
    NodeCompletionState? status,
    String? deepDetail,
    List<LearningResource>? resources,
    List<String>? tasks,
    List<String>? milestones,
    Map<String, bool>? taskCompletionStates,
    Map<String, bool>? milestoneCompletionStates,
    DateTime? startedAt,
    DateTime? completedAt,
    DateTime? scheduledStartDate,
    DateTime? scheduledEndDate,
    int? estimatedEffortHours,
    int? refinedEffortHours,
  }) {
    return RoadmapNode(
      id: id ?? this.id,
      title: title ?? this.title,
      briefDescription: briefDescription ?? this.briefDescription,
      whyThisMatters: whyThisMatters ?? this.whyThisMatters,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      skillTags: skillTags ?? this.skillTags,
      prerequisiteIds: prerequisiteIds ?? this.prerequisiteIds,
      status: status ?? this.status,
      deepDetail: deepDetail ?? this.deepDetail,
      resources: resources ?? this.resources,
      tasks: tasks ?? this.tasks,
      milestones: milestones ?? this.milestones,
      taskCompletionStates: taskCompletionStates ?? this.taskCompletionStates,
      milestoneCompletionStates: milestoneCompletionStates ?? this.milestoneCompletionStates,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      scheduledStartDate: scheduledStartDate ?? this.scheduledStartDate,
      scheduledEndDate: scheduledEndDate ?? this.scheduledEndDate,
      estimatedEffortHours: estimatedEffortHours ?? this.estimatedEffortHours,
      refinedEffortHours: refinedEffortHours ?? this.refinedEffortHours,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoadmapNode &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          briefDescription == other.briefDescription &&
          whyThisMatters == other.whyThisMatters &&
          estimatedDuration == other.estimatedDuration &&
          status == other.status &&
          deepDetail == other.deepDetail &&
          estimatedEffortHours == other.estimatedEffortHours &&
          refinedEffortHours == other.refinedEffortHours &&
          scheduledStartDate == other.scheduledStartDate &&
          scheduledEndDate == other.scheduledEndDate &&
          startedAt == other.startedAt &&
          completedAt == other.completedAt;

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      briefDescription.hashCode ^
      whyThisMatters.hashCode ^
      estimatedDuration.hashCode ^
      status.hashCode ^
      deepDetail.hashCode ^
      estimatedEffortHours.hashCode ^
      refinedEffortHours.hashCode ^
      scheduledStartDate.hashCode ^
      scheduledEndDate.hashCode ^
      startedAt.hashCode ^
      completedAt.hashCode;
}

