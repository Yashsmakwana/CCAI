import 'dart:convert';
import 'package:careercraft/core/ai/domain/ai_credential_store.dart';
import 'package:careercraft/core/ai/domain/ai_provider_client.dart';
import 'package:careercraft/features/settings/domain/repositories/ai_config_repository.dart';
import '../../domain/entities/career_dna.dart';
import '../../domain/entities/roadmap.dart';
import '../../domain/entities/roadmap_node.dart';
import '../../domain/repositories/ai_coach_repository.dart';
import 'dart:convert';
import '../../domain/entities/interview_evaluation_result.dart';
import '../../domain/services/interview_completion_policy.dart';
import 'package:careercraft/features/career_path/data/ai/prompts/interview_prompt.dart';
import 'package:careercraft/features/career_path/data/ai/prompts/roadmap_prompt.dart';
import 'package:careercraft/features/career_path/data/ai/prompts/node_expansion_prompt.dart';

class DefaultAICoachRepository implements AICoachRepository {
  final AIProviderClient _client;
  final AIConfigRepository _configRepo;
  final AICredentialStore _credStore;
  final InterviewCompletionPolicy _completionPolicy = InterviewCompletionPolicy();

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
    
    final cleanedJson = response.replaceAll('```json', '').replaceAll('```', '');
    final data = jsonDecode(cleanedJson);

    final updatedDna = currentDna.copyWith(
      targetRole: data['updatedCareerDNA']['targetRole'] ?? currentDna.targetRole,
      currentProficiency: data['updatedCareerDNA']['currentProficiency'] ?? currentDna.currentProficiency,
      backgroundSkills: List<String>.from(data['updatedCareerDNA']['backgroundSkills'] ?? []),
    );

    final sufficient = _completionPolicy.isSufficient(updatedDna) && (data['sufficientForRoadmap'] == true);

    return InterviewEvaluationResult(
      assistantResponse: data['assistantResponse'] ?? '',
      updatedCareerDNA: updatedDna,
      identifiedInformationGaps: List<String>.from(data['identifiedInformationGaps'] ?? []),
      nextQuestion: data['nextQuestion'] ?? '',
      sufficientForRoadmap: sufficient,
      completionReason: data['completionReason'] ?? '',
    );
  }

  @override
  Future<Roadmap> generateRoadmapSkeleton(CareerDNA dna) async {
    final config = await _configRepo.getConfig();
    if (config == null) throw Exception('AI Configuration not found');
    final apiKey = await _getApiKey(config.provider.name);

    final response = await _client.generateText(
      config: config,
      apiKey: apiKey,
      systemPrompt: roadmapSystemPrompt,
      userPrompt: 'Generate roadmap for: ${dna.targetRole}, Skills: ${dna.backgroundSkills}',
    );

    final json = jsonDecode(response.replaceAll('```json', '').replaceAll('```', ''));
    return Roadmap(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      generatedForRole: json['generatedForRole'],
      nodes: (json['nodes'] as List).map((n) => RoadmapNode(
        id: n['id'],
        title: n['title'],
        summary: n['summary'],
      )).toList(),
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

    final json = jsonDecode(response.replaceAll('```json', '').replaceAll('```', ''));
    return node.copyWith(
      deepDetail: json['deepDetail'],
      tasks: List<String>.from(json['tasks']),
    );
  }
}
