import 'dart:convert';
import 'package:flutter/foundation.dart';

/// Immutable domain entity representing a single quiz question used in the Skill Grind competency test.
@immutable
class SkillQuizQuestion {
  /// Unique identifier for the quiz question.
  final String id;

  /// The text prompt of the question.
  final String question;

  /// List of multiple choice options.
  final List<String> options;

  /// Zero-based index of the correct answer within [options].
  final int correctAnswerIndex;

  /// Detailed explanation of why the correct answer is right.
  final String explanation;

  /// Creates a new immutable [SkillQuizQuestion] instance.
  const SkillQuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.explanation,
  });

  /// Convenience getter providing backward compatibility for callers expecting `correctOptionIndex`.
  int get correctOptionIndex => correctAnswerIndex;

  /// Creates a copy of this [SkillQuizQuestion] with the given fields updated.
  SkillQuizQuestion copyWith({
    String? id,
    String? question,
    List<String>? options,
    int? correctAnswerIndex,
    int? correctOptionIndex,
    String? explanation,
  }) {
    return SkillQuizQuestion(
      id: id ?? this.id,
      question: question ?? this.question,
      options: options ?? this.options,
      correctAnswerIndex:
          correctAnswerIndex ?? correctOptionIndex ?? this.correctAnswerIndex,
      explanation: explanation ?? this.explanation,
    );
  }

  /// Converts this [SkillQuizQuestion] into a serializable Map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'question': question,
      'options': options,
      'correctAnswerIndex': correctAnswerIndex,
      'explanation': explanation,
    };
  }

  /// Factory constructor to construct a [SkillQuizQuestion] from a Map.
  factory SkillQuizQuestion.fromMap(Map<String, dynamic> map) {
    return SkillQuizQuestion(
      id: (map['id'] as String?) ?? '',
      question: (map['question'] as String?) ?? '',
      options: (map['options'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const <String>[],
      correctAnswerIndex: (map['correctAnswerIndex'] as num?)?.toInt() ??
          (map['correctOptionIndex'] as num?)?.toInt() ??
          0,
      explanation: (map['explanation'] as String?) ?? '',
    );
  }

  /// Converts this [SkillQuizQuestion] into a serializable Map for JSON encoding.
  Map<String, dynamic> toJson() => toMap();

  /// Encodes this [SkillQuizQuestion] into a JSON string representation.
  String toJsonString() => json.encode(toMap());

  /// Factory constructor to construct a [SkillQuizQuestion] from JSON (Map or String).
  factory SkillQuizQuestion.fromJson(dynamic source) {
    if (source is String) {
      return SkillQuizQuestion.fromMap(json.decode(source) as Map<String, dynamic>);
    } else if (source is Map<String, dynamic>) {
      return SkillQuizQuestion.fromMap(source);
    } else {
      throw FormatException('Invalid JSON source for SkillQuizQuestion');
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SkillQuizQuestion &&
        other.runtimeType == runtimeType &&
        other.id == id &&
        other.question == question &&
        listEquals(other.options, options) &&
        other.correctAnswerIndex == correctAnswerIndex &&
        other.explanation == explanation;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      question,
      Object.hashAll(options),
      correctAnswerIndex,
      explanation,
    );
  }

  @override
  String toString() {
    return 'SkillQuizQuestion(id: $id, question: $question, options: ${options.length} items, correctAnswerIndex: $correctAnswerIndex, explanation: $explanation)';
  }
}
