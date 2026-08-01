import 'package:flutter_test/flutter_test.dart';
import 'package:careercraft/features/skill_builder/domain/entities/node_state.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_node.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_quiz_question.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_resource.dart';

void main() {
  group('SkillNode Entity', () {
    const resource = SkillResource(
      id: 'res-1',
      title: 'Dart Docs',
      url: 'https://dart.dev',
      snippet: 'Dart docs snippet',
      type: 'documentation',
    );

    const quiz = SkillQuizQuestion(
      id: 'q-1',
      question: 'What is Dart?',
      options: ['Language', 'Database'],
      correctAnswerIndex: 0,
      explanation: 'Dart is a programming language.',
    );

    const node1 = SkillNode(
      id: 'node-1',
      title: 'Dart Fundamentals',
      description: 'Learn Dart basic syntax and type system.',
      estimatedHours: 5,
      state: NodeState.completed,
      prerequisiteIds: [],
      resources: [resource],
      keyTopics: ['Variables', 'Functions', 'Classes'],
      quizQuestions: [quiz],
    );

    const node2 = SkillNode(
      id: 'node-2',
      title: 'Flutter Basics',
      description: 'Learn Flutter widget tree and UI basics.',
      estimatedHours: 10,
      state: NodeState.inProgress,
      prerequisiteIds: ['node-1'],
      keyTopics: ['StatelessWidget', 'StatefulWidget'],
    );

    test('isUnlocked returns true when prerequisiteIds is empty', () {
      expect(node1.isUnlocked({}), isTrue);
    });

    test('isUnlocked returns true when all prerequisites are satisfied (completed or skipped)', () {
      const nodePrereqSkipped = SkillNode(
        id: 'node-prereq-skipped',
        title: 'Prerequisite Node',
        description: 'Skipped prerequisite',
        estimatedHours: 2,
        state: NodeState.skipped,
      );

      final lookupMap = {
        'node-1': node1, // completed
        'node-prereq-skipped': nodePrereqSkipped, // skipped
      };

      const dependentNode = SkillNode(
        id: 'node-dep',
        title: 'Dependent Node',
        description: 'Requires node-1 and node-prereq-skipped',
        estimatedHours: 4,
        prerequisiteIds: ['node-1', 'node-prereq-skipped'],
      );

      expect(dependentNode.isUnlocked(lookupMap), isTrue);
    });

    test('isUnlocked returns false when any prerequisite is inProgress or notStarted', () {
      final lookupMap = {
        'node-1': node1.copyWith(state: NodeState.inProgress),
      };

      expect(node2.isUnlocked(lookupMap), isFalse);
    });

    test('isUnlocked returns false when prerequisite node is missing from nodeLookup', () {
      expect(node2.isUnlocked({}), isFalse);
    });

    test('helper state getters evaluate correctly', () {
      expect(node1.isCompleted, isTrue);
      expect(node1.isSatisfied, isTrue);
      expect(node2.isInProgress, isTrue);
      expect(node2.isCompleted, isFalse);
    });

    test('copyWith updates specified properties while keeping unmodified fields', () {
      final updated = node1.copyWith(
        title: 'Advanced Dart',
        state: NodeState.inProgress,
      );

      expect(updated.id, 'node-1');
      expect(updated.title, 'Advanced Dart');
      expect(updated.state, NodeState.inProgress);
      expect(updated.resources, equals([resource]));
    });

    test('toMap and fromMap perform accurate serialization roundtrip', () {
      final map = node1.toMap();
      final restored = SkillNode.fromMap(map);

      expect(restored, equals(node1));
    });

    test('toJson and fromJson perform accurate JSON string roundtrip', () {
      final jsonString = node1.toJson();
      final restored = SkillNode.fromJson(jsonString);

      expect(restored, equals(node1));
    });

    test('supports structural value equality and hashing', () {
      const copyOfNode1 = SkillNode(
        id: 'node-1',
        title: 'Dart Fundamentals',
        description: 'Learn Dart basic syntax and type system.',
        estimatedHours: 5,
        state: NodeState.completed,
        prerequisiteIds: [],
        resources: [resource],
        keyTopics: ['Variables', 'Functions', 'Classes'],
        quizQuestions: [quiz],
      );

      expect(node1, equals(copyOfNode1));
      expect(node1.hashCode, equals(copyOfNode1.hashCode));
    });
  });
}
