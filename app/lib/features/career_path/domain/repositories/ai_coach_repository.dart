import '../entities/career_dna.dart';
import '../entities/roadmap_draft.dart';
import '../entities/roadmap_node.dart';
import '../entities/interview_evaluation_result.dart';
import '../entities/research_policy.dart';

/// @repograph
/// version: 1
/// node: AICoachRepository
/// type: interface
/// tags:
///   - domain
///   - repository
/// @end
abstract class AICoachRepository {
  /// Evaluates current DNA and conversation to ask the next question,
  /// or returns a completed DNA if confidence threshold is met.
  Future<InterviewEvaluationResult> evaluateInterviewState({
    required CareerDNA currentDna,
    required List<Map<String, String>> chatHistory,
  });

  /// Generates the initial high-level roadmap skeleton
  Future<RoadmapDraft> generateRoadmapSkeleton(CareerDNA dna);

  /// Expands a locked roadmap node into deep detail
  Future<RoadmapNode> expandNodeDetail(RoadmapNode node, CareerDNA dna, [ResearchPolicy? policy]);
}
