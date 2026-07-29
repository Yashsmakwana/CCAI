import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/injection.dart';
import '../domain/entities/roadmap.dart';
import '../domain/entities/roadmap_node.dart';
import '../domain/entities/node_completion_state.dart';
import '../domain/entities/pacing_preferences.dart';
import '../data/repositories/ai_coach_repository.dart';
import '../data/local/isar_storage_repository.dart';
import 'calculate_roadmap_pacing_use_case.dart';
import '../domain/entities/research_policy.dart';

/// @repograph
/// version: 1
/// node: RoadmapNotifier
/// type: state_notifier
/// depends_on:
///   - IsarStorageRepository
///   - AICoachRepository
///   - CalculateRoadmapPacingUseCase
/// owns:
///   - RoadmapState
/// @end

/// @repograph
/// version: 1
/// node: RoadmapState
/// type: state
/// depends_on:
///   - Roadmap
/// owns: []
/// @end
class RoadmapState {
  final Roadmap? roadmap;
  final bool isLoading;
  final String? expandingNodeId;
  final String? error;
  final Map<String, RoadmapNode> nodeLookup;

  const RoadmapState({
    this.roadmap,
    this.isLoading = false,
    this.expandingNodeId,
    this.error,
    this.nodeLookup = const {},
  });

  RoadmapState copyWith({
    Roadmap? roadmap,
    bool? isLoading,
    String? expandingNodeId,
    bool clearExpandingNodeId = false,
    String? error,
    bool clearError = false,
  }) {
    final nextRoadmap = roadmap ?? this.roadmap;
    final nextLookup = (roadmap != null || nextRoadmap != this.roadmap)
        ? _buildLookup(nextRoadmap)
        : nodeLookup;

    return RoadmapState(
      roadmap: nextRoadmap,
      isLoading: isLoading ?? this.isLoading,
      expandingNodeId: clearExpandingNodeId ? null : (expandingNodeId ?? this.expandingNodeId),
      error: clearError ? null : (error ?? this.error),
      nodeLookup: nextLookup,
    );
  }

  static Map<String, RoadmapNode> _buildLookup(Roadmap? roadmap) {
    if (roadmap == null) return const {};
    final lookup = <String, RoadmapNode>{};
    for (final stage in roadmap.stages) {
      for (final node in stage.nodes) {
        lookup[node.id] = node;
      }
    }
    return lookup;
  }

  /// Find a node by ID across all stages.
  RoadmapNode? findNode(String nodeId) {
    return nodeLookup[nodeId];
  }

  /// Get all nodes as a flat list.
  List<RoadmapNode> get allNodes {
    return nodeLookup.values.toList();
  }
}

class RoadmapNotifier extends StateNotifier<RoadmapState> {
  final String sessionId;
  final IsarStorageRepository _storageRepo;
  final AICoachRepository _aiCoachRepo;
  final CalculateRoadmapPacingUseCase _pacingUseCase;

  RoadmapNotifier(
    this._storageRepo,
    this._aiCoachRepo,
    this._pacingUseCase, {
    this.sessionId = 'default_career_path',
  }) : super(const RoadmapState()) {
    _init();
  }

