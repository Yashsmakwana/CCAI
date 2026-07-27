@Tags(['logic'])
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:careercraft/features/career_path/domain/entities/career_dna.dart';
import 'package:careercraft/features/career_path/domain/entities/interview_evaluation_result.dart';
import 'package:careercraft/features/career_path/data/repositories/ai_coach_repository.dart';
import 'package:careercraft/features/career_path/domain/repositories/storage_repository.dart';
import 'package:careercraft/features/career_path/domain/entities/roadmap_draft.dart';
import 'package:careercraft/features/career_path/domain/entities/roadmap_node.dart';
import 'package:careercraft/features/career_path/application/generate_roadmap_use_case.dart';
import 'package:careercraft/features/career_path/presentation/interview_controller.dart';
import 'package:careercraft/features/career_path/domain/entities/research_policy.dart';
import 'package:careercraft/features/career_path/domain/services/interview_completion_policy.dart';
import '../../helpers/fake_storage_repository.dart';

class MockAICoachRepository implements AICoachRepository {
  bool shouldFail = false;
  InterviewEvaluationResult? nextResult;
  @override
  Duration Function(int attempt, Duration? retryAfter)? testDelayProvider;

  @override
  Future<InterviewEvaluationResult> evaluateInterviewState({
    required CareerDNA currentDna,
    required List<Map<String, String>> chatHistory,
  }) async {
    if (shouldFail) throw Exception('API Error');
    if (nextResult != null) return nextResult!;
    
    return InterviewEvaluationResult(
      assistantResponse: 'Default response',
      updatedCareerDNA: currentDna,
      identifiedInformationGaps: [],
      nextQuestion: 'Default next question',
      sufficientForRoadmap: false,
      completionReason: '',
    );
  }

  // Not used in these tests
  @override Future<RoadmapDraft> generateRoadmapSkeleton(CareerDNA dna) async => throw UnimplementedError();
  @override Future<RoadmapNode> expandNodeDetail(RoadmapNode node, CareerDNA dna, [ResearchPolicy? policy]) async => throw UnimplementedError();
}

void main() {
  late MockAICoachRepository mockAiRepo;
  late StorageRepository fakeStorage;

  setUp(() {
    mockAiRepo = MockAICoachRepository();
    fakeStorage = FakeStorageRepository();
  });

  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: [
        interviewControllerProvider.overrideWith(
          (ref) => InterviewController(
            mockAiRepo,
            fakeStorage,
            GenerateRoadmapUseCase(mockAiRepo, fakeStorage),
          ),
        ),
      ],
    );
    container.listen(interviewControllerProvider, (previous, next) {});
    addTearDown(container.dispose);
    return container;
  }

  test('incomplete CareerDNA does not complete', () async {
    mockAiRepo.nextResult = InterviewEvaluationResult(
      assistantResponse: 'Welcome!',
      updatedCareerDNA: CareerDNA(targetRole: 'Flutter Dev'), // Incomplete
      identifiedInformationGaps: ['currentProficiency'],
      nextQuestion: 'What is your level?',
      sufficientForRoadmap: false,
      completionReason: '',
    );

    final container = createContainer();
    
    // Wait for initial load
    await Future.delayed(Duration.zero);
    
    // Send a message to trigger the evaluation
    await container.read(interviewControllerProvider.notifier).sendMessage('hello');
    await Future.delayed(Duration.zero);

    final state = container.read(interviewControllerProvider);
    expect(state.dna.targetRole, 'Flutter Dev');
    expect(state.status, InterviewStatus.interviewing);
    expect(state.chatHistory.length, 2); // user's 'hello' + assistant's response
  });

  test('sufficiently populated CareerDNA can complete', () async {
    mockAiRepo.nextResult = InterviewEvaluationResult(
      assistantResponse: 'Great!',
      updatedCareerDNA: CareerDNA(
        targetRole: 'Flutter Dev',
        currentProficiency: 'Intermediate',
        backgroundSkills: ['Dart', 'UI'],
      ),
      identifiedInformationGaps: [],
      nextQuestion: '',
      sufficientForRoadmap: true,
      completionReason: 'All set',
    );

    final container = createContainer();
    
    await Future<void>.delayed(Duration.zero);
    await container.read(interviewControllerProvider.notifier).sendMessage('1');
    await container.read(interviewControllerProvider.notifier).sendMessage('2');
    await container.read(interviewControllerProvider.notifier).sendMessage('3');
    
    await Future.delayed(Duration.zero);

    final state = container.read(interviewControllerProvider);
    expect(state.status, InterviewStatus.generationAvailable);
    expect(state.dna.currentProficiency, 'Intermediate');
  });

  test('repository/provider failures produce recoverable UI state', () async {
    mockAiRepo.shouldFail = true;
    final container = createContainer();
    await Future.delayed(Duration.zero);

    await container.read(interviewControllerProvider.notifier).sendMessage('hi');
    await Future.delayed(Duration.zero);

    var state = container.read(interviewControllerProvider);
    expect(state.error, contains('API Error'));
    expect(state.isLoading, false);

    // Recover by fixing repo and sending a message
    mockAiRepo.shouldFail = false;
    mockAiRepo.nextResult = InterviewEvaluationResult(
      assistantResponse: 'Recovered!',
      updatedCareerDNA: CareerDNA(),
      identifiedInformationGaps: [],
      nextQuestion: 'Next?',
      sufficientForRoadmap: false,
      completionReason: '',
    );

    await container.read(interviewControllerProvider.notifier).sendMessage('Retry');
    
    state = container.read(interviewControllerProvider);
    expect(state.error, null); // Error cleared
    expect(state.chatHistory.last['content'], contains('Recovered!'));
    final storedState = await fakeStorage.getChatState();
    final userMessages = storedState['history'].where((m) => m['role'] == 'user').toList();
    expect(userMessages.last['content'], 'Retry');
  });

  test('question limit requires critical details before generation', () {
    final decision = InterviewCompletionPolicy().evaluate(
      dna: CareerDNA(targetRole: 'Flutter Developer'),
      questionCount: InterviewCompletionPolicy.maxQuestions,
      aiSufficientFlag: true,
    );

    expect(decision, InterviewDecision.requireCriticalDetails);
  });

  test('failed evaluations retain the visible user message in storage', () async {
    final container = createContainer();
    await Future<void>.delayed(Duration.zero);
    mockAiRepo.shouldFail = true;

    await container.read(interviewControllerProvider.notifier).sendMessage('My answer');

    final storedState = await fakeStorage.getChatState();
    expect(storedState['history'].last['content'], 'My answer');
  });
}
