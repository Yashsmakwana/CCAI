import '../entities/career_dna.dart';

class InterviewCompletionPolicy {
  /// Evaluates if the Career DNA has sufficient critical dimensions to generate a roadmap.
  /// Minimizes user fatigue by requiring only high-value information.
  bool isSufficient(CareerDNA dna) {
    if (dna.targetRole.trim().isEmpty) return false;
    if (dna.currentProficiency.trim().isEmpty) return false;
    // We need at least one background skill or relevant experience
    if (dna.backgroundSkills.isEmpty) return false;

    return true;
  }
}
