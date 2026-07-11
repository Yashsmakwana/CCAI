import 'package:dio/dio.dart';
import '../domain/ai_model_config.dart';
import '../domain/ai_provider_client.dart';

class OpenRouterProviderClient implements AIProviderClient {
  final Dio dio;

  OpenRouterProviderClient(this.dio);

  @override
  Future<String> generateText({
    required AIModelConfig config,
    required String apiKey,
    required String systemPrompt,
    required String userPrompt,
    List<Map<String, String>> history = const [],
  }) async {
    final messages = [
      {'role': 'system', 'content': systemPrompt},
      ...history,
      {'role': 'user', 'content': userPrompt},
    ];

    try {
      final response = await dio.post(
        'https://openrouter.ai/api/v1/chat/completions',
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'HTTP-Referer': 'https://careercraft.ai',
            'X-Title': 'CareerCraft MVP',
          },
        ),
        data: {
          'model': config.modelId,
          'messages': messages,
          if (config.generationConfig.temperature != null) 'temperature': config.generationConfig.temperature,
          if (config.generationConfig.maxTokens != null) 'max_tokens': config.generationConfig.maxTokens,
          if (config.generationConfig.topP != null) 'top_p': config.generationConfig.topP,
        },
      );

      final data = response.data;
      if (data['choices'] != null && data['choices'].isNotEmpty) {
        return data['choices'][0]['message']['content'] ?? '';
      }
      throw Exception('Invalid response format from OpenRouter');
    } on DioException catch (e) {
      throw Exception('Failed to generate text: ${e.message}');
    }
  }

  @override
  Future<bool> testConnection({
    required AIModelConfig config,
    required String apiKey,
  }) async {
    try {
      final result = await generateText(
        config: config,
        apiKey: apiKey,
        systemPrompt: 'Respond with exactly one word: OK',
        userPrompt: 'Test',
      );
      return result.trim().toUpperCase().contains('OK');
    } catch (e) {
      return false;
    }
  }
}
