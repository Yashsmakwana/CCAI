
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:careercraft/core/ai/data/secure_credential_store.dart';
import 'package:careercraft/core/ai/data/ai_provider_client.dart';
import 'package:careercraft/core/ai/domain/ai_model_config.dart';
import 'package:careercraft/core/ai/domain/ai_provider.dart';
import 'package:careercraft/features/settings/data/ai_config_repository.dart';
import 'package:careercraft/features/career_path/data/repositories/ai_coach_repository.dart';
import 'package:careercraft/features/career_path/domain/entities/career_dna.dart';
import 'package:careercraft/features/career_path/presentation/interview_controller.dart';
import 'package:careercraft/features/career_path/application/generate_roadmap_use_case.dart';
import 'package:careercraft/features/career_path/data/repositories/tavily_search_provider.dart';
import 'package:careercraft/features/career_path/domain/services/evidence_curator.dart';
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

class MockAIProviderClient implements AIProviderClient {
  @override
  Dio get dio => Dio();
  int callCount = 0;
  final List<Object> responses;
  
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
  final dna = CareerDNA(
    targetRole: 'Flutter Dev',
    currentProficiency: 'Intermediate',
    backgroundSkills: ['Dart'],
  );

  final validJsonBody = '''
  {
    "title": "Flutter Path",
    "summary": "Path summary",
    "estimatedDuration": "3 months",
    "stages": [
      {
        "title": "Stage 1",
        "objective": "Stage 1 objective",
        "nodes": [
          {
            "title": "Node 1",
            "briefDescription": "Node 1 desc",
            "whyThisMatters": "Matters",
            "estimatedDuration": "2 weeks",
            "skillTags": ["Dart"],
            "prerequisites": []
          }
        ]
      }
    ]
  }
  ''';

  group('JSON Extraction and Robustness', () {
    test('valid raw JSON', () async {
      final client = MockAIProviderClient([validJsonBody]);
      final repo = AICoachRepository(client, FakeAIConfigRepository(), FakeAICredentialStore(), FakeSearchProvider(), EvidenceCurator());
      
      final draft = await repo.generateRoadmapSkeleton(dna);
      expect(draft.title, 'Flutter Path');
    });

    test('```json fenced JSON', () async {
      final client = MockAIProviderClient(['```json\n$validJsonBody\n```']);
      final repo = AICoachRepository(client, FakeAIConfigRepository(), FakeAICredentialStore(), FakeSearchProvider(), EvidenceCurator());
      
      final draft = await repo.generateRoadmapSkeleton(dna);
      expect(draft.title, 'Flutter Path');
    });

    test('generic fenced JSON', () async {
      final client = MockAIProviderClient(['```\n$validJsonBody\n```']);
      final repo = AICoachRepository(client, FakeAIConfigRepository(), FakeAICredentialStore(), FakeSearchProvider(), EvidenceCurator());
      
      final draft = await repo.generateRoadmapSkeleton(dna);
      expect(draft.title, 'Flutter Path');
    });

    test('leading/trailing whitespace', () async {
      final client = MockAIProviderClient(['   \n\n  $validJsonBody  \n\n ']);
      final repo = AICoachRepository(client, FakeAIConfigRepository(), FakeAICredentialStore(), FakeSearchProvider(), EvidenceCurator());
      
      final draft = await repo.generateRoadmapSkeleton(dna);
      expect(draft.title, 'Flutter Path');
    });

    test('prose-contaminated response', () async {
      final client = MockAIProviderClient([
        'Here is the requested roadmap data: \n$validJsonBody\nHope this helps!'
      ]);
      final repo = AICoachRepository(client, FakeAIConfigRepository(), FakeAICredentialStore(), FakeSearchProvider(), EvidenceCurator());
      
      final draft = await repo.generateRoadmapSkeleton(dna);
      expect(draft.title, 'Flutter Path');
    });

    test('wrong title type', () async {
      final invalidBody = validJsonBody.replaceAll('"title": "Flutter Path"', '"title": 12345');
      final client = MockAIProviderClient([invalidBody, invalidBody, invalidBody]);
      final repo = AICoachRepository(client, FakeAIConfigRepository(), FakeAICredentialStore(), FakeSearchProvider(), EvidenceCurator());
      repo.testDelayProvider = (attempt, retryAfter) => Duration.zero;
      
      await expectLater(
        repo.generateRoadmapSkeleton(dna),
        throwsA(isA<AIFailure>().having((e) => e.type, 'type', AIFailureType.validation)),
      );
    });

    test('missing required field', () async {
      final invalidBody = validJsonBody.replaceAll('"title": "Flutter Path",', '');
      final client = MockAIProviderClient([invalidBody, invalidBody, invalidBody]);
      final repo = AICoachRepository(client, FakeAIConfigRepository(), FakeAICredentialStore(), FakeSearchProvider(), EvidenceCurator());
      repo.testDelayProvider = (attempt, retryAfter) => Duration.zero;
      
      await expectLater(
        repo.generateRoadmapSkeleton(dna),
        throwsA(isA<AIFailure>().having((e) => e.type, 'type', AIFailureType.validation)),
      );
    });
  });

