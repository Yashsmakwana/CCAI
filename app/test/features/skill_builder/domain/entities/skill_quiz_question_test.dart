import 'package:flutter_test/flutter_test.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_quiz_question.dart';

void main() {
  group('SkillQuizQuestion Entity', () {
    const q1 = SkillQuizQuestion(
      id: 'q-1',
      question: 'What is a Widget in Flutter?',
      options: ['UI Component', 'Database Table', 'Network Protocol', 'OS Thread'],
      correctAnswerIndex: 0,
      explanation: 'In Flutter, almost everything is a Widget representing a UI element.',
    );

    test('supports value equality and deep list hashing', () {
      const q2 = SkillQuizQuestion(
        id: 'q-1',
        question: 'What is a Widget in Flutter?',
        options: ['UI Component', 'Database Table', 'Network Protocol', 'OS Thread'],
        correctAnswerIndex: 0,
        explanation: 'In Flutter, almost everything is a Widget representing a UI element.',
      );

      expect(q1, equals(q2));
      expect(q1.hashCode, equals(q2.hashCode));
    });

    test('detects inequality when options list elements differ', () {
      const qModified = SkillQuizQuestion(
        id: 'q-1',
        question: 'What is a Widget in Flutter?',
        options: ['UI Element', 'Database Table', 'Network Protocol', 'OS Thread'],
        correctAnswerIndex: 0,
        explanation: 'In Flutter, almost everything is a Widget representing a UI element.',
      );

      expect(q1, isNot(equals(qModified)));
    });

    test('correctOptionIndex getter returns correctAnswerIndex', () {
      expect(q1.correctOptionIndex, 0);
    });

    test('copyWith updates specified fields', () {
      final updated = q1.copyWith(correctAnswerIndex: 1, explanation: 'Updated explanation');
      expect(updated.id, 'q-1');
      expect(updated.correctAnswerIndex, 1);
      expect(updated.explanation, 'Updated explanation');
    });

    test('toMap and fromMap perform accurate serialization roundtrip', () {
      final map = q1.toMap();
      final restored = SkillQuizQuestion.fromMap(map);

      expect(restored, equals(q1));
      expect(restored.toJson(), equals(map));
    });

    test('fromMap handles fallback key correctOptionIndex', () {
      final map = {
        'id': 'q-2',
        'question': 'What is State in Riverpod?',
        'options': ['Immutable Data', 'Mutable Reference'],
        'correctOptionIndex': 0,
        'explanation': 'Riverpod state is immutable by default.',
      };

      final question = SkillQuizQuestion.fromMap(map);
      expect(question.id, 'q-2');
      expect(question.correctAnswerIndex, 0);
    });
  });
}
