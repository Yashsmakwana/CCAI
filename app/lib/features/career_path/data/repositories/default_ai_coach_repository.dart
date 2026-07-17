import 'dart:convert';
import 'package:careercraft/core/ai/domain/ai_credential_store.dart';
import 'package:careercraft/core/ai/domain/ai_provider_client.dart';
import 'package:careercraft/core/ai/domain/ai_model_config.dart';
import 'package:careercraft/features/settings/domain/repositories/ai_config_repository.dart';
import '../../domain/entities/career_dna.dart';
import '../../domain/entities/learning_resource.dart';
import '../../domain/entities/roadmap_draft.dart';
import '../../domain/entities/roadmap_node.dart';
import '../../domain/repositories/ai_coach_repository.dart';
import '../../domain/entities/interview_evaluation_result.dart';
import 'package:careercraft/features/career_path/data/ai/prompts/interview_prompt.dart';
import 'package:careercraft/features/career_path/data/ai/prompts/roadmap_prompt.dart';
import 'package:careercraft/features/career_path/data/ai/prompts/node_expansion_prompt.dart';
import '../../domain/entities/research_policy.dart';
import '../../domain/repositories/search_provider.dart';
import '../../domain/services/evidence_curator.dart';

class DefaultAICoachRepository implements AICoachRepository {
  final AIProviderClient _client;
  final AIConfigRepository _configRepo;
  final AICredentialStore _credStore;
  final SearchProvider _searchProvider;
  final EvidenceCurator _evidenceCurator;

  Duration Function(int attempt, Duration? retryAfter)? testDelayProvider;

  DefaultAICoachRepository(
    this._client,
    this._configRepo,
    this._credStore,
    this._searchProvider,
    this._evidenceCurator,
  );

  Future<String> _getApiKey(String providerName) async {
    final key = await _credStore.getApiKey(providerName);
    if (key == null || key.isEmpty) throw Exception('API Key not found for $providerName');
    return key;
  }

  Future<String> _generateTextWithRetry({
    required AIModelConfig config,
    required String apiKey,
    required String systemPrompt,
    required String userPrompt,
    List<Map<String, String>> history = const [],
    int maxAttempts = 5,
  }) async {
    int attempt = 0;
    while (true) {
      attempt++;
      try {
        return await _client.generateText(
          config: config,
          apiKey: apiKey,
          systemPrompt: systemPrompt,
          userPrompt: userPrompt,
          history: history,
        );
      } catch (error) {
        if (error is AIFailure && error.type == AIFailureType.nonRetryable) {
          rethrow;
        }
        if (attempt >= maxAttempts) {
          rethrow;
        }

        Duration delay;
        if (testDelayProvider != null) {
          delay = testDelayProvider!(attempt, error is AIFailure ? error.retryAfter : null);
        } else if (error is AIFailure && error.retryAfter != null) {
          delay = error.retryAfter!;
        } else {
          final baseMs = (1 << (attempt - 1)) * 1000;
          final jitterPercent = (DateTime.now().microsecondsSinceEpoch % 20 - 10) / 100.0;
          final delayMs = (baseMs * (1 + jitterPercent)).round();
          delay = Duration(milliseconds: delayMs);
        }

        await Future.delayed(delay);
      }
    }
  }

