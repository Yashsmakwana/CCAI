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
      assistantResponse: 'Mock',
      updatedCareerDNA: currentDna,
      identifiedInformationGaps: [],
      nextQuestion: 'Next',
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

  test('ChatSession entity copyWith, toMap, fromMap work correctly', () {
    final now = DateTime.now();
    final session = ChatSession(
      id: 's1',
      feature: 'career_path',
      title: 'Test Session',
      iconName: 'chat',
      createdAt: now,
      updatedAt: now,
      messages: [
        {'role': 'user', 'content': 'Hello'}
      ],
      parentSessionId: null,
      currentVersion: 1,
      isArchived: false,
    );

    final map = session.toMap();
    final restored = ChatSession.fromMap(map);

    expect(restored.id, 's1');
    expect(restored.feature, 'career_path');
    expect(restored.title, 'Test Session');
    expect(restored.messages.length, 1);
    expect(restored.messages.first['content'], 'Hello');
  });

  test('PathVersion entity serialization and deserialization', () {
    final now = DateTime.now();
    final version = PathVersion(
      id: 'v1',
      sessionId: 's1',
      versionNumber: 2,
      roadmapJson: '{"title": "Path v2"}',
      changeSummary: 'Updated nodes',
      createdAt: now,
    );

    final map = version.toMap();
    final restored = PathVersion.fromMap(map);

    expect(restored.id, 'v1');
    expect(restored.sessionId, 's1');
    expect(restored.versionNumber, 2);
    expect(restored.roadmapJson, contains('Path v2'));
  });

  test('ChatSessionNotifier creates new session and sets active', () async {
    final container = ProviderContainer(
      overrides: [
        storageRepositoryProvider.overrideWithValue(fakeStorage),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(chatSessionNotifierProvider.notifier);
    final session = await notifier.createNewSession(
      feature: 'career_path',
      title: 'New Path',
    );

    final state = container.read(chatSessionNotifierProvider);
    expect(state.sessions.length, 1);
    expect(state.activeSessionId, session.id);
    expect(state.activeSession?.title, 'New Path');
  });

  test('ChatSessionNotifier forks active session cleanly', () async {
    final container = ProviderContainer(
      overrides: [
        storageRepositoryProvider.overrideWithValue(fakeStorage),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(chatSessionNotifierProvider.notifier);
    final original = await notifier.createNewSession(
      feature: 'career_path',
      title: 'Original Path',
    );

    await notifier.updateActiveSessionMessages([
      {'role': 'user', 'content': 'Initial Goal'}
    ]);

    final forked = await notifier.forkActiveSession();
    expect(forked, isNotNull);
    expect(forked?.parentSessionId, original.id);
    expect(forked?.title, contains('Fork'));

    final state = container.read(chatSessionNotifierProvider);
    expect(state.sessions.length, 2);
    expect(state.activeSessionId, forked?.id);
  });

  test('ChatSessionNotifier increments active session version', () async {
    final container = ProviderContainer(
      overrides: [
        storageRepositoryProvider.overrideWithValue(fakeStorage),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(chatSessionNotifierProvider.notifier);
    await notifier.createNewSession(
      feature: 'career_path',
      title: 'Versioned Path',
    );

    await notifier.incrementActiveSessionVersion(
      changeSummary: 'Add Flutter node',
      roadmapJsonSnapshot: '{"v": 2}',
    );

    final state = container.read(chatSessionNotifierProvider);
    expect(state.activeSession?.currentVersion, 2);

    final versions = await fakeStorage.getPathVersions(state.activeSessionId!);
    expect(versions.length, 1);
    expect(versions.first.versionNumber, 2);
    expect(versions.first.changeSummary, 'Add Flutter node');
  });

  test('Family providers instantiate per-session controllers', () {
    final generateUseCase = GenerateRoadmapUseCase(mockAiRepo, fakeStorage);
    final pacingUseCase = CalculateRoadmapPacingUseCase(fakeStorage);

    final container = ProviderContainer(
      overrides: [
        storageRepositoryProvider.overrideWithValue(fakeStorage),
        aiCoachRepositoryProvider.overrideWithValue(mockAiRepo),
        generateRoadmapUseCaseProvider.overrideWithValue(generateUseCase),
        calculateRoadmapPacingUseCaseProvider.overrideWithValue(pacingUseCase),
      ],
    );
    addTearDown(container.dispose);

    final controller1 = container.read(interviewControllerFamilyProvider('session_1').notifier);
    final controller2 = container.read(interviewControllerFamilyProvider('session_2').notifier);

    expect(controller1.sessionId, 'session_1');
    expect(controller2.sessionId, 'session_2');

    final roadmap1 = container.read(roadmapNotifierFamilyProvider('session_1').notifier);
    final roadmap2 = container.read(roadmapNotifierFamilyProvider('session_2').notifier);

    expect(roadmap1.sessionId, 'session_1');
    expect(roadmap2.sessionId, 'session_2');
  });
}
