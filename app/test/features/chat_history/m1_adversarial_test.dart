@Tags(['logic'])

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:careercraft/core/di/injection.dart';
import 'package:careercraft/features/chat_history/domain/entities/chat_session.dart';
import 'package:careercraft/features/chat_history/domain/entities/path_version.dart';
import 'package:careercraft/features/chat_history/presentation/providers/chat_session_notifier.dart';
import 'package:careercraft/features/career_path/presentation/interview_controller.dart';
import 'package:careercraft/features/career_path/application/roadmap_notifier.dart';
import 'package:careercraft/features/career_path/data/repositories/ai_coach_repository.dart';
import 'package:careercraft/features/career_path/application/generate_roadmap_use_case.dart';
import 'package:careercraft/features/career_path/application/calculate_roadmap_pacing_use_case.dart';
import 'package:careercraft/features/career_path/domain/entities/interview_evaluation_result.dart';
import 'package:careercraft/features/career_path/domain/entities/career_dna.dart';
import 'package:careercraft/features/career_path/domain/entities/roadmap_draft.dart';
import 'package:careercraft/features/career_path/domain/entities/roadmap_node.dart';
import 'package:careercraft/features/career_path/domain/entities/roadmap_stage.dart';
import 'package:careercraft/features/career_path/domain/entities/roadmap.dart';
import 'package:careercraft/features/career_path/domain/entities/node_completion_state.dart';
import 'package:careercraft/features/career_path/domain/entities/research_policy.dart';
import '../../helpers/fake_storage_repository.dart';

class MockAiCoachRepository implements AICoachRepository {
  @override
  Duration Function(int attempt, Duration? retryAfter)? testDelayProvider;

  @override
  Future<InterviewEvaluationResult> evaluateInterviewState({
    required CareerDNA currentDna,
    required List<Map<String, String>> chatHistory,
  }) async {
    return InterviewEvaluationResult(
      assistantResponse: 'Mock evaluation response',
      updatedCareerDNA: currentDna,
      identifiedInformationGaps: [],
      nextQuestion: 'What is your preferred programming language?',
      sufficientForRoadmap: false,
      completionReason: '',
    );
  }

  @override
  Future<RoadmapDraft> generateRoadmapSkeleton(CareerDNA dna) async => throw UnimplementedError();

  @override
  Future<RoadmapNode> expandNodeDetail(RoadmapNode node, CareerDNA dna, [ResearchPolicy? policy]) async => throw UnimplementedError();
}

