import 'dart:convert';
import 'package:careercraft/core/ai/data/ai_provider_client.dart';
import 'package:careercraft/core/ai/data/secure_credential_store.dart';
import 'package:careercraft/core/logger/app_logger.dart';
import 'package:careercraft/features/settings/data/ai_config_repository.dart';
import 'package:careercraft/features/career_path/data/repositories/tavily_search_provider.dart';
import '../domain/entities/skill_node.dart';
import '../domain/entities/skill_roadmap.dart';
import '../domain/entities/skill_session.dart';
import '../domain/utils/dag_utils.dart';
import '../data/repositories/skill_isar_storage_repository.dart';

/// Orchestrates the generation of a [SkillRoadmap] DAG from a [SkillSession] configuration.
///
/// Steps:
/// 1. Resolves AI config + API key.
/// 2. Optionally fetches Tavily Web Search results for each skill node area.
/// 3. Calls [AIProviderClient.generateText] with a structured JSON DAG prompt.
/// 4. Parses, validates, and constructs immutable [SkillRoadmap] entity.
/// 5. Persists the updated [SkillSession] to Isar.
class GenerateSkillRoadmapUseCase {
  final AIProviderClient _client;
  final AIConfigRepository _configRepo;
  final SecureCredentialStore _credStore;
  final TavilySearchProvider _searchProvider;
  final SkillIsarStorageRepository _storageRepo;

  GenerateSkillRoadmapUseCase(
    this._client,
    this._configRepo,
    this._credStore,
    this._searchProvider,
    this._storageRepo,
  );

  Future<SkillSession> execute(SkillSession session) async {
    final config = await _configRepo.getConfig();
    if (config == null) throw StateError('AI Configuration not found.');

    final apiKey = await _credStore.getApiKey(config.provider.name);
    if (apiKey == null || apiKey.isEmpty) {
      throw StateError('API Key not found for ${config.provider.name}.');
    }

    // Fetch Tavily context if web search is enabled
    String webContext = '';
    if (session.webSearchEnabled) {
      try {
        final results = await _searchProvider.search(
          '${session.targetRole} ${session.targetSkill} learning roadmap 2024',
          limit: 3,
        );
        if (results.isNotEmpty) {
          webContext = results
              .map((r) => '- ${r['title']}: ${r['content']}')
              .join('\n');
        }
      } catch (e) {
        appLogger.w('Tavily search failed for skill generation, continuing offline', error: e);
      }
    }

    final systemPrompt = _buildSystemPrompt();
    final userPrompt = _buildUserPrompt(session, webContext);

    final rawResponse = await _client.generateText(
      config: config,
      apiKey: apiKey,
      systemPrompt: systemPrompt,
      userPrompt: userPrompt,
    );

    final roadmap = _parseRoadmap(rawResponse, session);
    final updatedSession = session.copyWith(roadmap: roadmap, updatedAt: DateTime.now());
    await _storageRepo.saveSession(updatedSession);
    return updatedSession;
  }

  String get targetSkill => '';

  String _buildSystemPrompt() {
    return '''
You are a senior engineering learning architect. Your task is to generate a structured, DAG-based skill learning roadmap as a single valid JSON object. No markdown, no explanation — only pure JSON.

The JSON must match this exact schema:
{
  "id": "<unique_roadmap_id>",
  "targetSkill": "<main skill name>",
  "targetRole": "<target career role>",
  "nodes": {
    "<node_id>": {
      "id": "<node_id>",
      "title": "<concise skill title>",
      "description": "<2-3 sentence description>",
      "estimatedHours": <integer>,
      "prerequisiteIds": ["<node_id>", ...],
      "keyTopics": ["<topic>", ...],
      "resources": [
        {
          "id": "<resource_id>",
          "title": "<resource title>",
          "url": "<url>",
          "snippet": "<brief description>",
          "type": "documentation|tutorial|video|github|article",
          "isRealtimeWebResult": false
        }
      ],
      "quizQuestions": [
        {
          "id": "<quiz_id>",
          "question": "<question text>",
          "options": ["<A>", "<B>", "<C>", "<D>"],
          "correctAnswerIndex": <0-3>,
          "explanation": "<why correct answer is right>"
        }
      ]
    }
  }
}

RULES:
- The nodes map must have 5 to 12 nodes.
- prerequisiteIds must only reference other node IDs in the same graph.
- The graph must be acyclic (no cycles).
- Root nodes (no prerequisites) must exist.
- Every node must have 1-3 quiz questions and 1-3 resources.
- estimatedHours must be between 2 and 40.
- Return ONLY valid JSON. No markdown code fences.
''';
  }

  String _buildUserPrompt(SkillSession session, String webContext) {
    final buf = StringBuffer();
    buf.writeln('Generate a DAG skill roadmap for:');
    buf.writeln('- Target skill: ${session.title}');
    buf.writeln('- Target career role: ${session.targetRole}');
    buf.writeln('- Experience level: ${session.experienceLevel}');
    buf.writeln('- Weekly learning budget: ${session.weeklyHourBudget} hours/week');
    if (webContext.isNotEmpty) {
      buf.writeln('\nReal-time web context (use for grounded resource links):');
      buf.writeln(webContext);
    }
    return buf.toString();
  }

  SkillRoadmap _parseRoadmap(String rawResponse, SkillSession session) {
    // Strip any accidental markdown fences or <thought> blocks
    var cleaned = rawResponse;
    final thoughtEnd = cleaned.lastIndexOf('</thought>');
    if (thoughtEnd >= 0) {
      cleaned = cleaned.substring(thoughtEnd + 10).trim();
    }
    cleaned = cleaned
        .replaceAll(RegExp(r'```json\s*', caseSensitive: false), '')
        .replaceAll(RegExp(r'```\s*'), '')
        .trim();

    final Map<String, dynamic> data;
    try {
      data = json.decode(cleaned) as Map<String, dynamic>;
    } catch (e) {
      throw FormatException('AI returned invalid JSON for skill roadmap: $e');
    }

    final rawNodes = data['nodes'] as Map<String, dynamic>?;
    if (rawNodes == null || rawNodes.isEmpty) {
      throw FormatException('Skill roadmap JSON contains no nodes.');
    }

    final Map<String, SkillNode> nodes = {};
    for (final entry in rawNodes.entries) {
      final nodeMap = entry.value as Map<String, dynamic>;
      nodes[entry.key] = SkillNode.fromMap(nodeMap);
    }

    if (nodes.length < 5 || nodes.length > 12) {
      throw FormatException('Roadmap must have 5-12 nodes, got ${nodes.length}.');
    }

    if (DagUtils.hasCycle(nodes)) {
      throw FormatException('Generated roadmap contains a cycle — invalid DAG.');
    }

    final roadmapId = 'skill-${session.id}-${DateTime.now().microsecondsSinceEpoch}';
    return SkillRoadmap(
      id: roadmapId,
      sessionId: session.id,
      targetSkill: (data['targetSkill'] as String?) ?? session.title,
      targetRole: (data['targetRole'] as String?) ?? session.targetRole,
      nodes: nodes,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }
}

extension on SkillSession {
  String get targetSkill => title;
}
