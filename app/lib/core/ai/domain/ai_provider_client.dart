import 'ai_model_config.dart';

enum AIFailureType {
  nonRetryable,
  transient,
  validation,
}

class AIFailure implements Exception {
  final String message;
  final AIFailureType type;
  final Duration? retryAfter;

  AIFailure(this.message, [this.type = AIFailureType.nonRetryable, this.retryAfter]);

  @override
  String toString() => message;
}

/// @repograph
/// version: 1
/// node: AIProviderClient
/// type: interface
/// @end
abstract class AIProviderClient {
  /// Generates text from the provider
  Future<String> generateText({
    required AIModelConfig config,
    required String apiKey,
    required String systemPrompt,
    required String userPrompt,
    List<Map<String, String>> history = const [],
  });

  /// Evaluates connection by calling the provider with a simple prompt
  Future<bool> testConnection({
    required AIModelConfig config,
    required String apiKey,
  });
}