void main() {
  late FakeStorageRepository fakeStorage;
  late MockAiCoachRepository mockAiRepo;

  setUp(() {
    fakeStorage = FakeStorageRepository();
    mockAiRepo = MockAiCoachRepository();
  });

  test('Session Isolation: new session returns null for roadmap and career DNA without falling back to global state', () async {
    final globalRoadmap = const Roadmap(
      id: 'global-1',
      generatedForRole: 'Developer',
      title: 'Global Roadmap',
      summary: 'Global Summary',
      estimatedDuration: '6 months',
    );
    final globalDna = CareerDNA(targetRole: 'Global Role');

    await fakeStorage.saveRoadmap(globalRoadmap);
    await fakeStorage.saveCareerDNA(globalDna);

    final sessionRoadmap = await fakeStorage.getRoadmapForSession('new_session_123');
    final sessionDna = await fakeStorage.getCareerDNAForSession('new_session_123');

    expect(sessionRoadmap, isNull);
    expect(sessionDna, isNull);
  });

  test('Legacy Chat Isolation: new non-default session starts with empty chat history', () async {
    await fakeStorage.saveChatState([
      {'role': 'assistant', 'content': 'Legacy greeting'}
    ], 'interviewing');

    final container = ProviderContainer(
      overrides: [
        storageRepositoryProvider.overrideWithValue(fakeStorage),
        aiCoachRepositoryProvider.overrideWithValue(mockAiRepo),
        generateRoadmapUseCaseProvider.overrideWithValue(GenerateRoadmapUseCase(mockAiRepo, fakeStorage)),
      ],
    );
    addTearDown(container.dispose);

    // Keep providers listened so autoDispose doesn't dispose them during async _init()
    container.listen(interviewControllerFamilyProvider('new_session_456'), (_, _) {});
    container.listen(interviewControllerFamilyProvider('default_career_path'), (_, _) {});

    await Future.delayed(const Duration(milliseconds: 100));

    final state = container.read(interviewControllerFamilyProvider('new_session_456'));
    expect(state.chatHistory, isEmpty);

    final defaultState = container.read(interviewControllerFamilyProvider('default_career_path'));
    expect(defaultState.chatHistory, hasLength(1));
    expect(defaultState.chatHistory.first['content'], 'Legacy greeting');
  });

  test('Rapid Session Forking: 10 rapid forks produce unique IDs and deep-copy PathVersions', () async {
    final original = ChatSession(
      id: 'source_session',
      feature: 'career_path',
      title: 'Source Session',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      messages: const [
        {'role': 'user', 'content': 'Source message'}
      ],
      currentVersion: 2,
    );
    await fakeStorage.saveChatSession(original);

    final version1 = PathVersion(
      id: 'v1_source',
      sessionId: 'source_session',
      versionNumber: 1,
      roadmapJson: '{"v": 1}',
      changeSummary: 'Init',
      createdAt: DateTime.now(),
    );
    final version2 = PathVersion(
      id: 'v2_source',
      sessionId: 'source_session',
      versionNumber: 2,
      roadmapJson: '{"v": 2}',
      changeSummary: 'Update',
      createdAt: DateTime.now(),
    );
    await fakeStorage.savePathVersion(version1);
    await fakeStorage.savePathVersion(version2);

    final forkedIds = <String>{};
    for (var i = 0; i < 10; i++) {
      final forked = await fakeStorage.forkSession('source_session');
      forkedIds.add(forked.id);

      final forkedVersions = await fakeStorage.getPathVersions(forked.id);
      expect(forkedVersions, hasLength(2));
      expect(forkedVersions[0].versionNumber, 1);
      expect(forkedVersions[1].versionNumber, 2);
      expect(forkedVersions[0].sessionId, forked.id);
      expect(forkedVersions[1].sessionId, forked.id);
      expect(forkedVersions[0].id, isNot(equals('v1_source')));
    }

    expect(forkedIds, hasLength(10));
  });

  test('Active Session Validation: loadSessions resets dangling activeSessionId when switching features', () async {
    final session1 = ChatSession(
      id: 'cp_1',
      feature: 'career_path',
      title: 'Career Path Session',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    final session2 = ChatSession(
      id: 'jh_1',
      feature: 'job_hunter',
      title: 'Job Hunter Session',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await fakeStorage.saveChatSession(session1);
    await fakeStorage.saveChatSession(session2);

    final container = ProviderContainer(
      overrides: [
        storageRepositoryProvider.overrideWithValue(fakeStorage),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(chatSessionNotifierProvider.notifier);
    await Future.delayed(const Duration(milliseconds: 50));

    // Load career path sessions
    await notifier.loadSessions(feature: 'career_path');
    var state = container.read(chatSessionNotifierProvider);
    expect(state.activeSessionId, 'cp_1');

    // Switch feature to job_hunter: activeSessionId resets to jh_1
    await notifier.loadSessions(feature: 'job_hunter');
    state = container.read(chatSessionNotifierProvider);
    expect(state.activeSessionId, 'jh_1');
    expect(state.activeSession?.id, 'jh_1');

    // Switch feature to deep_research (empty): activeSessionId resets to null
    await notifier.loadSessions(feature: 'deep_research');
    state = container.read(chatSessionNotifierProvider);
    expect(state.activeSessionId, isNull);
    expect(state.activeSession, isNull);
  });

  test('RoadmapNotifier: node mutation methods write exclusively to session storage', () async {
    final testRoadmap = Roadmap(
      id: 'session_roadmap_1',
      generatedForRole: 'Developer',
      title: 'Session Path',
      summary: 'Summary',
      estimatedDuration: '1 month',
      stages: [
        RoadmapStage(
          id: 'stage-1',
          title: 'Stage 1',
          objective: 'Obj 1',
          nodes: [
            RoadmapNode(
              id: 'node-1',
              title: 'Node 1',
              briefDescription: 'Desc 1',
              whyThisMatters: 'Why 1',
              estimatedDuration: '1 week',
              status: NodeCompletionState.unlocked,
              taskCompletionStates: {'Task A': false},
            )
          ],
        )
      ],
    );

    await fakeStorage.saveRoadmapForSession('s_test', testRoadmap);

    final container = ProviderContainer(
      overrides: [
        storageRepositoryProvider.overrideWithValue(fakeStorage),
        aiCoachRepositoryProvider.overrideWithValue(mockAiRepo),
        calculateRoadmapPacingUseCaseProvider.overrideWithValue(CalculateRoadmapPacingUseCase(fakeStorage)),
      ],
    );
    addTearDown(container.dispose);

    container.listen(roadmapNotifierFamilyProvider('s_test'), (_, _) {});

    final roadmapNotifier = container.read(roadmapNotifierFamilyProvider('s_test').notifier);
    await roadmapNotifier.reload();

    // Perform task toggle
    await roadmapNotifier.toggleTask('node-1', 'Task A');

    final updatedSessionRoadmap = await fakeStorage.getRoadmapForSession('s_test');
    expect(updatedSessionRoadmap?.stages.first.nodes.first.taskCompletionStates['Task A'], isTrue);

    // Global roadmap must NOT have been created or overwritten
    final globalRoadmap = await fakeStorage.getRoadmap();
    expect(globalRoadmap, isNull);
  });
}
