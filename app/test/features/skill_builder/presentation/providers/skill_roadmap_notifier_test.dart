import 'package:flutter_test/flutter_test.dart';
import 'package:careercraft/features/skill_builder/domain/entities/node_state.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_node.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_roadmap.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_session.dart';
import 'package:careercraft/features/skill_builder/application/generate_skill_roadmap_use_case.dart';
import 'package:careercraft/features/skill_builder/presentation/providers/skill_roadmap_notifier.dart';
import '../../../../helpers/fake_skill_storage_repository.dart';

class FakeGenerateSkillRoadmapUseCase implements GenerateSkillRoadmapUseCase {
  @override
  Future<SkillSession> execute(SkillSession session) async {
    final node1 = SkillNode(
      id: 'n1',
      title: 'Basics',
      description: 'Learn fundamental concepts',
      estimatedHours: 4,
      prerequisiteIds: const [],
    );
    final node2 = SkillNode(
      id: 'n2',
      title: 'Advanced',
      description: 'Learn advanced topics',
      estimatedHours: 8,
      prerequisiteIds: const ['n1'],
    );
    final roadmap = SkillRoadmap(
      id: 'rm-1',
      sessionId: session.id,
      targetSkill: session.title,
      targetRole: session.targetRole,
      nodes: {'n1': node1, 'n2': node2},
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    return session.copyWith(roadmap: roadmap);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('SkillRoadmapNotifier Tests', () {
    late FakeSkillStorageRepository fakeRepo;
    late FakeGenerateSkillRoadmapUseCase fakeUseCase;
    late SkillRoadmapNotifier notifier;

    setUp(() {
      fakeRepo = FakeSkillStorageRepository();
      fakeUseCase = FakeGenerateSkillRoadmapUseCase();
      notifier = SkillRoadmapNotifier(fakeRepo, fakeUseCase);
    });

    test('Initial state loads sessions from storage', () async {
      expect(notifier.state.sessions, isEmpty);
      expect(notifier.state.activeSession, isNull);
    });

    test('createSession adds new session and sets it active', () async {
      await notifier.createSession(
        targetSkill: 'Flutter',
        targetRole: 'Mobile Dev',
        weeklyHourBudget: 10,
        experienceLevel: 'Intermediate',
        webSearchEnabled: true,
      );

      expect(notifier.state.sessions, hasLength(1));
      expect(notifier.state.activeSession, isNotNull);
      expect(notifier.state.activeSession!.title, equals('Flutter'));
      expect(notifier.state.activeSession!.targetRole, equals('Mobile Dev'));
    });

    test('generateRoadmap attaches roadmap to active session', () async {
      await notifier.createSession(
        targetSkill: 'Dart Async',
        targetRole: 'Flutter Architect',
        weeklyHourBudget: 15,
        experienceLevel: 'Advanced',
        webSearchEnabled: false,
      );

      await notifier.generateRoadmap();

      expect(notifier.state.activeSession!.roadmap, isNotNull);
      final roadmap = notifier.state.activeSession!.roadmap!;
      expect(roadmap.nodes, hasLength(2));
      expect(roadmap.nodes.containsKey('n1'), isTrue);
      expect(roadmap.nodes.containsKey('n2'), isTrue);
    });

    test('updateNodeState updates node state in active roadmap', () async {
      await notifier.createSession(
        targetSkill: 'State Management',
        targetRole: 'Lead Engineer',
        weeklyHourBudget: 8,
        experienceLevel: 'Intermediate',
        webSearchEnabled: true,
      );
      await notifier.generateRoadmap();

      await notifier.updateNodeState('n1', NodeState.completed);

      final updatedNode =
          notifier.state.activeSession!.roadmap!.nodes['n1']!;
      expect(updatedNode.state, equals(NodeState.completed));
    });

    test('selectSession reports a missing session without throwing', () async {
      await notifier.selectSession('missing-session');

      expect(notifier.state.activeSession, isNull);
      expect(notifier.state.error, equals('Skill session not found.'));
    });

    test('deleteSession removes session and adjusts active session', () async {
      await notifier.createSession(
        targetSkill: 'Skill 1',
        targetRole: 'Role 1',
        weeklyHourBudget: 5,
        experienceLevel: 'Beginner',
        webSearchEnabled: false,
      );
      final sessionId = notifier.state.activeSession!.id;

      await notifier.deleteSession(sessionId);

      expect(notifier.state.sessions, isEmpty);
      expect(notifier.state.activeSession, isNull);
    });
  });
}
