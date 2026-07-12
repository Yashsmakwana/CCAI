import '../entities/career_dna.dart';

enum InterviewDecision {
  continueInterview,
  offerGeneration,
}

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
    
    if (questionCount >= maxQuestions) {
      return InterviewDecision.offerGeneration;
    }

    if (hasCritical) {
      if (questionCount >= recommendedQuestions) {
         return InterviewDecision.offerGeneration;
      }
      if (aiSufficientFlag && questionCount >= minQuestions) {
         return InterviewDecision.offerGeneration;
      }
    }

    return InterviewDecision.continueInterview;
  }
}