  @override
  Future<InterviewEvaluationResult> evaluateInterviewState({
    required CareerDNA currentDna,
    required List<Map<String, String>> chatHistory,
  }) async {
    final config = await _configRepo.getConfig();
    if (config == null) throw Exception('AI Configuration not found');
    final apiKey = await _getApiKey(config.provider.name);

    final response = await _generateTextWithRetry(
      config: config,
      apiKey: apiKey,
      systemPrompt: interviewSystemPrompt,
      userPrompt: 'Evaluate state and ask next question. Current DNA: ${jsonEncode({
        "targetRole": currentDna.targetRole,
        "currentProficiency": currentDna.currentProficiency,
        "backgroundSkills": currentDna.backgroundSkills
      })}',
      history: chatHistory,
    );
    
    try {
      final data = _decodeObject(response);
      final dnaData = _requiredObject(data, 'updatedCareerDNA');

      final updatedDna = currentDna.copyWith(
        targetRole: dnaData['targetRole'] ?? currentDna.targetRole,
        currentProficiency: dnaData['currentProficiency'] ?? currentDna.currentProficiency,
        backgroundSkills: _asStrings(dnaData['backgroundSkills'] ?? [], 'backgroundSkills'),
      );

      final sufficient = (data['sufficientForRoadmap'] == true);

      return InterviewEvaluationResult(
        assistantResponse: _requiredString(data, 'assistantResponse'),
        updatedCareerDNA: updatedDna,
        identifiedInformationGaps: _asStrings(data['identifiedInformationGaps'] ?? [], 'identifiedInformationGaps'),
        nextQuestion: data['nextQuestion']?.toString() ?? '',
        sufficientForRoadmap: sufficient,
        completionReason: data['completionReason']?.toString() ?? '',
      );
    } catch (error) {
      if (error is AIFailure && error.type == AIFailureType.nonRetryable) {
        rethrow;
      }
      if (error is FormatException) {
        throw AIFailure(
          'Validation failed: ${error.message}',
          AIFailureType.validation,
        );
      }
      rethrow;
    }
  }

  @override
  Future<RoadmapDraft> generateRoadmapSkeleton(CareerDNA dna) async {
    final config = await _configRepo.getConfig();
    if (config == null) throw Exception('AI Configuration not found');
    final apiKey = await _getApiKey(config.provider.name);

    final initialUserPrompt = 'Generate a roadmap for Career DNA: ${jsonEncode({
      'targetRole': dna.targetRole,
      'currentProficiency': dna.currentProficiency,
      'backgroundSkills': dna.backgroundSkills,
    })}';

    final history = <Map<String, String>>[];
    String currentUserPrompt = initialUserPrompt;
    int repairAttempts = 0;
    const int maxRepairAttempts = 3;

    while (true) {
      repairAttempts++;
      String response = '';
      try {
        response = await _generateTextWithRetry(
          config: config,
          apiKey: apiKey,
          systemPrompt: roadmapSystemPrompt,
          userPrompt: currentUserPrompt,
          history: history,
        );

        final data = _decodeObject(response);
        return RoadmapDraft(
          title: _requiredString(data, 'title'),
          summary: _requiredString(data, 'summary'),
          estimatedDuration: _requiredString(data, 'estimatedDuration'),
          stages: _requiredList(data, 'stages').map(_readStageDraft).toList(),
        );
      } catch (error) {
        if (error is AIFailure && error.type == AIFailureType.nonRetryable) {
          rethrow;
        }

        if ((error is FormatException || (error is AIFailure && error.type == AIFailureType.validation)) &&
            repairAttempts < maxRepairAttempts) {
          
          final sanitizedDescription = error.toString().replaceAll(RegExp(r'Exception: |FormatException: '), '');
          
          // Build repair history
          history.add({'role': 'user', 'content': currentUserPrompt});
          history.add({'role': 'assistant', 'content': response});

          currentUserPrompt = '''
Your previous response violated the required output contract:
- $sanitizedDescription

Return the complete corrected roadmap object matching the schema.
Return JSON only.
Do not use markdown fences.
Do not add commentary.''';
          continue;
        }

        if (error is FormatException) {
          throw AIFailure(
            'Validation failed: ${error.message}',
            AIFailureType.validation,
          );
        }
        rethrow;
      }
    }
  }

  @override
  Future<RoadmapNode> expandNodeDetail(RoadmapNode node, CareerDNA dna, [ResearchPolicy? policy]) async {
    final config = await _configRepo.getConfig();
    if (config == null) throw Exception('AI Configuration not found');
    final apiKey = await _getApiKey(config.provider.name);

    final targetPolicy = policy ?? ResearchPolicy.direct;

    // 1. Gather and curate evidence under user-selected policy
    String contextBlock = '';
    if (targetPolicy.maxQueries > 0) {
      try {
        final List<String> queries = [];
        if (targetPolicy.targetSources.contains('Official Docs')) {
          queries.add('${node.title} ${dna.targetRole} official documentation');
        }
        if (targetPolicy.targetSources.contains('GitHub Repositories')) {
          queries.add('${node.title} ${dna.targetRole} github code example');
        }
        if (targetPolicy.targetSources.contains('StackOverflow') || 
            targetPolicy.targetSources.contains('Community Forums')) {
          queries.add('${node.title} ${dna.targetRole} common issues deprecation');
        }

        final activeQueries = queries.take(targetPolicy.maxQueries).toList();

        if (activeQueries.isNotEmpty) {
          final searchFutures = activeQueries.map(
            (q) => _searchProvider.search(q, limit: 3).catchError((_) => <Map<String, String>>[]),
          );
          final resultsList = await Future.wait(searchFutures);
          final List<Map<String, String>> rawResults = [];
          for (final res in resultsList) {
            rawResults.addAll(res);
          }

          final packet = _evidenceCurator.curate(rawResults);
          contextBlock = packet.toIntelligenceBlock();
        }
      } catch (_) {
        // Graceful search failure fallback: continue without retrieved context
      }
    }

    final history = <Map<String, String>>[];
    final initialUserPrompt = '${contextBlock}Expand Node: ${node.title} for Role: ${dna.targetRole}';
    String currentUserPrompt = initialUserPrompt;
    int repairAttempts = 0;
    const int maxRepairAttempts = 3;
    Object? lastError;

    while (repairAttempts <= maxRepairAttempts) {
      String response = '';
      try {
        response = await _generateTextWithRetry(
          config: config,
          apiKey: apiKey,
          systemPrompt: nodeExpansionSystemPrompt,
          userPrompt: currentUserPrompt,
          history: history,
        );

        final json = _decodeObject(response);

        // Required fields validation
        final title = json['title'];
        final description = json['description'] ?? json['deepDetail'];
        final refinedEffortHours = json['refinedEffortHours'];
        final tasks = json['tasks'];
        final resources = json['resources'];
        final milestones = json['milestones'];

        if (title == null || description == null || refinedEffortHours == null || tasks == null || resources == null || milestones == null) {
          throw const FormatException('Missing required fields in response (title, description/deepDetail, refinedEffortHours, tasks, resources, milestones).');
        }

        if (title is! String || description is! String || refinedEffortHours is! int) {
          throw const FormatException('Invalid type for title, description, or refinedEffortHours.');
        }

        // Case-insensitive trimmed check for title
        if (title.trim().toLowerCase() != node.title.trim().toLowerCase()) {
          throw FormatException('Title "$title" does not match expected title "${node.title}".');
        }

        // Check tasks
        if (tasks is! List || tasks.length < 3) {
          throw const FormatException('tasks must be a list with at least 3 items.');
        }
        final parsedTasks = <String>[];
        for (var t in tasks) {
          if (t is! String) throw const FormatException('All tasks must be strings.');
          parsedTasks.add(t);
        }

        // Check milestones
        if (milestones is! List || milestones.isEmpty) {
          throw const FormatException('milestones must be a list with at least 1 item.');
        }
        final parsedMilestones = <String>[];
        for (var m in milestones) {
          if (m is! String) throw const FormatException('All milestones must be strings.');
          parsedMilestones.add(m);
        }

        // Check resources
        if (resources is! List || resources.isEmpty) {
          throw const FormatException('resources must be a list with at least 1 item.');
        }
        final parsedResources = <LearningResource>[];
        for (var r in resources) {
          if (r is! Map) throw const FormatException('Resource must be a JSON object.');
          final rMap = Map<String, dynamic>.from(r);
          final resTitle = rMap['title'];
          final resType = rMap['type'];
          final resQuery = rMap['searchQuery'];
          final resDesc = rMap['description'];

          if (resTitle == null || resType == null || resQuery == null || resDesc == null) {
            throw const FormatException('Resource object missing required fields (title, type, searchQuery, description).');
          }
          if (resTitle is! String || resType is! String || resQuery is! String || resDesc is! String) {
            throw const FormatException('Resource fields must be strings.');
          }

          // Check no URL pattern
          if (_hasUrlPattern(resTitle) || _hasUrlPattern(resType) || _hasUrlPattern(resQuery) || _hasUrlPattern(resDesc)) {
            throw const FormatException('Resource contains a URL pattern. URLs are strictly forbidden; use search queries instead.');
          }

          parsedResources.add(LearningResource(
            id: '${DateTime.now().microsecondsSinceEpoch}_${parsedResources.length}',
            title: resTitle,
            type: resType,
            searchQuery: resQuery,
            description: resDesc,
          ));
        }

        // Success!
        return node.copyWith(
          deepDetail: description,
          refinedEffortHours: refinedEffortHours,
          tasks: parsedTasks,
          resources: parsedResources,
          milestones: parsedMilestones,
        );

      } catch (error) {
        if (error is AIFailure && error.type == AIFailureType.nonRetryable) {
          rethrow;
        }

        lastError = error;
        repairAttempts++;
        if (repairAttempts > maxRepairAttempts) {
          break;
        }

        final sanitizedDescription = error.toString().replaceAll(RegExp(r'Exception: |FormatException: '), '');

        history.add({'role': 'user', 'content': currentUserPrompt});
        history.add({'role': 'assistant', 'content': response});

        currentUserPrompt = '''
The response violated the contract. Correct it: (1) Output search queries, not URLs. (2) Match the JSON schema exactly. Return JSON only.
Error details: $sanitizedDescription''';
      }
    }

    if (lastError != null) {
      if (lastError is FormatException) {
        throw lastError;
      }
      throw FormatException('Failed to expand node details after $maxRepairAttempts repair attempts. Last error: $lastError');
    }
    throw const FormatException('Failed to expand node details: unknown error.');
  }

  bool _hasUrlPattern(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('http://') || lower.contains('https://')) return true;
    
    // Check for common domain endings with a slash or boundary, e.g. .com/, .org/, .net/, or .dev/
    final urlRegex = RegExp(r'\b[a-z0-9\-]+\.(com|org|net|edu|gov|io|dev|co)\b');
    return urlRegex.hasMatch(lower);
  }

  RoadmapNode _generateFallbackNode(RoadmapNode node) {
    final skill = node.skillTags.isNotEmpty ? node.skillTags.first : node.title;
    final effort = node.estimatedEffortHours ?? 10;
    
    return node.copyWith(
      deepDetail: 'This guide covers foundational and advanced concepts of $skill, including best practices, common architectures, and implementation patterns.',
      refinedEffortHours: effort,
      tasks: [
        'Research core concepts and official documentation for $skill',
        'Set up a local development environment and write a hello-world application for $skill',
        'Build a comprehensive practice project applying best practices and advanced features of $skill',
      ],
      resources: [
        LearningResource(
          id: 'fallback_res_1_${node.id}',
          title: 'Official $skill Documentation',
          type: 'documentation',
          searchQuery: 'official $skill documentation and getting started guide',
          description: 'The official documentation portal containing guides, API references, and tutorials.',
        ),
      ],
      milestones: [
        'Successfully build and run a demo project demonstrating proficiency in $skill',
      ],
    );
  }

  RoadmapStageDraft _readStageDraft(dynamic value) {
    final data = _asObject(value, 'stage');
    return RoadmapStageDraft(
      title: _requiredString(data, 'title'),
      objective: _requiredString(data, 'objective'),
      nodes: _requiredList(data, 'nodes').map(_readNodeDraft).toList(),
    );
  }

  RoadmapNodeDraft _readNodeDraft(dynamic value) {
    final data = _asObject(value, 'node');
    return RoadmapNodeDraft(
      title: _requiredString(data, 'title'),
      briefDescription: _requiredString(data, 'briefDescription'),
      whyThisMatters: _requiredString(data, 'whyThisMatters'),
      estimatedDuration: _requiredString(data, 'estimatedDuration'),
      skillTags: _requiredStrings(data, 'skillTags'),
      prerequisiteReferences: _optionalStrings(data, 'prerequisites'),
    );
  }

  Map<String, dynamic> _decodeObject(String response) {
    try {
      final extracted = _extractJsonAndStripFence(response);
      return _asObject(jsonDecode(extracted), 'response');
    } on FormatException catch (error) {
      throw AIFailure(
        'AI returned invalid structured data: ${error.message}',
        AIFailureType.validation,
      );
    }
  }

  String _extractJsonAndStripFence(String response) {
    var cleaned = response.trim();
    
    // Remove markdown code fences if present
    if (cleaned.startsWith('```')) {
      final lines = cleaned.split('\n');
      if (lines.first.startsWith('```')) {
        lines.removeAt(0);
      }
      if (lines.isNotEmpty && lines.last.startsWith('```')) {
        lines.removeLast();
      }
      cleaned = lines.join('\n').trim();
    }
    
    // Extract first '{' to last '}' to handle prose prefix/suffix
    final firstBrace = cleaned.indexOf('{');
    final lastBrace = cleaned.lastIndexOf('}');
    if (firstBrace != -1 && lastBrace != -1 && lastBrace > firstBrace) {
      cleaned = cleaned.substring(firstBrace, lastBrace + 1);
    }
    
    return cleaned.trim();
  }

  Map<String, dynamic> _requiredObject(Map<String, dynamic> data, String key) {
    return _asObject(data[key], key);
  }

  Map<String, dynamic> _asObject(dynamic value, String field) {
    if (value is! Map) throw FormatException('$field must be an object.');
    return Map<String, dynamic>.from(value);
  }

  String _requiredString(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is! String) throw FormatException('$key must be a string.');
    return value;
  }

  String? _optionalString(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value == null) return null;
    if (value is! String) throw FormatException('$key must be a string.');
    return value;
  }

  List<dynamic> _requiredList(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is! List) throw FormatException('$key must be a list.');
    return value;
  }

  List<String> _requiredStrings(Map<String, dynamic> data, String key) {
    return _asStrings(_requiredList(data, key), key);
  }

  List<String> _optionalStrings(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value == null) return const [];
    if (value is! List) throw FormatException('$key must be a list.');
    return _asStrings(value, key);
  }

  List<String> _asStrings(List<dynamic> values, String field) {
    if (values.any((value) => value is! String)) {
      throw FormatException('$field must contain only strings.');
    }
    return values.cast<String>();
  }
}
