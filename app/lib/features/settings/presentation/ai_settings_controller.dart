import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/ai/domain/ai_credential_store.dart';
import '../../../core/ai/domain/ai_model_config.dart';
import '../../../core/ai/domain/ai_provider.dart';
import '../../../core/ai/domain/ai_provider_client.dart';
import '../../../core/di/injection.dart';
import '../domain/repositories/ai_config_repository.dart';

class AISettingsState {
  final AIProvider provider;
  final String modelId;
  final bool isLoading;
  final String? error;
  final bool connectionSuccess;

  AISettingsState({
    required this.provider,
    required this.modelId,
    this.isLoading = false,
    this.error,
    this.connectionSuccess = false,
  });

  AISettingsState copyWith({
    AIProvider? provider,
    String? modelId,
    bool? isLoading,
    String? error,
    bool? connectionSuccess,
  }) {
    return AISettingsState(
      provider: provider ?? this.provider,
      modelId: modelId ?? this.modelId,
      isLoading: isLoading ?? this.isLoading,
      error: error, // overwrite with null by default if not specified
      connectionSuccess: connectionSuccess ?? this.connectionSuccess,
    );
  }
}

class AISettingsController extends StateNotifier<AISettingsState> {
  final AIConfigRepository _configRepo;
  final AICredentialStore _credStore;
  final AIProviderClient _client;

  AISettingsController(this._configRepo, this._credStore, this._client)
      : super(AISettingsState(provider: AIProvider.openRouter, modelId: 'meta-llama/llama-3-8b-instruct')) {
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    final config = await _configRepo.getConfig();
    if (config != null) {
      state = state.copyWith(provider: config.provider, modelId: config.modelId);
    }
  }

  void updateProvider(AIProvider provider) {
    state = state.copyWith(provider: provider);
  }

  void updateModelId(String modelId) {
    state = state.copyWith(modelId: modelId);
  }

  Future<bool> testAndSave(String apiKey) async {
    if (state.isLoading) return false;
    if (apiKey.isEmpty) {
      state = state.copyWith(error: 'API Key is required');
      return false;
    }
    
    state = state.copyWith(isLoading: true, error: null, connectionSuccess: false);

    final config = AIModelConfig(
      provider: state.provider,
      modelId: state.modelId,
    );

    try {
      final success = await _client.testConnection(config: config, apiKey: apiKey);
      if (!success) {
        state = state.copyWith(isLoading: false, error: 'Connection failed. Check API key and model ID.');
        return false;
      }

      await _configRepo.saveConfig(config);
      await _credStore.saveApiKey(state.provider.name, apiKey);
      state = state.copyWith(isLoading: false, connectionSuccess: true);
      return true;
    } catch (error) {
      state = state.copyWith(isLoading: false, error: error.toString());
      return false;
    }
  }
}

// Global provider for configuration state (used by guard)
final aiConfigStateProvider = FutureProvider<bool>((ref) async {
  final repo = getIt<AIConfigRepository>();
  final cred = getIt<AICredentialStore>();
  
  final config = await repo.getConfig();
  if (config == null) return false;
  
  return await cred.hasApiKey(config.provider.name);
});

final aiSettingsControllerProvider = StateNotifierProvider.autoDispose<AISettingsController, AISettingsState>((ref) {
  return AISettingsController(
    getIt<AIConfigRepository>(),
    getIt<AICredentialStore>(),
    getIt<AIProviderClient>(),
  );
});
