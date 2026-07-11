import 'ai_provider.dart';
import 'generation_config.dart';

class AIModelConfig {
  final AIProvider provider;
  final String modelId;
  final GenerationConfig generationConfig;

  const AIModelConfig({
    required this.provider,
    required this.modelId,
    this.generationConfig = const GenerationConfig(),
  });
}
