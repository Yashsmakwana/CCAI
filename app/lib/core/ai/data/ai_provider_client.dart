import 'package:dio/dio.dart';
import '../../logger/app_logger.dart';
import '../domain/ai_model_config.dart';

class AIProviderClient {
  final Dio dio;

  AIProviderClient(this.dio);

  Future<String> generateText({
    required AIModelConfig config,
    required String apiKey,
    required String systemPrompt,
    required String userPrompt,
    List<Map<String, String>> history = const [],
  }) async {
    const maxPromptLength = 50000;
    if (userPrompt.length > maxPromptLength) {
      throw AIFailure(
        'Prompt too long (${userPrompt.length} chars). Max allowed: $maxPromptLength.',
        AIFailureType.validation,
      );
    }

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
          'reasoning': {
            'effort': 'high',
          },
        },
      );

      final data = response.data;
      if (data['choices'] != null && data['choices'].isNotEmpty) {
        final choiceMessage = data['choices'][0]['message'];
        final String content = choiceMessage['content'] ?? '';
        
        dynamic reasoningObj = choiceMessage['reasoning_content'] ?? choiceMessage['reasoning'];
        if (reasoningObj == null && choiceMessage['reasoning_details'] != null) {
          reasoningObj = choiceMessage['reasoning_details'];
        }

        String? reasoning;
        if (reasoningObj is String) {
          reasoning = reasoningObj;
        } else if (reasoningObj is List) {
          reasoning = reasoningObj.map((e) => e.toString()).join('\n');
        } else if (reasoningObj != null) {
          reasoning = reasoningObj.toString();
        }

        if (reasoning != null && reasoning.trim().isNotEmpty) {
          return '<thought>\n${reasoning.trim()}\n</thought>\n$content';
        }
        return content;
      }
      throw AIFailure('Received a malformed response from the AI provider.');
    } on DioException catch (e) {
      final retryAfterHeader = e.response?.headers.value('retry-after');
      Duration? retryAfter;
      if (retryAfterHeader != null) {
        final seconds = int.tryParse(retryAfterHeader);
        if (seconds != null) {
          retryAfter = Duration(seconds: seconds);
        }
      }

      if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
        throw AIFailure('Network timeout connecting to AI provider.', AIFailureType.transient);
      }
      final statusCode = e.response?.statusCode;
      if (statusCode == 401 || statusCode == 403) {
        throw AIFailure('Invalid API Key. Please check your settings.', AIFailureType.nonRetryable);
      } else if (statusCode == 404) {
        throw AIFailure('Model not found. Please verify the Model ID.', AIFailureType.nonRetryable);
      } else if (statusCode == 402 || statusCode == 429) {
        throw AIFailure('Rate limit or quota exceeded. Please try again later.', AIFailureType.transient, retryAfter);
      } else if (statusCode != null && statusCode >= 500) {
        throw AIFailure('AI Provider is currently unavailable.', AIFailureType.transient);
      } else if (e.type == DioExceptionType.connectionError) {
        throw AIFailure('Network connection failed. Please check your internet connection.', AIFailureType.transient);
      }
      throw AIFailure('An unknown AI provider error occurred.', AIFailureType.nonRetryable);
    } catch (e) {
      if (e is AIFailure) rethrow;
      throw AIFailure('An unexpected error occurred during generation.', AIFailureType.nonRetryable);
    }
  }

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
      appLogger.w('AI Connection Test failed', error: e);
      if (e is AIFailure) {
        appLogger.w('AIFailure message: ${e.message}');
      }
      return false;
    }
  }
}
enum AIFailureType { transient, nonRetryable, validation }
class AIFailure implements Exception { final String message; final AIFailureType type; final Duration? retryAfter; AIFailure(this.message, [this.type = AIFailureType.nonRetryable, this.retryAfter]); }
