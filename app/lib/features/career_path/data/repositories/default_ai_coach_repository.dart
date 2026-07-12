import 'dart:convert';
import 'package:careercraft/core/ai/domain/ai_credential_store.dart';
import 'package:careercraft/core/ai/domain/ai_provider_client.dart';
import 'package:careercraft/core/ai/domain/ai_model_config.dart';
import 'package:careercraft/features/settings/domain/repositories/ai_config_repository.dart';
import '../../domain/entities/career_dna.dart';
import '../../domain/entities/roadmap_draft.dart';
import '../../domain/entities/roadmap_node.dart';
import '../../domain/repositories/ai_coach_repository.dart';
import '../../domain/entities/interview_evaluation_result.dart';
import 'package:careercraft/features/career_path/data/ai/prompts/interview_prompt.dart';
import 'package:careercraft/features/career_path/data/ai/prompts/roadmap_prompt.dart';
import 'package:careercraft/features/career_path/data/ai/prompts/node_expansion_prompt.dart';

class DefaultAICoachRepository implements AICoachRepository {
  final AIProviderClient _client;
  final AIConfigRepository _configRepo;
  final AICredentialStore _credStore;

  Duration Function(int attempt, Duration? retryAfter)? testDelayProvider;

  DefaultAICoachRepository(this._client, this._configRepo, this._credStore);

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
        targetRole: _optionalString(dnaData, 'targetRole') ?? currentDna.targetRole,
        currentProficiency: _optionalString(dnaData, 'currentProficiency') ?? currentDna.currentProficiency,
        backgroundSkills: _requiredStrings(dnaData, 'backgroundSkills'),
      );

      return InterviewEvaluationResult(
        assistantResponse: _requiredString(data, 'assistantResponse'),
        updatedCareerDNA: updatedDna,
        identifiedInformationGaps: _requiredStrings(data, 'identifiedInformationGaps'),
        nextQuestion: _requiredString(data, 'nextQuestion'),
        sufficientForRoadmap: data['sufficientForRoadmap'] == true,
        completionReason: _requiredString(data, 'completionReason'),
      );
    } on FormatException catch (error) {
      throw AIFailure(
        'Validation failed: ${error.message}',
        AIFailureType.validation,
      );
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
  Future<RoadmapNode> expandNodeDetail(RoadmapNode node, CareerDNA dna) async {
    final config = await _configRepo.getConfig();
    if (config == null) throw Exception('AI Configuration not found');
    final apiKey = await _getApiKey(config.provider.name);

    final response = await _generateTextWithRetry(
      config: config,
      apiKey: apiKey,
      systemPrompt: nodeExpansionSystemPrompt,
      userPrompt: 'Expand Node: ${node.title} for Role: ${dna.targetRole}',
    );

    try {
      final json = _decodeObject(response);
      return node.copyWith(
        deepDetail: _requiredString(json, 'deepDetail'),
        tasks: _requiredStrings(json, 'tasks'),
      );
    } on FormatException catch (error) {
      throw AIFailure(
        'Validation failed: ${error.message}',
        AIFailureType.validation,
      );
    }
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