  Future<void> _init() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final roadmap = await _storageRepo.getRoadmapForSession(sessionId);
      if (!mounted) return;
      state = state.copyWith(roadmap: roadmap, isLoading: false);
    } catch (error) {
      if (!mounted) return;
      state = state.copyWith(error: error.toString(), isLoading: false);
    }
  }

  /// Reload roadmap from storage (e.g., after generation).
  Future<void> reload() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final roadmap = await _storageRepo.getRoadmapForSession(sessionId);
      if (!mounted) return;
      state = state.copyWith(roadmap: roadmap, isLoading: false);
    } catch (error) {
      if (!mounted) return;
      state = state.copyWith(error: error.toString(), isLoading: false);
    }
  }

  /// Expand a node's details via AI.
  Future<void> expandNode(String nodeId) async {
    final node = state.findNode(nodeId);
    if (node == null || !node.isUnlocked) return;
    if (node.deepDetail != null) return; // Already expanded.

    state = state.copyWith(expandingNodeId: nodeId, clearError: true);
    try {
      final dna = await _storageRepo.getCareerDNAForSession(sessionId);
      if (!mounted) return;
      if (dna == null) {
        state = state.copyWith(
          error: 'Career DNA not found.',
          clearExpandingNodeId: true,
        );
        return;
      }

      final policy = ResearchPolicy.fromTypeName(state.roadmap?.researchPolicy);
      final expandedNode = await _aiCoachRepo.expandNodeDetail(node, dna, policy);
      if (!mounted) return;

      // Start tracking the node
      final updatedNode = expandedNode.copyWith(
        startedAt: node.startedAt ?? DateTime.now(),
      );

      final updatedRoadmap = _replaceNode(state.roadmap!, updatedNode);
      await _storageRepo.saveRoadmapForSession(sessionId, updatedRoadmap);
      if (!mounted) return;

      state = state.copyWith(
        roadmap: updatedRoadmap,
        clearExpandingNodeId: true,
      );
    } catch (error) {
      if (!mounted) return;
      state = state.copyWith(
        error: 'Failed to expand node: $error',
        clearExpandingNodeId: true,
      );
    }
  }

  /// Toggle a task's completion state.
  Future<void> toggleTask(String nodeId, String taskDescription) async {
    final node = state.findNode(nodeId);
    if (node == null || !node.isUnlocked) return;

    final states = Map<String, bool>.from(node.taskCompletionStates);
    states[taskDescription] = !(states[taskDescription] ?? false);

    final updatedNode = node.copyWith(taskCompletionStates: states);
    final updatedRoadmap = _replaceNode(state.roadmap!, updatedNode);
    await _storageRepo.saveRoadmapForSession(sessionId, updatedRoadmap);
    if (!mounted) return;
    state = state.copyWith(roadmap: updatedRoadmap);
  }

  /// Toggle a milestone's completion state.
  Future<void> toggleMilestone(String nodeId, String milestoneDescription) async {
    final node = state.findNode(nodeId);
    if (node == null || !node.isUnlocked) return;

    final states = Map<String, bool>.from(node.milestoneCompletionStates);
    states[milestoneDescription] = !(states[milestoneDescription] ?? false);

    final updatedNode = node.copyWith(milestoneCompletionStates: states);
    final updatedRoadmap = _replaceNode(state.roadmap!, updatedNode);
    await _storageRepo.saveRoadmapForSession(sessionId, updatedRoadmap);
    if (!mounted) return;
    state = state.copyWith(roadmap: updatedRoadmap);
  }

  /// Explicitly mark a node as completed (user must confirm).
  Future<void> markNodeCompleted(String nodeId) async {
    final node = state.findNode(nodeId);
    if (node == null || !node.isUnlocked || node.isCompleted) return;

    if (!node.allTasksAndMilestonesChecked) {
      state = state.copyWith(
        error: 'Complete all tasks and milestones before marking as complete.',
      );
      return;
    }

    final completedNode = node.copyWith(
      status: NodeCompletionState.completed,
      completedAt: DateTime.now(),
    );

    // Unlock downstream nodes whose prerequisites are now all completed.
    var updatedRoadmap = _replaceNode(state.roadmap!, completedNode);
    updatedRoadmap = _cascadeUnlock(updatedRoadmap);

    await _storageRepo.saveRoadmapForSession(sessionId, updatedRoadmap);
    if (!mounted) return;
    state = state.copyWith(roadmap: updatedRoadmap, clearError: true);
  }

  /// Apply pacing preferences and recalculate schedule.
  Future<void> applyPacing(PacingPreferences preferences) async {
    if (state.roadmap == null) return;

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _storageRepo.savePacingPreferences(preferences);
      final updatedRoadmap = await _pacingUseCase.execute(state.roadmap!, preferences);
      await _storageRepo.saveRoadmapForSession(sessionId, updatedRoadmap);
      if (!mounted) return;
      state = state.copyWith(roadmap: updatedRoadmap, isLoading: false);
    } catch (error) {
      if (!mounted) return;
      state = state.copyWith(error: error.toString(), isLoading: false);
    }
  }

  /// Replace a node in the roadmap by ID.
  Roadmap _replaceNode(Roadmap roadmap, RoadmapNode updatedNode) {
    final updatedStages = roadmap.stages.map((stage) {
      final updatedNodes = stage.nodes.map((node) {
        return node.id == updatedNode.id ? updatedNode : node;
      }).toList();
      return stage.copyWith(nodes: updatedNodes);
    }).toList();
    return roadmap.copyWith(stages: updatedStages);
  }

  /// Cascade unlock: any locked node whose prerequisites are all completed gets unlocked.
  Roadmap _cascadeUnlock(Roadmap roadmap) {
    final allNodes = roadmap.stages.expand((s) => s.nodes).toList();
    final completedIds = allNodes
        .where((n) => n.status == NodeCompletionState.completed)
        .map((n) => n.id)
        .toSet();

    final updatedStages = roadmap.stages.map((stage) {
      final updatedNodes = stage.nodes.map((node) {
        if (node.status != NodeCompletionState.locked) return node;
        final allPrereqsMet = node.prerequisiteIds.every(
          (id) => completedIds.contains(id),
        );
        if (allPrereqsMet) {
          return node.copyWith(status: NodeCompletionState.unlocked);
        }
        return node;
      }).toList();
      return stage.copyWith(nodes: updatedNodes);
    }).toList();
    return roadmap.copyWith(stages: updatedStages);
  }
}

final roadmapNotifierFamilyProvider = StateNotifierProvider.autoDispose
    .family<RoadmapNotifier, RoadmapState, String>((ref, sessionId) {
  return RoadmapNotifier(
    ref.watch(storageRepositoryProvider),
    ref.watch(aiCoachRepositoryProvider),
    ref.watch(calculateRoadmapPacingUseCaseProvider),
    sessionId: sessionId,
  );
});

final roadmapNotifierProvider =
    StateNotifierProvider.autoDispose<RoadmapNotifier, RoadmapState>((ref) {
  return RoadmapNotifier(
    ref.watch(storageRepositoryProvider),
    ref.watch(aiCoachRepositoryProvider),
    ref.watch(calculateRoadmapPacingUseCaseProvider),
    sessionId: 'default_career_path',
  );
});
