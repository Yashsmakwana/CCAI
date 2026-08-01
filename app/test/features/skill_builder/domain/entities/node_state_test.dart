import 'package:flutter_test/flutter_test.dart';
import 'package:careercraft/features/skill_builder/domain/entities/node_state.dart';

void main() {
  group('NodeState Enum', () {
    test('toJson and toMap return correct string name', () {
      expect(NodeState.notStarted.toJson(), 'notStarted');
      expect(NodeState.inProgress.toMap(), 'inProgress');
      expect(NodeState.completed.toJson(), 'completed');
      expect(NodeState.skipped.toMap(), 'skipped');
    });

    test('fromJson and fromString parse strings correctly', () {
      expect(NodeState.fromJson('notStarted'), NodeState.notStarted);
      expect(NodeState.fromJson('inProgress'), NodeState.inProgress);
      expect(NodeState.fromJson('in_progress'), NodeState.inProgress);
      expect(NodeState.fromString('completed'), NodeState.completed);
      expect(NodeState.fromString('skipped'), NodeState.skipped);
    });

    test('fromJson handles null and unknown values gracefully with fallback', () {
      expect(NodeState.fromJson(null), NodeState.notStarted);
      expect(NodeState.fromString('unknown_state'), NodeState.notStarted);
    });

    test('helper getters evaluate state flags correctly', () {
      expect(NodeState.notStarted.isNotStarted, isTrue);
      expect(NodeState.notStarted.isInProgress, isFalse);

      expect(NodeState.inProgress.isInProgress, isTrue);
      expect(NodeState.inProgress.isFinished, isFalse);

      expect(NodeState.completed.isCompleted, isTrue);
      expect(NodeState.completed.isFinished, isTrue);
      expect(NodeState.completed.isSatisfied, isTrue);

      expect(NodeState.skipped.isSkipped, isTrue);
      expect(NodeState.skipped.isFinished, isTrue);
      expect(NodeState.skipped.isSatisfied, isTrue);
    });
  });
}
