import 'package:flutter_test/flutter_test.dart';
import 'package:careercraft/features/skill_builder/domain/entities/node_state.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_node.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_roadmap.dart';

void main() {
  group('SkillRoadmap Entity', () {
    final now = DateTime.parse('2026-08-01T20:00:00.000Z');

    const node1 = SkillNode(
      id: 'node-1',
      title: 'Foundation',
      description: 'First node',
      estimatedHours: 2,
      state: NodeState.completed,
      prerequisiteIds: [],
    );

    const node2 = SkillNode(
      id: 'node-2',
      title: 'Intermediate',
      description: 'Second node',
      estimatedHours: 3,
      state: NodeState.inProgress,
      prerequisiteIds: ['node-1'],
    );

    const node3 = SkillNode(
      id: 'node-3',
      title: 'Advanced',
      description: 'Third node',
      estimatedHours: 5,
      state: NodeState.notStarted,
      prerequisiteIds: ['node-2'],
    );

    const node4 = SkillNode(
      id: 'node-4',
      title: 'Optional Topic',
      description: 'Fourth node',
      estimatedHours: 1,
      state: NodeState.skipped,
      prerequisiteIds: [],
    );

    final roadmap = SkillRoadmap(
      id: 'roadmap-1',
      sessionId: 'session-1',
      targetSkill: 'Flutter Development',
      targetRole: 'Mobile Engineer',
      nodes: {
        'node-1': node1,
        'node-2': node2,
        'node-3': node3,
        'node-4': node4,
      },
      createdAt: now,
      updatedAt: now,
    );

    test('calculateProgress returns 0.0 for empty nodes map', () {
      final emptyRoadmap = SkillRoadmap(
        id: 'r-empty',
        sessionId: 's-1',
        targetSkill: 'Dart',
        targetRole: 'Dev',
        nodes: {},
        createdAt: now,
        updatedAt: now,
      );

      expect(emptyRoadmap.calculateProgress(), equals(0.0));
    });

    test('calculateProgress treats completed and skipped nodes as finished', () {
      // 2 finished out of 4 total (node-1 completed, node-4 skipped) -> 0.5 ratio
      expect(roadmap.calculateProgress(), equals(0.5));
    });

    test('getAvailableNodes returns unlocked unfinished nodes', () {
      final available = roadmap.getAvailableNodes();
      // node-2 is inProgress & unlocked (node-1 completed) -> available
      // node-3 is notStarted but locked (node-2 is inProgress) -> not available
      // node-1 (completed) & node-4 (skipped) -> finished, not available
      expect(available.map((n) => n.id), contains('node-2'));
      expect(available.map((n) => n.id), isNot(contains('node-3')));
      expect(available.length, equals(1));
    });

    test('copyWithNodeState updates target node state and timestamp', () {
      final updatedTime = DateTime.parse('2026-08-01T21:00:00.000Z');
      final updatedRoadmap = roadmap.copyWithNodeState(
        'node-2',
        NodeState.completed,
        updatedAt: updatedTime,
      );

      expect(updatedRoadmap.nodes['node-2']?.state, equals(NodeState.completed));
      expect(updatedRoadmap.updatedAt, equals(updatedTime));

      // Check that node-3 is now available after node-2 completion
      expect(updatedRoadmap.getAvailableNodes().map((n) => n.id), contains('node-3'));
    });

    test('copyWithNodeState handles non-existent nodeId gracefully or strictly', () {
      final sameRoadmap = roadmap.copyWithNodeState('non-existent', NodeState.completed);
      expect(sameRoadmap, equals(roadmap));

      expect(
        () => roadmap.copyWithNodeState('non-existent', NodeState.completed, strict: true),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('toMap and fromMap perform accurate serialization roundtrip', () {
      final map = roadmap.toMap();
      final restored = SkillRoadmap.fromMap(map);

      expect(restored, equals(roadmap));
    });

    test('toJson and fromJson perform accurate JSON string roundtrip', () {
      final jsonString = roadmap.toJson();
      final restored = SkillRoadmap.fromJson(jsonString);

      expect(restored, equals(roadmap));
    });

    test('supports value equality across maps and timestamps', () {
      final roadmap2 = SkillRoadmap(
        id: 'roadmap-1',
        sessionId: 'session-1',
        targetSkill: 'Flutter Development',
        targetRole: 'Mobile Engineer',
        nodes: {
          'node-1': node1,
          'node-2': node2,
          'node-3': node3,
          'node-4': node4,
        },
        createdAt: now,
        updatedAt: now,
      );

      expect(roadmap, equals(roadmap2));
      expect(roadmap.hashCode, equals(roadmap2.hashCode));
    });
  });
}
