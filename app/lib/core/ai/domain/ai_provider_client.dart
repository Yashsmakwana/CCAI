import 'ai_model_config.dart';

class AIFailure implements Exception {
  final String message;
  AIFailure(this.message);

  @override
  String toString() => message;
}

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
