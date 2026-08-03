
library;

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:careercraft/core/ai/data/secure_credential_store.dart';
import 'package:careercraft/core/ai/data/ai_provider_client.dart';
import 'package:careercraft/core/ai/domain/ai_model_config.dart';
import 'package:careercraft/core/ai/domain/ai_provider.dart';
import 'package:careercraft/features/settings/data/ai_config_repository.dart';
import 'package:careercraft/features/career_path/data/repositories/ai_coach_repository.dart';
import 'package:careercraft/features/career_path/data/repositories/tavily_search_provider.dart';
import 'package:careercraft/features/career_path/domain/services/evidence_curator.dart';
import 'package:careercraft/features/career_path/domain/entities/career_dna.dart';
import 'package:careercraft/features/career_path/domain/entities/roadmap.dart';
import 'package:careercraft/features/career_path/domain/entities/roadmap_stage.dart';
import 'package:careercraft/features/career_path/domain/entities/roadmap_node.dart';
import 'package:careercraft/features/career_path/domain/entities/node_completion_state.dart';
import 'package:careercraft/features/career_path/domain/entities/pacing_preferences.dart';
import 'package:careercraft/features/career_path/application/calculate_roadmap_pacing_use_case.dart';
import 'package:careercraft/features/career_path/data/ai/prompts/node_expansion_prompt.dart';
import 'package:careercraft/features/career_path/domain/entities/research_policy.dart';
import '../../helpers/fake_storage_repository.dart';

class FakeSearchProvider implements TavilySearchProvider {
  @override
  int get totalCreditsSpent => 0;

  @override
  Future<List<Map<String, String>>> search(String query, {int limit = 5}) async => const [];

  @override
  Future<TavilySearchResponse> searchDetailed(
    String query, {
    int limit = 5,
    String searchDepth = 'basic',
    int max429Retries = 3,
  }) async {
    return TavilySearchResponse.success(results: const [], creditsUsed: 0);
  }
}

class MockSearchProvider implements TavilySearchProvider {
  final List<String> calledQueries = [];

  @override
  int get totalCreditsSpent => 0;

  @override
  Future<List<Map<String, String>>> search(String query, {int limit = 5}) async {
    calledQueries.add(query);
    return [
      {
        'title': 'Search Result for $query',
        'url': 'https://example.com/result',
        'content': 'Some curated evidence for $query.',
      }
    ];
  }

  @override
  Future<TavilySearchResponse> searchDetailed(
    String query, {
    int limit = 5,
    String searchDepth = 'basic',
    int max429Retries = 3,
  }) async {
    final results = await search(query, limit: limit);
    return TavilySearchResponse.success(results: results, creditsUsed: 1);
  }
}

class MockAIProviderClient implements AIProviderClient {
  @override
  Dio get dio => Dio();
  int callCount = 0;
  final List<dynamic> responses;

  MockAIProviderClient(this.responses);

  @override
  Future<String> generateText({
    required AIModelConfig config,
    required String apiKey,
    required String systemPrompt,
    required String userPrompt,
    List<Map<String, String>> history = const [],
  }) async {
    if (callCount >= responses.length) {
      throw Exception('No response configured for attempt $callCount');
    }
    final next = responses[callCount++];
    if (next is Exception) {
      throw next;
    }
    return next as String;
  }

  @override
  Future<bool> testConnection({
    required AIModelConfig config,
    required String apiKey,
  }) async => true;
}

class FakeAIConfigRepository implements AIConfigRepository {
  @override Future<void> saveConfig(AIModelConfig config) async {}
  @override Future<AIModelConfig?> getConfig() async => const AIModelConfig(
    provider: AIProvider.openRouter,
    modelId: 'openrouter/free',
  );
  @override Future<void> clearConfig() async {}
}

class FakeAICredentialStore implements SecureCredentialStore {
  @override Future<void> saveApiKey(String providerName, String apiKey) async {}
  @override Future<String?> getApiKey(String providerName) async => 'fake-key';
  @override Future<bool> hasApiKey(String providerName) async => true;
  @override Future<void> deleteApiKey(String providerName) async {}
}

