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
      throw AIFailure('Received a malformed response from the AI provider.');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
        throw AIFailure('Network timeout connecting to AI provider.');
      }
      final statusCode = e.response?.statusCode;
      if (statusCode == 401) {
        throw AIFailure('Invalid API Key. Please check your settings.');
      } else if (statusCode == 404) {
        throw AIFailure('Model not found. Please verify the Model ID.');
      } else if (statusCode == 402 || statusCode == 429) {
        throw AIFailure('Rate limit or quota exceeded. Please try again later.');
      } else if (statusCode != null && statusCode >= 500) {
        throw AIFailure('AI Provider is currently unavailable.');
      } else if (e.type == DioExceptionType.connectionError) {
        throw AIFailure('Network connection failed. Please check your internet connection.');
      }
      throw AIFailure('An unknown AI provider error occurred.');
    } catch (e) {
      if (e is AIFailure) rethrow;
      throw AIFailure('An unexpected error occurred during generation.');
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