  group('Transient Retries and Backoff', () {
    test('transient failure then success', () async {
      final client = MockAIProviderClient([
        AIFailure('Server error', AIFailureType.transient),
        validJsonBody,
      ]);
      final repo = AICoachRepository(client, FakeAIConfigRepository(), FakeAICredentialStore(), FakeSearchProvider(), EvidenceCurator());
      repo.testDelayProvider = (attempt, retryAfter) => Duration.zero;

      final draft = await repo.generateRoadmapSkeleton(dna);
      expect(draft.title, 'Flutter Path');
      expect(client.callCount, 2);
    });

    test('429 retry', () async {
      final client = MockAIProviderClient([
        AIFailure('Rate limit', AIFailureType.transient, const Duration(milliseconds: 10)),
        validJsonBody,
      ]);
      final repo = AICoachRepository(client, FakeAIConfigRepository(), FakeAICredentialStore(), FakeSearchProvider(), EvidenceCurator());
      int delayAttempts = 0;
      repo.testDelayProvider = (attempt, retryAfter) {
        delayAttempts++;
        expect(retryAfter, const Duration(milliseconds: 10));
        return Duration.zero;
      };

      final draft = await repo.generateRoadmapSkeleton(dna);
      expect(draft.title, 'Flutter Path');
      expect(client.callCount, 2);
      expect(delayAttempts, 1);
    });

    test('500 retry', () async {
      final client = MockAIProviderClient([
        AIFailure('Server down', AIFailureType.transient),
        AIFailure('Server down 2', AIFailureType.transient),
        validJsonBody,
      ]);
      final repo = AICoachRepository(client, FakeAIConfigRepository(), FakeAICredentialStore(), FakeSearchProvider(), EvidenceCurator());
      repo.testDelayProvider = (attempt, retryAfter) => Duration.zero;

      final draft = await repo.generateRoadmapSkeleton(dna);
      expect(draft.title, 'Flutter Path');
      expect(client.callCount, 3);
    });

    test('401 no retry', () async {
      final client = MockAIProviderClient([
        AIFailure('Unauthorized', AIFailureType.nonRetryable),
        validJsonBody,
      ]);
      final repo = AICoachRepository(client, FakeAIConfigRepository(), FakeAICredentialStore(), FakeSearchProvider(), EvidenceCurator());
      repo.testDelayProvider = (attempt, retryAfter) => Duration.zero;

      await expectLater(
        repo.generateRoadmapSkeleton(dna),
        throwsA(isA<AIFailure>().having((e) => e.type, 'type', AIFailureType.nonRetryable)),
      );
      expect(client.callCount, 1);
    });
  });

  group('Structured Output Repair', () {
    test('malformed output repaired successfully', () async {
      final client = MockAIProviderClient([
        'bad-json-response',
        validJsonBody,
      ]);
      final repo = AICoachRepository(client, FakeAIConfigRepository(), FakeAICredentialStore(), FakeSearchProvider(), EvidenceCurator());
      repo.testDelayProvider = (attempt, retryAfter) => Duration.zero;

      final draft = await repo.generateRoadmapSkeleton(dna);
      expect(draft.title, 'Flutter Path');
      expect(client.callCount, 2);
    });

    test('repair attempts exhausted', () async {
      final client = MockAIProviderClient([
        'bad-json-1',
        'bad-json-2',
        'bad-json-3',
        validJsonBody,
      ]);
      final repo = AICoachRepository(client, FakeAIConfigRepository(), FakeAICredentialStore(), FakeSearchProvider(), EvidenceCurator());
      repo.testDelayProvider = (attempt, retryAfter) => Duration.zero;

      await expectLater(
        repo.generateRoadmapSkeleton(dna),
        throwsA(isA<AIFailure>().having((e) => e.type, 'type', AIFailureType.validation)),
      );
      expect(client.callCount, 3);
    });
  });

  group('UX Constraints', () {
    test('duplicate Generate button taps do not duplicate generation', () async {
      final client = MockAIProviderClient([validJsonBody]);
      final repo = AICoachRepository(client, FakeAIConfigRepository(), FakeAICredentialStore(), FakeSearchProvider(), EvidenceCurator());
      final storage = FakeStorageRepository();
      
      final controller = InterviewController(repo, storage, GenerateRoadmapUseCase(repo, storage));
      
      // Inject standard state so we can generate roadmap
      controller.personalizeFurther();
      
      final container = ProviderContainer(
        overrides: [
          interviewControllerProvider.overrideWith((ref) => controller),
        ],
      );
      container.listen(interviewControllerProvider, (previous, next) {});

      // Artificially change state status to generationAvailable
      await controller.provideCriticalDetails(
        targetRole: 'Flutter Dev',
        currentProficiency: 'Intermediate',
        skills: 'Dart',
      );
      
      // Trigger multiple calls concurrently
      final fut1 = controller.generateRoadmap();
      final fut2 = controller.generateRoadmap();
      final fut3 = controller.generateRoadmap();
      
      await Future.wait([fut1, fut2, fut3]);
      
      // Call count should be exactly 1 despite multiple taps
      expect(client.callCount, 1);
    });
  });
}



