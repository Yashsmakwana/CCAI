import 'package:flutter_test/flutter_test.dart';
import 'package:careercraft/features/skill_builder/domain/entities/node_state.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_node.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_roadmap.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_session.dart';

void main() {
  group('SkillSession Entity', () {
    final now = DateTime.parse('2026-08-01T20:00:00.000Z');

    const node = SkillNode(
      id: 'node-1',
      title: 'Basics',
      description: 'Intro',
      estimatedHours: 2,
      state: NodeState.completed,
    );

    final roadmap = SkillRoadmap(
      id: 'roadmap-1',
      sessionId: 'session-1',
      targetSkill: 'Flutter',
      targetRole: 'Mobile Architect',
      nodes: {'node-1': node},
      createdAt: now,
      updatedAt: now,
    );

    final sessionWithRoadmap = SkillSession(
      id: 'session-1',
      title: 'Mastering Flutter Architecture',
      targetRole: 'Mobile Architect',
      weeklyHourBudget: 10,
      experienceLevel: 'Advanced',
      webSearchEnabled: true,
      roadmap: roadmap,
      createdAt: now,
      updatedAt: now,
    );

    final sessionWithoutRoadmap = SkillSession(
      id: 'session-2',
      title: 'Learning Go',
      targetRole: 'Backend Engineer',
      weeklyHourBudget: 5,
      experienceLevel: 'Beginner',
      webSearchEnabled: false,
      roadmap: null,
      createdAt: now,
      updatedAt: now,
    );

    test('supports structural value equality and hashing', () {
      final sessionCopy = SkillSession(
        id: 'session-1',
        title: 'Mastering Flutter Architecture',
        targetRole: 'Mobile Architect',
        weeklyHourBudget: 10,
        experienceLevel: 'Advanced',
        webSearchEnabled: true,
        roadmap: roadmap,
        createdAt: now,
        updatedAt: now,
      );

      expect(sessionWithRoadmap, equals(sessionCopy));
      expect(sessionWithRoadmap.hashCode, equals(sessionCopy.hashCode));
    });

    test('copyWith updates specified fields and clearRoadmap clears roadmap', () {
      final updated = sessionWithRoadmap.copyWith(
        weeklyHourBudget: 15,
        webSearchEnabled: false,
      );

      expect(updated.weeklyHourBudget, 15);
      expect(updated.webSearchEnabled, isFalse);
      expect(updated.roadmap, equals(roadmap));

      final cleared = sessionWithRoadmap.copyWith(clearRoadmap: true);
      expect(cleared.roadmap, isNull);
    });

    test('toMap and fromMap perform accurate serialization roundtrip with roadmap', () {
      final map = sessionWithRoadmap.toMap();
      final restored = SkillSession.fromMap(map);

      expect(restored, equals(sessionWithRoadmap));
    });

    test('toMap and fromMap perform accurate serialization roundtrip without roadmap', () {
      final map = sessionWithoutRoadmap.toMap();
      final restored = SkillSession.fromMap(map);

      expect(restored, equals(sessionWithoutRoadmap));
      expect(restored.roadmap, isNull);
    });

    test('toJson and fromJson perform accurate JSON string roundtrip', () {
      final jsonString = sessionWithRoadmap.toJson();
      final restored = SkillSession.fromJson(jsonString);

      expect(restored, equals(sessionWithRoadmap));
    });
  });
}
