import 'dart:convert';
import 'package:careercraft/core/ai/domain/ai_credential_store.dart';
import 'package:careercraft/core/ai/domain/ai_provider_client.dart';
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

  DefaultAICoachRepository(this._client, this._configRepo, this._credStore);

  Future<String> _getApiKey(String providerName) async {
    final key = await _credStore.getApiKey(providerName);
    if (key == null || key.isEmpty) throw Exception('API Key not found for $providerName');
    return key;
  }

  @override
  Future<InterviewEvaluationResult> evaluateInterviewState({
    required CareerDNA currentDna,
    required List<Map<String, String>> chatHistory,
  }) async {
    final config = await _configRepo.getConfig();
    if (config == null) throw Exception('AI Configuration not found');
    final apiKey = await _getApiKey(config.provider.name);

    final response = await _client.generateText(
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
  }

  @override
  Future<RoadmapDraft> generateRoadmapSkeleton(CareerDNA dna) async {
    final config = await _configRepo.getConfig();
    if (config == null) throw Exception('AI Configuration not found');
    final apiKey = await _getApiKey(config.provider.name);

    final response = await _client.generateText(
      config: config,
      apiKey: apiKey,
      systemPrompt: roadmapSystemPrompt,
      userPrompt: 'Generate a roadmap for Career DNA: ${jsonEncode({
        'targetRole': dna.targetRole,
        'currentProficiency': dna.currentProficiency,
        'backgroundSkills': dna.backgroundSkills,
      })}',
    );

    final data = _decodeObject(response);
    return RoadmapDraft(
      title: _requiredString(data, 'title'),
      summary: _requiredString(data, 'summary'),
      estimatedDuration: _requiredString(data, 'estimatedDuration'),
      stages: _requiredList(data, 'stages').map(_readStageDraft).toList(),
    );
  }

  @override
  Future<RoadmapNode> expandNodeDetail(RoadmapNode node, CareerDNA dna) async {
    final config = await _configRepo.getConfig();
    if (config == null) throw Exception('AI Configuration not found');
    final apiKey = await _getApiKey(config.provider.name);

    final response = await _client.generateText(
      config: config,
      apiKey: apiKey,
      systemPrompt: nodeExpansionSystemPrompt,
      userPrompt: 'Expand Node: ${node.title} for Role: ${dna.targetRole}',
    );

    final json = _decodeObject(response);
    return node.copyWith(
      deepDetail: _requiredString(json, 'deepDetail'),
      tasks: _requiredStrings(json, 'tasks'),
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
      return _asObject(jsonDecode(_stripCodeFence(response)), 'response');
    } on FormatException catch (error) {
      throw AIFailure('AI returned invalid structured data: ${error.message}');
    }
  }

  String _stripCodeFence(String response) {
    return response
        .trim()
        .replaceFirst(RegExp(r'^```(?:json)?\s*', caseSensitive: false), '')
        .replaceFirst(RegExp(r'\s*```$'), '');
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
