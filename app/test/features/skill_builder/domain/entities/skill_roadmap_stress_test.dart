import 'package:flutter_test/flutter_test.dart';
import 'package:careercraft/features/skill_builder/domain/entities/node_state.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_node.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_roadmap.dart';

void main() {
  group('SkillRoadmap & SkillNode Empirical Stress Tests (Milestone 1 DAG Logic)', () {
    final testTime = DateTime.parse('2026-08-01T20:00:00.000Z');

    // =========================================================================
    // 1. COMPLEX DAG GRAPH & ISUNLOCKED STRESS TESTS
    // =========================================================================
    group('isUnlocked & Complex DAG Graphs', () {
      test('Linear chain multi-level prerequisites unlock sequentially', () {
        // Chain: A -> B -> C -> D
        const nodeA = SkillNode(
          id: 'A',
          title: 'Node A',
          description: 'Level 1',
          estimatedHours: 1,
          state: NodeState.notStarted,
          prerequisiteIds: [],
        );
        const nodeB = SkillNode(
          id: 'B',
          title: 'Node B',
          description: 'Level 2',
          estimatedHours: 1,
          state: NodeState.notStarted,
          prerequisiteIds: ['A'],
        );
        const nodeC = SkillNode(
          id: 'C',
          title: 'Node C',
          description: 'Level 3',
          estimatedHours: 1,
          state: NodeState.notStarted,
          prerequisiteIds: ['B'],
        );
        const nodeD = SkillNode(
          id: 'D',
          title: 'Node D',
          description: 'Level 4',
          estimatedHours: 1,
          state: NodeState.notStarted,
          prerequisiteIds: ['C'],
        );

        final nodes = {'A': nodeA, 'B': nodeB, 'C': nodeC, 'D': nodeD};

        expect(nodeA.isUnlocked(nodes), isTrue);
        expect(nodeB.isUnlocked(nodes), isFalse);
        expect(nodeC.isUnlocked(nodes), isFalse);
        expect(nodeD.isUnlocked(nodes), isFalse);

        // Complete A
        final nodesAfterA = Map<String, SkillNode>.from(nodes)
          ..['A'] = nodeA.copyWith(state: NodeState.completed);

        expect(nodesAfterA['B']!.isUnlocked(nodesAfterA), isTrue);
        expect(nodesAfterA['C']!.isUnlocked(nodesAfterA), isFalse);

        // Skip B
        final nodesAfterB = Map<String, SkillNode>.from(nodesAfterA)
          ..['B'] = nodeB.copyWith(state: NodeState.skipped);

        expect(nodesAfterB['C']!.isUnlocked(nodesAfterB), isTrue);
        expect(nodesAfterB['D']!.isUnlocked(nodesAfterB), isFalse);
      });

      test('Diamond DAG requires ALL prerequisites to be satisfied', () {
        // Graph: A -> B, A -> C; B & C -> D
        const nodeA = SkillNode(
          id: 'A',
          title: 'Root',
          description: 'Root',
          estimatedHours: 1,
          state: NodeState.completed,
        );
        const nodeB = SkillNode(
          id: 'B',
          title: 'Branch 1',
          description: 'Branch 1',
          estimatedHours: 1,
          state: NodeState.completed,
          prerequisiteIds: ['A'],
        );
        const nodeC = SkillNode(
          id: 'C',
          title: 'Branch 2',
          description: 'Branch 2',
          estimatedHours: 1,
          state: NodeState.inProgress, // Not satisfied!
          prerequisiteIds: ['A'],
        );
        const nodeD = SkillNode(
          id: 'D',
          title: 'Sink',
          description: 'Sink node',
          estimatedHours: 1,
          state: NodeState.notStarted,
          prerequisiteIds: ['B', 'C'],
        );

        final nodes = {'A': nodeA, 'B': nodeB, 'C': nodeC, 'D': nodeD};

        // D should be locked because C is inProgress
        expect(nodeD.isUnlocked(nodes), isFalse);

        // Once C is skipped, D unlocks
        final nodesCCompleted = Map<String, SkillNode>.from(nodes)
          ..['C'] = nodeC.copyWith(state: NodeState.skipped);
        expect(nodeD.isUnlocked(nodesCCompleted), isTrue);
      });

      test('Missing prerequisite IDs return isUnlocked false without throwing', () {
        const nodeWithMissingPrereq = SkillNode(
          id: 'orphan-dep',
          title: 'Orphan Dep',
          description: 'Depends on ghost node',
          estimatedHours: 2,
          state: NodeState.notStarted,
          prerequisiteIds: ['ghost-node-999'],
        );

        final nodes = {'orphan-dep': nodeWithMissingPrereq};

        // Should return false cleanly
        expect(nodeWithMissingPrereq.isUnlocked(nodes), isFalse);
        expect(nodeWithMissingPrereq.isUnlocked({}), isFalse);

        final roadmap = SkillRoadmap(
          id: 'r-ghost',
          sessionId: 's-ghost',
          targetSkill: 'Ghost Test',
          targetRole: 'Tester',
          nodes: nodes,
          createdAt: testTime,
          updatedAt: testTime,
        );

        expect(roadmap.getAvailableNodes(), isEmpty);
      });

      test('Cyclic dependency resilience - direct and indirect cycles', () {
        // Direct cycle: X -> Y and Y -> X
        const nodeX = SkillNode(
          id: 'X',
          title: 'Node X',
          description: 'Cycle 1',
          estimatedHours: 1,
          state: NodeState.notStarted,
          prerequisiteIds: ['Y'],
        );
        const nodeY = SkillNode(
          id: 'Y',
          title: 'Node Y',
          description: 'Cycle 2',
          estimatedHours: 1,
          state: NodeState.notStarted,
          prerequisiteIds: ['X'],
        );

        final directCycleMap = {'X': nodeX, 'Y': nodeY};

        // Should evaluate isUnlocked without infinite recursion / stack overflow
        expect(nodeX.isUnlocked(directCycleMap), isFalse);
        expect(nodeY.isUnlocked(directCycleMap), isFalse);

        final directCycleRoadmap = SkillRoadmap(
          id: 'r-cycle-direct',
          sessionId: 's-1',
          targetSkill: 'Cycle Test',
          targetRole: 'Tester',
          nodes: directCycleMap,
          createdAt: testTime,
          updatedAt: testTime,
        );

        expect(directCycleRoadmap.getAvailableNodes(), isEmpty);

        // Self referencing node: S -> S
        const selfNode = SkillNode(
          id: 'S',
          title: 'Self Node',
          description: 'Points to self',
          estimatedHours: 1,
          state: NodeState.notStarted,
          prerequisiteIds: ['S'],
        );
        final selfCycleMap = {'S': selfNode};
        expect(selfNode.isUnlocked(selfCycleMap), isFalse);

        // Indirect cycle: P -> Q -> R -> P
        const nodeP = SkillNode(
          id: 'P',
          title: 'P',
          description: 'Cycle 3',
          estimatedHours: 1,
          state: NodeState.notStarted,
          prerequisiteIds: ['R'],
        );
        const nodeQ = SkillNode(
          id: 'Q',
          title: 'Q',
          description: 'Cycle 3',
          estimatedHours: 1,
          state: NodeState.notStarted,
          prerequisiteIds: ['P'],
        );
        const nodeR = SkillNode(
          id: 'R',
          title: 'R',
          description: 'Cycle 3',
          estimatedHours: 1,
          state: NodeState.notStarted,
          prerequisiteIds: ['Q'],
        );

        final indirectCycleMap = {'P': nodeP, 'Q': nodeQ, 'R': nodeR};
        expect(nodeP.isUnlocked(indirectCycleMap), isFalse);
        expect(nodeQ.isUnlocked(indirectCycleMap), isFalse);
        expect(nodeR.isUnlocked(indirectCycleMap), isFalse);
      });
    });

    // =========================================================================
    // 2. SKILLROADMAP.CALCULATEPROGRESS() STRESS TESTS
    // =========================================================================
    group('SkillRoadmap.calculateProgress()', () {
      test('Returns 0.0 for zero nodes', () {
        final roadmap = SkillRoadmap(
          id: 'r-0',
          sessionId: 's-0',
          targetSkill: 'None',
          targetRole: 'None',
          nodes: {},
          createdAt: testTime,
          updatedAt: testTime,
        );

        expect(roadmap.calculateProgress(), equals(0.0));
      });

      test('Returns 1.0 when all nodes are completed', () {
        final nodes = {
          'n1': const SkillNode(id: 'n1', title: '1', description: '', estimatedHours: 1, state: NodeState.completed),
          'n2': const SkillNode(id: 'n2', title: '2', description: '', estimatedHours: 1, state: NodeState.completed),
          'n3': const SkillNode(id: 'n3', title: '3', description: '', estimatedHours: 1, state: NodeState.completed),
        };

        final roadmap = SkillRoadmap(
          id: 'r-all-comp',
          sessionId: 's-1',
          targetSkill: 'Skill',
          targetRole: 'Role',
          nodes: nodes,
          createdAt: testTime,
          updatedAt: testTime,
        );

        expect(roadmap.calculateProgress(), equals(1.0));
      });

      test('Returns 1.0 when all nodes are skipped', () {
        final nodes = {
          'n1': const SkillNode(id: 'n1', title: '1', description: '', estimatedHours: 1, state: NodeState.skipped),
          'n2': const SkillNode(id: 'n2', title: '2', description: '', estimatedHours: 1, state: NodeState.skipped),
        };

        final roadmap = SkillRoadmap(
          id: 'r-all-skip',
          sessionId: 's-1',
          targetSkill: 'Skill',
          targetRole: 'Role',
          nodes: nodes,
          createdAt: testTime,
          updatedAt: testTime,
        );

        expect(roadmap.calculateProgress(), equals(1.0));
      });

      test('Returns correct ratio for mixed node states', () {
        // 4 total nodes: 1 completed, 1 skipped, 1 inProgress, 1 notStarted
        // Finished count = 1 + 1 = 2 -> 2/4 = 0.5
        final nodes = {
          'n1': const SkillNode(id: 'n1', title: '1', description: '', estimatedHours: 1, state: NodeState.completed),
          'n2': const SkillNode(id: 'n2', title: '2', description: '', estimatedHours: 1, state: NodeState.skipped),
          'n3': const SkillNode(id: 'n3', title: '3', description: '', estimatedHours: 1, state: NodeState.inProgress),
          'n4': const SkillNode(id: 'n4', title: '4', description: '', estimatedHours: 1, state: NodeState.notStarted),
        };

        final roadmap = SkillRoadmap(
          id: 'r-mixed',
          sessionId: 's-1',
          targetSkill: 'Skill',
          targetRole: 'Role',
          nodes: nodes,
          createdAt: testTime,
          updatedAt: testTime,
        );

        expect(roadmap.calculateProgress(), equals(0.5));
      });

      test('Returns 0.0 when nodes are only inProgress or notStarted', () {
        final nodes = {
          'n1': const SkillNode(id: 'n1', title: '1', description: '', estimatedHours: 1, state: NodeState.inProgress),
          'n2': const SkillNode(id: 'n2', title: '2', description: '', estimatedHours: 1, state: NodeState.notStarted),
        };

        final roadmap = SkillRoadmap(
          id: 'r-active',
          sessionId: 's-1',
          targetSkill: 'Skill',
          targetRole: 'Role',
          nodes: nodes,
          createdAt: testTime,
          updatedAt: testTime,
        );

        expect(roadmap.calculateProgress(), equals(0.0));
      });
    });

    // =========================================================================
    // 3. SKILLROADMAP.COPYWITHNODESTATE & STATE PROPAGATION STRESS TESTS
    // =========================================================================
    group('copyWithNodeState & State Propagation', () {
      test('Non-existent node handling: strict vs non-strict mode', () {
        final initialRoadmap = SkillRoadmap(
          id: 'r-1',
          sessionId: 's-1',
          targetSkill: 'Skill',
          targetRole: 'Role',
          nodes: {
            'n1': const SkillNode(id: 'n1', title: '1', description: '', estimatedHours: 1, state: NodeState.notStarted),
          },
          createdAt: testTime,
          updatedAt: testTime,
        );

        // Non-strict returns identical instance
        final unchanged = initialRoadmap.copyWithNodeState('non-existent-id', NodeState.completed);
        expect(unchanged, equals(initialRoadmap));

        // Strict mode throws ArgumentError
        expect(
          () => initialRoadmap.copyWithNodeState('non-existent-id', NodeState.completed, strict: true),
          throwsA(isA<ArgumentError>()),
        );
      });

      test('State transitions update node state and timestamp accurately', () {
        final updateTime = DateTime.parse('2026-08-01T21:00:00.000Z');
        final roadmap = SkillRoadmap(
          id: 'r-1',
          sessionId: 's-1',
          targetSkill: 'Skill',
          targetRole: 'Role',
          nodes: {
            'n1': const SkillNode(id: 'n1', title: '1', description: '', estimatedHours: 1, state: NodeState.notStarted),
          },
          createdAt: testTime,
          updatedAt: testTime,
        );

        final step1 = roadmap.copyWithNodeState('n1', NodeState.inProgress, updatedAt: updateTime);
        expect(step1.nodes['n1']!.state, equals(NodeState.inProgress));
        expect(step1.updatedAt, equals(updateTime));

        final step2 = step1.copyWithNodeState('n1', NodeState.completed);
        expect(step2.nodes['n1']!.state, equals(NodeState.completed));
      });

      test('State propagation unlocks dependent nodes sequentially and re-locks on revert', () {
        // Multi-level DAG: N1 -> N2 -> N3
        final initialNodes = {
          'N1': const SkillNode(id: 'N1', title: 'Node 1', description: '', estimatedHours: 1, state: NodeState.notStarted),
          'N2': const SkillNode(id: 'N2', title: 'Node 2', description: '', estimatedHours: 1, state: NodeState.notStarted, prerequisiteIds: ['N1']),
          'N3': const SkillNode(id: 'N3', title: 'Node 3', description: '', estimatedHours: 1, state: NodeState.notStarted, prerequisiteIds: ['N2']),
        };

        var roadmap = SkillRoadmap(
          id: 'r-prop',
          sessionId: 's-1',
          targetSkill: 'Propagation Test',
          targetRole: 'Tester',
          nodes: initialNodes,
          createdAt: testTime,
          updatedAt: testTime,
        );

        // Initially only N1 is available
        expect(roadmap.getAvailableNodes().map((n) => n.id), equals(['N1']));

        // Step 1: Complete N1 -> N2 becomes available, N3 stays locked
        roadmap = roadmap.copyWithNodeState('N1', NodeState.completed);
        expect(roadmap.getAvailableNodes().map((n) => n.id), equals(['N2']));
        expect(roadmap.calculateProgress(), equals(1 / 3));

        // Step 2: Skip N2 -> N3 becomes available
        roadmap = roadmap.copyWithNodeState('N2', NodeState.skipped);
        expect(roadmap.getAvailableNodes().map((n) => n.id), equals(['N3']));
        expect(roadmap.calculateProgress(), equals(2 / 3));

        // Step 3: Revert N2 back to inProgress -> N3 gets re-locked, N2 becomes available
        roadmap = roadmap.copyWithNodeState('N2', NodeState.inProgress);
        expect(roadmap.getAvailableNodes().map((n) => n.id), equals(['N2']));
        expect(roadmap.nodes['N3']!.isUnlocked(roadmap.nodes), isFalse);
        expect(roadmap.calculateProgress(), equals(1 / 3));
      });
    });
  });
}
