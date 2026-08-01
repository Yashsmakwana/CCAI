import 'package:isar/isar.dart';
import '../../domain/entities/skill_quiz_question.dart';

part 'skill_quiz_question_isar.g.dart';

/// Isar embedded model for [SkillQuizQuestion].
@embedded
class SkillQuizQuestionIsar {
  String? id;
  String? question;
  List<String>? options;
  int? correctAnswerIndex;
  String? explanation;

  static SkillQuizQuestionIsar fromEntity(SkillQuizQuestion entity) {
    return SkillQuizQuestionIsar()
      ..id = entity.id
      ..question = entity.question
      ..options = List<String>.from(entity.options)
      ..correctAnswerIndex = entity.correctAnswerIndex
      ..explanation = entity.explanation;
  }

  SkillQuizQuestion toEntity() {
    return SkillQuizQuestion(
      id: id ?? '',
      question: question ?? '',
      options: options ?? const [],
      correctAnswerIndex: correctAnswerIndex ?? 0,
      explanation: explanation ?? '',
    );
  }
}
