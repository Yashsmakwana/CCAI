import 'package:careercraft/core/ai/domain/ai_model_config.dart';

/// @repograph
/// version: 1
/// node: AIConfigRepository
/// type: interface
/// tags:
///   - settings
///   - repository
/// @end
abstract class AIConfigRepository {
  Future<void> saveConfig(AIModelConfig config);
  Future<AIModelConfig?> getConfig();
  Future<void> clearConfig();
}
