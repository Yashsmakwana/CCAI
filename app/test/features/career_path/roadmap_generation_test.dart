@Tags(['logic'])
import 'package:careercraft/features/career_path/application/generate_roadmap_use_case.dart';
import 'package:careercraft/features/career_path/domain/entities/career_dna.dart';
import 'package:careercraft/features/career_path/domain/entities/interview_evaluation_result.dart';
import 'package:careercraft/features/career_path/domain/entities/roadmap_draft.dart';
import 'package:careercraft/features/career_path/domain/entities/roadmap_node.dart';
import 'package:careercraft/features/career_path/data/repositories/ai_coach_repository.dart';
import 'package:careercraft/features/career_path/domain/entities/research_policy.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../helpers/fake_storage_repository.dart';

class _DraftRepository implements AICoachRepository {
  @override
  Duration Function(int attempt, Duration? retryAfter)? testDelayProvider;
  final RoadmapDraft draft;

  _DraftRepository(this.draft);

  @override
  Future<InterviewEvaluationResult> evaluateInterviewState({
    required CareerDNA currentDna,
    required List<Map<String, String>> chatHistory,
  }) => throw UnimplementedError();

  @override
  Future<RoadmapDraft> generateRoadmapSkeleton(CareerDNA dna) async => draft;

  @override
  Future<RoadmapNode> expandNodeDetail(RoadmapNode node, CareerDNA dna, [ResearchPolicy? policy]) => throw UnimplementedError();
}

RoadmapNodeDraft _node(String title, {List<String> prerequisites = const []}) {
  return RoadmapNodeDraft(
    title: title,
    briefDescription: '$title practice',
    whyThisMatters: '$title supports the target role.',
    estimatedDuration: '1 week',
    skillTags: [title],
    prerequisiteReferences: prerequisites,
  );
}

RoadmapDraft _draft({bool circular = false}) {
  return RoadmapDraft(
    title: 'Flutter Developer Path',
    summary: 'A focused path from Dart fundamentals to a portfolio project.',
    estimatedDuration: '8 weeks',
    stages: [
      RoadmapStageDraft(
        title: 'Foundations',
        objective: 'Build core Flutter skills.',
        nodes: [
          _node('Dart Fundamentals', prerequisites: circular ? ['Widgets'] : []),
          _node('Widgets', prerequisites: ['Dart Fundamentals']),
        ],
      ),
      RoadmapStageDraft(
        title: 'Application',
        objective: 'Apply Flutter skills in a project.',
        nodes: [
          _node('State Management', prerequisites: ['Widgets']),
          _node('Portfolio Project', prerequisites: ['State Management']),
        ],
      ),
    ],
  );
}

void main() {
  final dna = CareerDNA(
    targetRole: 'Flutter Developer',
    currentProficiency: 'Beginner',
    backgroundSkills: ['Dart'],
  );

  test('normalizes and persists a validated roadmap draft', () async {
    final storage = FakeStorageRepository();
    final useCase = GenerateRoadmapUseCase(_DraftRepository(_draft()), storage);

    final roadmap = await useCase.execute(dna);

    expect(roadmap.stages, hasLength(2));
    expect(roadmap.stages.first.nodes.first.isUnlocked, isTrue);
    expect(roadmap.stages.first.nodes[1].isUnlocked, isFalse);
    expect(roadmap.stages.first.nodes[1].prerequisiteIds, hasLength(1));
    expect(roadmap.stages.first.nodes.first.id, isNot('Dart Fundamentals'));
    expect(await storage.getRoadmap(), same(roadmap));
  });

  test('rejects circular prerequisite references', () async {
    final useCase = GenerateRoadmapUseCase(_DraftRepository(_draft(circular: true)), FakeStorageRepository());

    await expectLater(useCase.execute(dna), throwsFormatException);
  });
}
