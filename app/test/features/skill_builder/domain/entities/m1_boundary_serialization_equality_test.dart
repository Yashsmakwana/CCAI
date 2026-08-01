import 'package:flutter_test/flutter_test.dart';
import 'package:careercraft/features/skill_builder/domain/entities/node_state.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_node.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_quiz_question.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_resource.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_roadmap.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_session.dart';

void main() {
  group('M1 Empirical Boundary & Equality Stress Tests', () {
    // Special character test string containing tabs, newlines, quotes, unicode, HTML entities, and emojis
    const specialChars =
        r'Special \n\t "quotes" ' "'" r'single' "'" r' <tag> & % $ # @ ! \u0000 🚀 🔥 日本語';
    const maxInt = 9007199254740991; // Max safe integer representation

    // =========================================================================
    // 1. NodeState Enum
    // =========================================================================
    group('NodeState Serialization & Boundary', () {
      test('toMap and toJson return string name for all enum values', () {
        for (final state in NodeState.values) {
          expect(state.toJson(), equals(state.name));
          expect(state.toMap(), equals(state.name));
        }
      });

      test('fromJson and fromString handle all valid, snake_case, null, and unknown boundary inputs', () {
        expect(NodeState.fromJson('notStarted'), equals(NodeState.notStarted));
        expect(NodeState.fromJson('not_started'), equals(NodeState.notStarted));
        expect(NodeState.fromJson('inProgress'), equals(NodeState.inProgress));
        expect(NodeState.fromJson('in_progress'), equals(NodeState.inProgress));
        expect(NodeState.fromJson('completed'), equals(NodeState.completed));
        expect(NodeState.fromJson('skipped'), equals(NodeState.skipped));
        expect(NodeState.fromJson(''), equals(NodeState.notStarted));
        expect(NodeState.fromJson(null), equals(NodeState.notStarted));
        expect(NodeState.fromJson(specialChars), equals(NodeState.notStarted));
      });
    });

    // =========================================================================
    // 2. SkillQuizQuestion Entity
    // =========================================================================
    group('SkillQuizQuestion Serialization & Equality', () {
      const emptyQuestion = SkillQuizQuestion(
        id: '',
        question: '',
        options: [],
        correctAnswerIndex: 0,
        explanation: '',
      );

      const boundaryQuestion = SkillQuizQuestion(
        id: 'q_boundary_123',
        question: specialChars,
        options: ['', specialChars, 'option3'],
        correctAnswerIndex: maxInt,
        explanation: specialChars,
      );

      test('round-trips empty collections and empty strings (toMap/fromMap & toJson/fromJson)', () {
        final map = emptyQuestion.toMap();
        final fromMapObj = SkillQuizQuestion.fromMap(map);
        expect(fromMapObj, equals(emptyQuestion));

        final jsonStr = emptyQuestion.toJson();
        final fromJsonObj = SkillQuizQuestion.fromJson(jsonStr);
        expect(fromJsonObj, equals(emptyQuestion));
      });

      test('round-trips boundary data with special characters and max integer (toMap/fromMap & toJson/fromJson)', () {
        final map = boundaryQuestion.toMap();
        final fromMapObj = SkillQuizQuestion.fromMap(map);
        expect(fromMapObj, equals(boundaryQuestion));

        final jsonStr = boundaryQuestion.toJson();
        final fromJsonObj = SkillQuizQuestion.fromJson(jsonStr);
        expect(fromJsonObj, equals(boundaryQuestion));
      });

      test('value equality (operator == and hashCode) holds for identical and fails for differing objects', () {
        final qCopy = boundaryQuestion.copyWith();
        expect(qCopy, equals(boundaryQuestion));
        expect(qCopy.hashCode, equals(boundaryQuestion.hashCode));

        expect(boundaryQuestion == boundaryQuestion.copyWith(id: 'different_id'), isFalse);
        expect(boundaryQuestion == boundaryQuestion.copyWith(question: 'different_q'), isFalse);
        expect(boundaryQuestion == boundaryQuestion.copyWith(options: ['other']), isFalse);
        expect(boundaryQuestion == boundaryQuestion.copyWith(correctAnswerIndex: 42), isFalse);
        expect(boundaryQuestion == boundaryQuestion.copyWith(explanation: 'different_e'), isFalse);
      });
    });

    // =========================================================================
    // 3. SkillResource Entity
    // =========================================================================
    group('SkillResource Serialization & Equality', () {
      const emptyResource = SkillResource(
        id: '',
        title: '',
        url: '',
        snippet: '',
        type: '',
        isRealtimeWebResult: false,
      );

      const boundaryResource = SkillResource(
        id: specialChars,
        title: specialChars,
        url: 'https://example.com/api?param=$specialChars',
        snippet: specialChars,
        type: 'documentation',
        isRealtimeWebResult: true,
      );

      test('round-trips empty strings and false flags (toMap/fromMap & toJson/fromJson)', () {
        final map = emptyResource.toMap();
        final fromMapObj = SkillResource.fromMap(map);
        expect(fromMapObj, equals(emptyResource));

        final jsonStr = emptyResource.toJson();
        final fromJsonObj = SkillResource.fromJson(jsonStr);
        expect(fromJsonObj, equals(emptyResource));
      });

      test('round-trips boundary data with special characters and true flag', () {
        final map = boundaryResource.toMap();
        final fromMapObj = SkillResource.fromMap(map);
        expect(fromMapObj, equals(boundaryResource));

        final jsonStr = boundaryResource.toJson();
        final fromJsonObj = SkillResource.fromJson(jsonStr);
        expect(fromJsonObj, equals(boundaryResource));
      });

      test('value equality (operator == and hashCode) holds for identical and fails for differing objects', () {
        final resCopy = boundaryResource.copyWith();
        expect(resCopy, equals(boundaryResource));
        expect(resCopy.hashCode, equals(boundaryResource.hashCode));

        expect(boundaryResource == boundaryResource.copyWith(id: 'diff'), isFalse);
        expect(boundaryResource == boundaryResource.copyWith(title: 'diff'), isFalse);
        expect(boundaryResource == boundaryResource.copyWith(url: 'diff'), isFalse);
        expect(boundaryResource == boundaryResource.copyWith(snippet: 'diff'), isFalse);
        expect(boundaryResource == boundaryResource.copyWith(type: 'diff'), isFalse);
        expect(boundaryResource == boundaryResource.copyWith(isRealtimeWebResult: false), isFalse);
      });
    });

    // =========================================================================
    // 4. SkillNode Entity
    // =========================================================================
    group('SkillNode Serialization & Equality', () {
      const emptyNode = SkillNode(
        id: '',
        title: '',
        description: '',
        estimatedHours: 0,
        state: NodeState.notStarted,
        prerequisiteIds: [],
        resources: [],
        keyTopics: [],
        quizQuestions: [],
      );

      const boundaryQuestion = SkillQuizQuestion(
        id: 'q1',
        question: specialChars,
        options: [specialChars],
        correctAnswerIndex: 0,
        explanation: specialChars,
      );

      const boundaryResource = SkillResource(
        id: 'r1',
        title: specialChars,
        url: 'https://dart.dev',
        snippet: specialChars,
        type: 'documentation',
        isRealtimeWebResult: true,
      );

      final boundaryNode = SkillNode(
        id: specialChars,
        title: specialChars,
        description: specialChars,
        estimatedHours: maxInt,
        state: NodeState.completed,
        prerequisiteIds: ['', specialChars],
        resources: [boundaryResource],
        keyTopics: ['', specialChars],
        quizQuestions: [boundaryQuestion],
      );

      test('round-trips empty collections and empty fields (toMap/fromMap & toJson/fromJson)', () {
        final map = emptyNode.toMap();
        final fromMapObj = SkillNode.fromMap(map);
        expect(fromMapObj, equals(emptyNode));

        final jsonStr = emptyNode.toJson();
        final fromJsonObj = SkillNode.fromJson(jsonStr);
        expect(fromJsonObj, equals(emptyNode));
      });

      test('round-trips boundary data with nested collections and max integer (toMap/fromMap & toJson/fromJson)', () {
        final map = boundaryNode.toMap();
        final fromMapObj = SkillNode.fromMap(map);
        expect(fromMapObj, equals(boundaryNode));

        final jsonStr = boundaryNode.toJson();
        final fromJsonObj = SkillNode.fromJson(jsonStr);
        expect(fromJsonObj, equals(boundaryNode));
      });

      test('value equality (operator == and hashCode) holds for identical and fails for differing objects', () {
        final nodeCopy = boundaryNode.copyWith();
        expect(nodeCopy, equals(boundaryNode));
        expect(nodeCopy.hashCode, equals(boundaryNode.hashCode));

        expect(boundaryNode == boundaryNode.copyWith(id: 'diff'), isFalse);
        expect(boundaryNode == boundaryNode.copyWith(title: 'diff'), isFalse);
        expect(boundaryNode == boundaryNode.copyWith(description: 'diff'), isFalse);
        expect(boundaryNode == boundaryNode.copyWith(estimatedHours: 99), isFalse);
        expect(boundaryNode == boundaryNode.copyWith(state: NodeState.inProgress), isFalse);
        expect(boundaryNode == boundaryNode.copyWith(prerequisiteIds: ['other']), isFalse);
        expect(boundaryNode == boundaryNode.copyWith(resources: []), isFalse);
        expect(boundaryNode == boundaryNode.copyWith(keyTopics: ['other']), isFalse);
        expect(boundaryNode == boundaryNode.copyWith(quizQuestions: []), isFalse);
      });
    });

    // =========================================================================
    // 5. SkillRoadmap Entity
    // =========================================================================
    group('SkillRoadmap Serialization & Equality', () {
      final now = DateTime.parse('2026-08-01T20:00:00.000Z');
      final epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

      final emptyRoadmap = SkillRoadmap(
        id: '',
        sessionId: '',
        targetSkill: '',
        targetRole: '',
        nodes: const {},
        createdAt: epoch,
        updatedAt: epoch,
      );

      final boundaryNode = SkillNode(
        id: 'node_b1',
        title: specialChars,
        description: specialChars,
        estimatedHours: maxInt,
        state: NodeState.skipped,
      );

      final boundaryRoadmap = SkillRoadmap(
        id: specialChars,
        sessionId: specialChars,
        targetSkill: specialChars,
        targetRole: specialChars,
        nodes: {'node_b1': boundaryNode},
        createdAt: now,
        updatedAt: now,
      );

      test('round-trips empty nodes map and epoch timestamps (toMap/fromMap & toJson/fromJson)', () {
        final map = emptyRoadmap.toMap();
        final fromMapObj = SkillRoadmap.fromMap(map);
        expect(fromMapObj, equals(emptyRoadmap));

        final jsonStr = emptyRoadmap.toJson();
        final fromJsonObj = SkillRoadmap.fromJson(jsonStr);
        expect(fromJsonObj, equals(emptyRoadmap));
      });

      test('round-trips boundary nodes map and special characters (toMap/fromMap & toJson/fromJson)', () {
        final map = boundaryRoadmap.toMap();
        final fromMapObj = SkillRoadmap.fromMap(map);
        expect(fromMapObj, equals(boundaryRoadmap));

        final jsonStr = boundaryRoadmap.toJson();
        final fromJsonObj = SkillRoadmap.fromJson(jsonStr);
        expect(fromJsonObj, equals(boundaryRoadmap));
      });

      test('value equality (operator == and hashCode) holds for identical and fails for differing objects', () {
        final rCopy = boundaryRoadmap.copyWith();
        expect(rCopy, equals(boundaryRoadmap));
        expect(rCopy.hashCode, equals(boundaryRoadmap.hashCode));

        expect(boundaryRoadmap == boundaryRoadmap.copyWith(id: 'diff'), isFalse);
        expect(boundaryRoadmap == boundaryRoadmap.copyWith(sessionId: 'diff'), isFalse);
        expect(boundaryRoadmap == boundaryRoadmap.copyWith(targetSkill: 'diff'), isFalse);
        expect(boundaryRoadmap == boundaryRoadmap.copyWith(targetRole: 'diff'), isFalse);
        expect(boundaryRoadmap == boundaryRoadmap.copyWith(nodes: {}), isFalse);
        expect(boundaryRoadmap == boundaryRoadmap.copyWith(createdAt: epoch), isFalse);
        expect(boundaryRoadmap == boundaryRoadmap.copyWith(updatedAt: epoch), isFalse);
      });
    });

    // =========================================================================
    // 6. SkillSession Entity
    // =========================================================================
    group('SkillSession Serialization & Equality', () {
      final now = DateTime.parse('2026-08-01T20:00:00.000Z');
      final epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

      final emptySessionNoRoadmap = SkillSession(
        id: '',
        title: '',
        targetRole: '',
        weeklyHourBudget: 0,
        experienceLevel: '',
        webSearchEnabled: false,
        roadmap: null,
        createdAt: epoch,
        updatedAt: epoch,
      );

      final boundaryNode = SkillNode(
        id: 'n1',
        title: specialChars,
        description: specialChars,
        estimatedHours: 10,
      );

      final boundaryRoadmap = SkillRoadmap(
        id: 'r1',
        sessionId: 's1',
        targetSkill: specialChars,
        targetRole: specialChars,
        nodes: {'n1': boundaryNode},
        createdAt: now,
        updatedAt: now,
      );

      final boundarySessionWithRoadmap = SkillSession(
        id: specialChars,
        title: specialChars,
        targetRole: specialChars,
        weeklyHourBudget: maxInt,
        experienceLevel: specialChars,
        webSearchEnabled: true,
        roadmap: boundaryRoadmap,
        createdAt: now,
        updatedAt: now,
      );

      test('round-trips session with null roadmap and empty strings (toMap/fromMap & toJson/fromJson)', () {
        final map = emptySessionNoRoadmap.toMap();
        final fromMapObj = SkillSession.fromMap(map);
        expect(fromMapObj, equals(emptySessionNoRoadmap));
        expect(fromMapObj.roadmap, isNull);

        final jsonStr = emptySessionNoRoadmap.toJson();
        final fromJsonObj = SkillSession.fromJson(jsonStr);
        expect(fromJsonObj, equals(emptySessionNoRoadmap));
        expect(fromJsonObj.roadmap, isNull);
      });

      test('round-trips session with non-null roadmap, boundary data, and max integer (toMap/fromMap & toJson/fromJson)', () {
        final map = boundarySessionWithRoadmap.toMap();
        final fromMapObj = SkillSession.fromMap(map);
        expect(fromMapObj, equals(boundarySessionWithRoadmap));
        expect(fromMapObj.roadmap, equals(boundaryRoadmap));

        final jsonStr = boundarySessionWithRoadmap.toJson();
        final fromJsonObj = SkillSession.fromJson(jsonStr);
        expect(fromJsonObj, equals(boundarySessionWithRoadmap));
        expect(fromJsonObj.roadmap, equals(boundaryRoadmap));
      });

      test('value equality (operator == and hashCode) holds for identical and fails for differing objects', () {
        final sCopy = boundarySessionWithRoadmap.copyWith();
        expect(sCopy, equals(boundarySessionWithRoadmap));
        expect(sCopy.hashCode, equals(boundarySessionWithRoadmap.hashCode));

        expect(boundarySessionWithRoadmap == boundarySessionWithRoadmap.copyWith(id: 'diff'), isFalse);
        expect(boundarySessionWithRoadmap == boundarySessionWithRoadmap.copyWith(title: 'diff'), isFalse);
        expect(boundarySessionWithRoadmap == boundarySessionWithRoadmap.copyWith(targetRole: 'diff'), isFalse);
        expect(boundarySessionWithRoadmap == boundarySessionWithRoadmap.copyWith(weeklyHourBudget: 1), isFalse);
        expect(boundarySessionWithRoadmap == boundarySessionWithRoadmap.copyWith(experienceLevel: 'diff'), isFalse);
        expect(boundarySessionWithRoadmap == boundarySessionWithRoadmap.copyWith(webSearchEnabled: false), isFalse);
        expect(boundarySessionWithRoadmap == boundarySessionWithRoadmap.copyWith(clearRoadmap: true), isFalse);
        expect(boundarySessionWithRoadmap == boundarySessionWithRoadmap.copyWith(createdAt: epoch), isFalse);
        expect(boundarySessionWithRoadmap == boundarySessionWithRoadmap.copyWith(updatedAt: epoch), isFalse);
      });
    });
  });
}
