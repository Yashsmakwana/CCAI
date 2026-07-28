import '../entities/career_dna.dart';

enum InterviewDecision {
  continueInterview,
  requireCriticalDetails,
  offerGeneration,
}

/// @repograph
/// version: 1
/// node: InterviewCompletionPolicy
/// type: service
/// depends_on:
///   - CareerDNA
/// owns: []
/// @end
class InterviewCompletionPolicy {
  static const int minQuestions = 3;
  static const int recommendedQuestions = 5;
  static const int maxQuestions = 7;

  InterviewDecision evaluate({
    required CareerDNA dna,
    required int questionCount,
    required bool aiSufficientFlag,
  }) {
    bool hasCritical = dna.targetRole.trim().isNotEmpty && 
                       dna.currentProficiency.trim().isNotEmpty && 
                       dna.backgroundSkills.isNotEmpty;
    
    if (!hasCritical && questionCount >= maxQuestions) {
      return InterviewDecision.requireCriticalDetails;
    }

    if (hasCritical && questionCount >= maxQuestions) {
      return InterviewDecision.offerGeneration;
    }

    if (hasCritical && questionCount >= recommendedQuestions) {
      return InterviewDecision.offerGeneration;
    }
    if (hasCritical && aiSufficientFlag && questionCount >= minQuestions) {
      return InterviewDecision.offerGeneration;
    }

    return InterviewDecision.continueInterview;
  }
}
