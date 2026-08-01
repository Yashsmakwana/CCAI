import 'package:flutter_test/flutter_test.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_node.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_quiz_question.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_resource.dart';
import 'package:careercraft/features/skill_builder/domain/utils/dag_utils.dart';

void main() {
  group('DagUtils & Top-Level DAG Validation Utilities', () {
    // Helper function to build SkillNode for testing
    SkillNode createTestNode(String id, List<String> prereqIds) {
      return SkillNode(
        id: id,
        title: 'Node $id',
        description: 'Description $id',
        estimatedHours: 2,
        prerequisiteIds: prereqIds,
      );
    }

    // =========================================================================
    // 1. hasCycle & DagUtils.hasCycle
    // =========================================================================
    group('hasCycle', () {
      test('returns false for empty map', () {
        final nodes = <String, SkillNode>{};
        expect(hasCycle(nodes), isFalse);
        expect(DagUtils.hasCycle(nodes), isFalse);
      });

      test('returns false for single isolated node with no prerequisites', () {
        final nodes = {
          'node1': createTestNode('node1', []),
        };
        expect(hasCycle(nodes), isFalse);
        expect(DagUtils.hasCycle(nodes), isFalse);
      });

      test('returns false for linear DAG A -> B -> C', () {
        // B requires A, C requires B
        final nodes = {
          'A': createTestNode('A', []),
          'B': createTestNode('B', ['A']),
          'C': createTestNode('C', ['B']),
        };
        expect(hasCycle(nodes), isFalse);
        expect(DagUtils.hasCycle(nodes), isFalse);
      });

      test('returns false for diamond DAG (A -> B, A -> C, B -> D, C -> D)', () {
        final nodes = {
          'A': createTestNode('A', []),
          'B': createTestNode('B', ['A']),
          'C': createTestNode('C', ['A']),
          'D': createTestNode('D', ['B', 'C']),
        };
        expect(hasCycle(nodes), isFalse);
        expect(DagUtils.hasCycle(nodes), isFalse);
      });

      test('returns true for self-referencing node (A -> A)', () {
        final nodes = {
          'A': createTestNode('A', ['A']),
        };
        expect(hasCycle(nodes), isTrue);
        expect(DagUtils.hasCycle(nodes), isTrue);
      });

      test('returns true for direct 2-node cycle (A -> B -> A)', () {
        final nodes = {
          'A': createTestNode('A', ['B']),
          'B': createTestNode('B', ['A']),
        };
        expect(hasCycle(nodes), isTrue);
        expect(DagUtils.hasCycle(nodes), isTrue);
      });

      test('returns true for multi-node cycle (A -> B -> C -> A)', () {
        final nodes = {
          'A': createTestNode('A', ['C']),
          'B': createTestNode('B', ['A']),
          'C': createTestNode('C', ['B']),
        };
        expect(hasCycle(nodes), isTrue);
        expect(DagUtils.hasCycle(nodes), isTrue);
      });

      test('returns true when a cycle exists in a disconnected subgraph', () {
        final nodes = {
          // Component 1: valid DAG
          'A': createTestNode('A', []),
          'B': createTestNode('B', ['A']),
          // Component 2: cycle
          'X': createTestNode('X', ['Y']),
          'Y': createTestNode('Y', ['X']),
        };
        expect(hasCycle(nodes), isTrue);
        expect(DagUtils.hasCycle(nodes), isTrue);
      });

      test('returns false when orphan prerequisites exist but no cycles', () {
        final nodes = {
          'A': createTestNode('A', ['missing_node']),
          'B': createTestNode('B', ['A']),
        };
        expect(hasCycle(nodes), isFalse);
        expect(DagUtils.hasCycle(nodes), isFalse);
      });
    });

    // =========================================================================
    // 2. getTopologicalSort & DagUtils.getTopologicalSort
    // =========================================================================
    group('getTopologicalSort', () {
      test('returns empty list for empty map', () {
        final nodes = <String, SkillNode>{};
        expect(getTopologicalSort(nodes), isEmpty);
        expect(DagUtils.getTopologicalSort(nodes), isEmpty);
      });

      test('returns single element list for single node', () {
        final nodes = {
          'node1': createTestNode('node1', []),
        };
        expect(getTopologicalSort(nodes), equals(['node1']));
        expect(DagUtils.getTopologicalSort(nodes), equals(['node1']));
      });

      test('returns correct order for linear chain A -> B -> C', () {
        final nodes = {
          'C': createTestNode('C', ['B']),
          'A': createTestNode('A', []),
          'B': createTestNode('B', ['A']),
        };
        final result = getTopologicalSort(nodes);
        expect(result, equals(['A', 'B', 'C']));
      });

      test('returns valid order for diamond DAG where prerequisites precede dependents', () {
        final nodes = {
          'D': createTestNode('D', ['B', 'C']),
          'B': createTestNode('B', ['A']),
          'C': createTestNode('C', ['A']),
          'A': createTestNode('A', []),
        };
        final sort = getTopologicalSort(nodes);
        expect(sort.indexOf('A'), lessThan(sort.indexOf('B')));
        expect(sort.indexOf('A'), lessThan(sort.indexOf('C')));
        expect(sort.indexOf('B'), lessThan(sort.indexOf('D')));
        expect(sort.indexOf('C'), lessThan(sort.indexOf('D')));
      });

      test('provides deterministic alphabetical ordering when in-degrees tie', () {
        final nodes = {
          'Z': createTestNode('Z', []),
          'A': createTestNode('A', []),
          'M': createTestNode('M', []),
        };
        expect(getTopologicalSort(nodes), equals(['A', 'M', 'Z']));
      });

      test('throws StateError when graph contains a cycle', () {
        final nodes = {
          'A': createTestNode('A', ['B']),
          'B': createTestNode('B', ['A']),
        };
        expect(() => getTopologicalSort(nodes), throwsA(isA<StateError>()));
        expect(() => DagUtils.getTopologicalSort(nodes), throwsA(isA<StateError>()));
      });

      test('handles graph with orphan prerequisites gracefully', () {
        final nodes = {
          'A': createTestNode('A', ['orphan_x']),
          'B': createTestNode('B', ['A']),
        };
        final sort = getTopologicalSort(nodes);
        expect(sort, equals(['A', 'B']));
      });
    });

    // =========================================================================
    // 3. validateAcyclic & DagUtils.validateAcyclic
    // =========================================================================
    group('validateAcyclic', () {
      test('returns true for acyclic graph', () {
        final nodes = {
          'A': createTestNode('A', []),
          'B': createTestNode('B', ['A']),
        };
        expect(validateAcyclic(nodes), isTrue);
        expect(DagUtils.validateAcyclic(nodes), isTrue);
      });

      test('returns false for cyclic graph', () {
        final nodes = {
          'A': createTestNode('A', ['B']),
          'B': createTestNode('B', ['A']),
        };
        expect(validateAcyclic(nodes), isFalse);
        expect(DagUtils.validateAcyclic(nodes), isFalse);
      });
    });

    // =========================================================================
    // 4. getOrphanPrerequisiteIds & DagUtils.getOrphanPrerequisiteIds
    // =========================================================================
    group('getOrphanPrerequisiteIds', () {
      test('returns empty list for empty nodes map', () {
        final nodes = <String, SkillNode>{};
        expect(getOrphanPrerequisiteIds(nodes), isEmpty);
        expect(DagUtils.getOrphanPrerequisiteIds(nodes), isEmpty);
      });

      test('returns empty list when all prerequisites exist in graph', () {
        final nodes = {
          'A': createTestNode('A', []),
          'B': createTestNode('B', ['A']),
        };
        expect(getOrphanPrerequisiteIds(nodes), isEmpty);
        expect(DagUtils.getOrphanPrerequisiteIds(nodes), isEmpty);
      });

      test('returns deduplicated sorted orphan IDs when missing nodes referenced', () {
        final nodes = {
          'A': createTestNode('A', ['missing_2', 'missing_1']),
          'B': createTestNode('B', ['missing_1', 'A']),
        };
        final orphans = getOrphanPrerequisiteIds(nodes);
        expect(orphans, equals(['missing_1', 'missing_2']));
        expect(DagUtils.getOrphanPrerequisiteIds(nodes), equals(['missing_1', 'missing_2']));
      });
    });

    // =========================================================================
    // 5. SkillResource & SkillQuizQuestion Standardization
    // =========================================================================
    group('SkillResource & SkillQuizQuestion Standardization Tests', () {
      test('SkillResource.toJson returns Map<String, dynamic> and toJsonString returns String', () {
        const res = SkillResource(
          id: 'res_1',
          title: 'Dart Docs',
          url: 'https://dart.dev',
          snippet: 'Official Dart Documentation',
          type: 'documentation',
          isRealtimeWebResult: true,
        );

        final jsonMap = res.toJson();
        expect(jsonMap, isA<Map<String, dynamic>>());
        expect(jsonMap['id'], equals('res_1'));
        expect(jsonMap['isRealtimeWebResult'], isTrue);

        final jsonString = res.toJsonString();
        expect(jsonString, isA<String>());
        expect(jsonString, contains('"res_1"'));

        // Test SkillResource.fromJson from both Map and String
        final fromMapObj = SkillResource.fromJson(jsonMap);
        expect(fromMapObj, equals(res));

        final fromStringObj = SkillResource.fromJson(jsonString);
        expect(fromStringObj, equals(res));
      });

      test('SkillQuizQuestion.toJson returns Map<String, dynamic> and toJsonString returns String', () {
        const quiz = SkillQuizQuestion(
          id: 'q_1',
          question: 'What is Dart?',
          options: ['Language', 'Car', 'Fruit'],
          correctAnswerIndex: 0,
          explanation: 'Dart is a client-optimized language.',
        );

        final jsonMap = quiz.toJson();
        expect(jsonMap, isA<Map<String, dynamic>>());
        expect(jsonMap['id'], equals('q_1'));
        expect(jsonMap['correctAnswerIndex'], equals(0));

        final jsonString = quiz.toJsonString();
        expect(jsonString, isA<String>());
        expect(jsonString, contains('"What is Dart?"'));

        // Test SkillQuizQuestion.fromJson from both Map and String
        final fromMapObj = SkillQuizQuestion.fromJson(jsonMap);
        expect(fromMapObj, equals(quiz));

        final fromStringObj = SkillQuizQuestion.fromJson(jsonString);
        expect(fromStringObj, equals(quiz));
      });
    });
  });
}
