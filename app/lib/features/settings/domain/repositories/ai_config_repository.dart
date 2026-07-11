import 'package:careercraft/core/ai/domain/ai_model_config.dart';

abstract class AIConfigRepository {
  Future<void> saveConfig(AIModelConfig config);
  Future<AIModelConfig?> getConfig();
  Future<void> clearConfig();
}
