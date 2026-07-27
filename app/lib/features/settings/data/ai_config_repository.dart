import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/ai/domain/ai_model_config.dart';
import '../../../core/ai/domain/ai_provider.dart';
import '../../../core/ai/domain/generation_config.dart';

/// @repograph
/// version: 1
/// node: AIConfigRepository
/// type: repository
/// @end
class AIConfigRepository {
  static const _keyProvider = 'ai_config_provider';
  static const _keyModelId = 'ai_config_model_id';
  
    Future<void> saveConfig(AIModelConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyProvider, config.provider.name);
    await prefs.setString(_keyModelId, config.modelId);
  }

    Future<AIModelConfig?> getConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final providerName = prefs.getString(_keyProvider);
    final modelId = prefs.getString(_keyModelId);

    if (providerName == null || modelId == null) {
      return null;
    }

    final provider = AIProvider.values.firstWhere(
      (e) => e.name == providerName,
      orElse: () => AIProvider.openRouter,
    );

    return AIModelConfig(
      provider: provider,
      modelId: modelId,
      generationConfig: const GenerationConfig(), // Default for MVP
    );
  }

    Future<void> clearConfig() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyProvider);
    await prefs.remove(_keyModelId);
  }
}
