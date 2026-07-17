import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/ai/domain/ai_credential_store.dart';
import '../../../core/ai/domain/ai_model_config.dart';
import '../../../core/ai/domain/ai_provider.dart';
import '../../../core/di/injection.dart';
import '../domain/repositories/ai_config_repository.dart';
import '../../../core/ai/application/credential_saver.dart';

class AISettingsState {
  final AIProvider provider;
  final String modelId;
  final bool isLoading;
  final String? error;
  final bool connectionSuccess;
  final String apiKey;
  final String tavilyApiKey;

  AISettingsState({
    required this.provider,
    required this.modelId,
    this.isLoading = false,
    this.error,
    this.connectionSuccess = false,
    this.apiKey = '',
    this.tavilyApiKey = '',
  });

  AISettingsState copyWith({
    AIProvider? provider,
    String? modelId,
    bool? isLoading,
    String? error,
    bool? connectionSuccess,
    String? apiKey,
    String? tavilyApiKey,
  }) {
    return AISettingsState(
      provider: provider ?? this.provider,
      modelId: modelId ?? this.modelId,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      connectionSuccess: connectionSuccess ?? this.connectionSuccess,
      apiKey: apiKey ?? this.apiKey,
      tavilyApiKey: tavilyApiKey ?? this.tavilyApiKey,
    );
  }
}

class AISettingsController extends StateNotifier<AISettingsState> {
  final AIConfigRepository _configRepo;
  final AICredentialStore _credStore;
  final CredentialSaver _credentialSaver;

  AISettingsController(this._configRepo, this._credStore, this._credentialSaver)
      : super(AISettingsState(provider: AIProvider.openRouter, modelId: 'meta-llama/llama-3-8b-instruct')) {
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    final config = await _configRepo.getConfig();
    final tavilyKey = await _credStore.getApiKey('tavily') ?? '';
    final apiKey = config != null ? (await _credStore.getApiKey(config.provider.name) ?? '') : '';
    
    state = state.copyWith(
      provider: config?.provider ?? AIProvider.openRouter,
      modelId: config?.modelId ?? 'meta-llama/llama-3-8b-instruct',
      apiKey: apiKey,
      tavilyApiKey: tavilyKey,
    );
  }

  void updateProvider(AIProvider provider) {
    state = state.copyWith(provider: provider);
  }

  void updateModelId(String modelId) {
    state = state.copyWith(modelId: modelId);
  }

  Future<bool> testAndSave(String apiKey, {String tavilyApiKey = ''}) async {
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
      final success = await _credentialSaver.testAndSave(
        config: config,
        apiKey: apiKey,
        tavilyApiKey: tavilyApiKey,
      );
      if (!success) {
        state = state.copyWith(isLoading: false, error: 'Connection failed. Check API key and model ID.');
        return false;
      }
      
      state = state.copyWith(
        isLoading: false,
        connectionSuccess: true,
        apiKey: apiKey,
        tavilyApiKey: tavilyApiKey,
      );
      return true;
    } catch (error) {
      state = state.copyWith(isLoading: false, error: error.toString());
      return false;
    }
  }
}

final aiSettingsControllerProvider = StateNotifierProvider.autoDispose<AISettingsController, AISettingsState>((ref) {
  return AISettingsController(
    ref.watch(aiConfigRepositoryProvider),
    ref.watch(aiCredentialStoreProvider),
    ref.watch(credentialSaverProvider),
  );
});
