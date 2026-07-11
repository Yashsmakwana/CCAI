import 'career_dna.dart';

class InterviewEvaluationResult {
  final String assistantResponse;
  final CareerDNA updatedCareerDNA;
  final List<String> identifiedInformationGaps;
  final String nextQuestion;
  final bool sufficientForRoadmap;
  final String completionReason;

  InterviewEvaluationResult({
    required this.assistantResponse,
    required this.updatedCareerDNA,
    required this.identifiedInformationGaps,
    required this.nextQuestion,
    required this.sufficientForRoadmap,
    required this.completionReason,
  });
}