void main() {
  group('nodeExpansionSystemPrompt validations', () {
    test('defines required properties and explicitly forbids URLs', () {
      expect(nodeExpansionSystemPrompt, contains('"title"'));
      expect(nodeExpansionSystemPrompt, contains('"description"'));
      expect(nodeExpansionSystemPrompt, contains('"refinedEffortHours"'));
      expect(nodeExpansionSystemPrompt, contains('"tasks"'));
      expect(nodeExpansionSystemPrompt, contains('"resources"'));
      expect(nodeExpansionSystemPrompt, contains('"milestones"'));
      expect(nodeExpansionSystemPrompt, contains('searchQuery'));
      expect(nodeExpansionSystemPrompt, contains('Must NOT be a URL'));
      expect(nodeExpansionSystemPrompt, contains('URL'));
    });
  });

  group('AICoachRepository.expandNodeDetail validation & repair loop', () {
    final dna = CareerDNA(
      targetRole: 'Flutter Dev',
      currentProficiency: 'Intermediate',
      backgroundSkills: ['Dart'],
    );

    final node = RoadmapNode(
      id: 'node-1',
      title: 'State Management with Riverpod',
      briefDescription: 'Brief',
      whyThisMatters: 'Matters',
      estimatedDuration: '1 week',
      estimatedEffortHours: 10,
    );

    final validResponse = jsonEncode({
      'title': 'State Management with Riverpod',
      'description': 'A deep dive into Riverpod provider architecture.',
      'refinedEffortHours': 12,
      'tasks': [
        'Understand ProviderContainer and ProviderScope',
        'Implement StateProvider and StateNotifierProvider',
        'Learn AsyncNotifierProvider and riverpod_generator'
      ],
      'resources': [
        {
          'title': 'Official Riverpod Documentation',
          'type': 'documentation',
          'searchQuery': 'official Riverpod documentation package website',
          'description': 'Guides on how to use Riverpod.'
        }
      ],
      'milestones': [
        'Build a functional application with AsyncNotifier'
      ]
    });

    test('happy path: validates and returns expanded node successfully', () async {
      final client = MockAIProviderClient([validResponse]);
      final repo = AICoachRepository(client, FakeAIConfigRepository(), FakeAICredentialStore(), FakeSearchProvider(), EvidenceCurator());

      final result = await repo.expandNodeDetail(node, dna);
      expect(result.deepDetail, 'A deep dive into Riverpod provider architecture.');
      expect(result.refinedEffortHours, 12);
      expect(result.tasks.length, 3);
      expect(result.resources.first.title, 'Official Riverpod Documentation');
      expect(result.resources.first.searchQuery, 'official Riverpod documentation package website');
      expect(result.milestones.first, 'Build a functional application with AsyncNotifier');
    });

    test('repair path: retries on invalid title and succeeds on corrected attempt', () async {
      final invalidTitleResponse = jsonEncode({
        'title': 'Wrong Node Title',
        'description': 'A deep dive into Riverpod.',
        'refinedEffortHours': 12,
        'tasks': ['Task 1', 'Task 2', 'Task 3'],
        'resources': [
          {
            'title': 'Resource 1',
            'type': 'documentation',
            'searchQuery': 'some query',
            'description': 'Desc'
          }
        ],
        'milestones': ['Milestone 1']
      });

      final client = MockAIProviderClient([invalidTitleResponse, validResponse]);
      final repo = AICoachRepository(client, FakeAIConfigRepository(), FakeAICredentialStore(), FakeSearchProvider(), EvidenceCurator());

      final result = await repo.expandNodeDetail(node, dna);
      expect(result.refinedEffortHours, 12);
      expect(client.callCount, 2);
    });

    test('repair path: retries on URL pattern and succeeds on corrected attempt', () async {
      final urlResponse = jsonEncode({
        'title': 'State Management with Riverpod',
        'description': 'A deep dive into Riverpod.',
        'refinedEffortHours': 12,
        'tasks': ['Task 1', 'Task 2', 'Task 3'],
        'resources': [
          {
            'title': 'Resource 1',
            'type': 'documentation',
            'searchQuery': 'https://riverpod.dev/getting-started',
            'description': 'Desc'
          }
        ],
        'milestones': ['Milestone 1']
      });

      final client = MockAIProviderClient([urlResponse, validResponse]);
      final repo = AICoachRepository(client, FakeAIConfigRepository(), FakeAICredentialStore(), FakeSearchProvider(), EvidenceCurator());

      final result = await repo.expandNodeDetail(node, dna);
      expect(result.resources.first.searchQuery, 'official Riverpod documentation package website');
      expect(client.callCount, 2);
    });

    test('search integration path: generates dynamic queries, searches, and passes results to node expansion', () async {
      final generatedQueriesResponse = jsonEncode([
        'advanced query 1',
        'advanced query 2'
      ]);
      final client = MockAIProviderClient([generatedQueriesResponse, validResponse]);
      
      final searchProvider = MockSearchProvider();
      final repo = AICoachRepository(
        client,
        FakeAIConfigRepository(),
        FakeAICredentialStore(),
        searchProvider,
        EvidenceCurator(),
      );

      final result = await repo.expandNodeDetail(node, dna, ResearchPolicy.fast);
      
      expect(result.deepDetail, 'A deep dive into Riverpod provider architecture.');
      expect(client.callCount, 2); // 1 for query generation, 1 for expansion
      expect(searchProvider.calledQueries.length, 2);
      expect(searchProvider.calledQueries[0], 'advanced query 1');
      expect(searchProvider.calledQueries[1], 'advanced query 2');
    });

    test('fallback path: throws FormatException if all attempts fail', () async {
      final badResponse = '{malformed json}';
      final client = MockAIProviderClient([badResponse, badResponse, badResponse, badResponse]);
      final repo = AICoachRepository(client, FakeAIConfigRepository(), FakeAICredentialStore(), FakeSearchProvider(), EvidenceCurator());

      expect(() => repo.expandNodeDetail(node, dna), throwsA(isA<FormatException>()));
    });
  });

  group('CalculateRoadmapPacingUseCase tests', () {
    late FakeStorageRepository storageRepo;
    late CalculateRoadmapPacingUseCase useCase;

    setUp(() {
      storageRepo = FakeStorageRepository();
      useCase = CalculateRoadmapPacingUseCase(storageRepo);
    });

    test('recalculates scheduled dates based on pacing and prerequisites', () async {
      final nodeA = RoadmapNode(
        id: 'A',
        title: 'Node A',
        briefDescription: 'Desc',
        whyThisMatters: 'Matters',
        estimatedDuration: '1 week',
        estimatedEffortHours: 20,
        status: NodeCompletionState.unlocked,
      );
      final nodeB = RoadmapNode(
        id: 'B',
        title: 'Node B',
        briefDescription: 'Desc',
        whyThisMatters: 'Matters',
        estimatedDuration: '1 week',
        estimatedEffortHours: 10,
        prerequisiteIds: ['A'],
        status: NodeCompletionState.locked,
      );

      final roadmap = Roadmap(
        id: 'roadmap-1',
        generatedForRole: 'Flutter Architect',
        title: 'Architect Path',
        summary: 'Summary',
        estimatedDuration: '2 weeks',
        stages: [
          RoadmapStage(id: 's1', title: 'Stage 1', objective: 'Obj', nodes: [nodeA, nodeB])
        ],
      );

      final preferences = const PacingPreferences(availableHoursPerWeek: 10);

      final updatedRoadmap = await useCase.execute(roadmap, preferences);

      final updatedA = updatedRoadmap.stages.first.nodes.firstWhere((n) => n.id == 'A');
      final updatedB = updatedRoadmap.stages.first.nodes.firstWhere((n) => n.id == 'B');

      // A: effort = 20, hoursPerWeek = 10 -> durationDays = (20/10)*7.0 = 14 days
      expect(updatedA.scheduledStartDate, isNotNull);
      expect(updatedA.scheduledEndDate, isNotNull);
      expect(updatedA.scheduledEndDate!.difference(updatedA.scheduledStartDate!).inDays, 14);

      // B starts after A ends: effort = 10, hoursPerWeek = 10 -> durationDays = (10/10)*7.0 = 7 days
      expect(updatedB.scheduledStartDate, updatedA.scheduledEndDate);
      expect(updatedB.scheduledEndDate!.difference(updatedB.scheduledStartDate!).inDays, 7);

      // Verify roadmap is saved to storage
      final savedRoadmap = await storageRepo.getRoadmap();
      expect(savedRoadmap, isNotNull);
      expect(savedRoadmap!.stages.first.nodes.firstWhere((n) => n.id == 'B').scheduledStartDate, updatedA.scheduledEndDate);
    });

    test('handles completed nodes starting and ending on actual times', () async {
      final now = DateTime.now();
      final actualStart = now.subtract(const Duration(days: 5));
      final actualEnd = now.subtract(const Duration(days: 2));

      final completedNode = RoadmapNode(
        id: 'A',
        title: 'Node A',
        briefDescription: 'Desc',
        whyThisMatters: 'Matters',
        estimatedDuration: '1 week',
        status: NodeCompletionState.completed,
        startedAt: actualStart,
        completedAt: actualEnd,
      );

      final nodeB = RoadmapNode(
        id: 'B',
        title: 'Node B',
        briefDescription: 'Desc',
        whyThisMatters: 'Matters',
        estimatedDuration: '1 week',
        estimatedEffortHours: 10,
        prerequisiteIds: ['A'],
        status: NodeCompletionState.unlocked,
      );

      final roadmap = Roadmap(
        id: 'roadmap-1',
        generatedForRole: 'Flutter Architect',
        title: 'Architect Path',
        summary: 'Summary',
        estimatedDuration: '2 weeks',
        stages: [
          RoadmapStage(id: 's1', title: 'Stage 1', objective: 'Obj', nodes: [completedNode, nodeB])
        ],
      );

      final preferences = const PacingPreferences(availableHoursPerWeek: 10);
      final updatedRoadmap = await useCase.execute(roadmap, preferences);

      final updatedA = updatedRoadmap.stages.first.nodes.firstWhere((n) => n.id == 'A');
      final updatedB = updatedRoadmap.stages.first.nodes.firstWhere((n) => n.id == 'B');

      expect(updatedA.scheduledStartDate, actualStart);
      expect(updatedA.scheduledEndDate, actualEnd);

      // Node B starts at max(now, prerequisite end). Since actualEnd is in the past, B starts at now (roughly, or calculated today)
      expect(updatedB.scheduledStartDate!.isAfter(actualEnd), isTrue);
    });

    test('throws ArgumentError on missing prerequisite references', () async {
      final node = RoadmapNode(
        id: 'B',
        title: 'Node B',
        briefDescription: 'Desc',
        whyThisMatters: 'Matters',
        estimatedDuration: '1 week',
        prerequisiteIds: ['NON-EXISTENT'],
      );

      final roadmap = Roadmap(
        id: 'roadmap-1',
        generatedForRole: 'Flutter Architect',
        title: 'Architect Path',
        summary: 'Summary',
        estimatedDuration: '2 weeks',
        stages: [
          RoadmapStage(id: 's1', title: 'Stage 1', objective: 'Obj', nodes: [node])
        ],
      );

      expect(
        () => useCase.execute(roadmap, const PacingPreferences(availableHoursPerWeek: 10)),
        throwsArgumentError,
      );
    });

    test('throws FormatException on cyclical prerequisites', () async {
      final nodeA = RoadmapNode(
        id: 'A',
        title: 'Node A',
        briefDescription: 'Desc',
        whyThisMatters: 'Matters',
        estimatedDuration: '1 week',
        prerequisiteIds: ['B'],
      );
      final nodeB = RoadmapNode(
        id: 'B',
        title: 'Node B',
        briefDescription: 'Desc',
        whyThisMatters: 'Matters',
        estimatedDuration: '1 week',
        prerequisiteIds: ['A'],
      );

      final roadmap = Roadmap(
        id: 'roadmap-1',
        generatedForRole: 'Flutter Architect',
        title: 'Architect Path',
        summary: 'Summary',
        estimatedDuration: '2 weeks',
        stages: [
          RoadmapStage(id: 's1', title: 'Stage 1', objective: 'Obj', nodes: [nodeA, nodeB])
        ],
      );

      expect(
        () => useCase.execute(roadmap, const PacingPreferences(availableHoursPerWeek: 10)),
        throwsFormatException,
      );
    });
  });
}



