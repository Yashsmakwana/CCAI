@Tags(['logic'])
import 'package:careercraft/features/career_path/domain/entities/learning_resource.dart';
import 'package:careercraft/features/career_path/domain/entities/node_completion_state.dart';
import 'package:careercraft/features/career_path/domain/entities/pacing_preferences.dart';
import 'package:careercraft/features/career_path/domain/entities/roadmap_node.dart';
import 'package:careercraft/features/career_path/domain/utils/cycle_detector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NodeCompletionState enum tests', () {
    test('defines all values in enum', () {
      expect(NodeCompletionState.values, containsAll([
        NodeCompletionState.locked,
        NodeCompletionState.unlocked,
        NodeCompletionState.completed,
      ]));
    });
  });

  group('LearningResource entity tests', () {
    test('can construct instance with required fields', () {
      const resource = LearningResource(
        id: 'r1',
        title: 'Dart Doc',
        type: 'documentation',
        searchQuery: 'dart language tour',
        description: 'Official tour',
      );
      expect(resource.id, 'r1');
      expect(resource.title, 'Dart Doc');
      expect(resource.type, 'documentation');
      expect(resource.searchQuery, 'dart language tour');
      expect(resource.description, 'Official tour');
    });
  });

  group('PacingPreferences entity tests', () {
    test('constructs preferences and copyWith works', () {
      const prefs = PacingPreferences(
        availableHoursPerWeek: 15,
      );
      expect(prefs.availableHoursPerWeek, 15);
      expect(prefs.targetDeadline, isNull);

      final target = DateTime(2026, 12, 31);
      final updated = prefs.copyWith(
        availableHoursPerWeek: 20,
        targetDeadline: target,
      );
      expect(updated.availableHoursPerWeek, 20);
      expect(updated.targetDeadline, target);
    });
  });

  group('RoadmapNode entity tests', () {
    RoadmapNode createNode({
      List<String> tasks = const [],
      List<String> milestones = const [],
      Map<String, bool> taskStates = const {},
      Map<String, bool> milestoneStates = const {},
      int? estimated,
      int? refined,
    }) {
      return RoadmapNode(
        id: 'n1',
        title: 'Node 1',
        briefDescription: 'Desc',
        whyThisMatters: 'Rationale',
        estimatedDuration: '1 week',
        tasks: tasks,
        milestones: milestones,
        taskCompletionStates: taskStates,
        milestoneCompletionStates: milestoneStates,
        estimatedEffortHours: estimated,
        refinedEffortHours: refined,
      );
    }

    test('effectiveEffort falls back to default 10', () {
      final node = createNode();
      expect(node.effectiveEffort, 10);
    });

    test('effectiveEffort uses estimated if refined is null', () {
      final node = createNode(estimated: 12);
      expect(node.effectiveEffort, 12);
    });

    test('effectiveEffort prefers refined over estimated', () {
      final node = createNode(estimated: 12, refined: 8);
      expect(node.effectiveEffort, 8);
    });

    test('allTasksAndMilestonesChecked returns false if both are empty', () {
      final node = createNode();
      expect(node.allTasksAndMilestonesChecked, isFalse);
    });

    test('allTasksAndMilestonesChecked returns false if any task is not checked', () {
      final node = createNode(
        tasks: ['task1', 'task2'],
        taskStates: {'task1': true},
      );
      expect(node.allTasksAndMilestonesChecked, isFalse);
    });

    test('allTasksAndMilestonesChecked returns false if any milestone is not checked', () {
      final node = createNode(
        milestones: ['m1', 'm2'],
        milestoneStates: {'m1': true},
      );
      expect(node.allTasksAndMilestonesChecked, isFalse);
    });

    test('allTasksAndMilestonesChecked returns true if all are checked', () {
      final node = createNode(
        tasks: ['task1'],
        milestones: ['m1'],
        taskStates: {'task1': true},
        milestoneStates: {'m1': true},
      );
      expect(node.allTasksAndMilestonesChecked, isTrue);
    });
  });

  group('CycleDetector tests', () {
    test('rejects circular prerequisites', () {
      final map = {
        'A': ['B'],
        'B': ['C'],
        'C': ['A'],
      };
      expect(() => CycleDetector.rejectCycles(map), throwsFormatException);
    });

    test('accepts acyclic prerequisites', () {
      final map = {
        'A': ['B'],
        'B': ['C'],
        'C': <String>[],
      };
      expect(() => CycleDetector.rejectCycles(map), returnsNormally);
    });
  });
}
