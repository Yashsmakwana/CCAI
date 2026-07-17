import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/ai_credential_store.dart';
import '../domain/ai_provider_client.dart';
import '../domain/ai_model_config.dart';
import '../../../features/settings/domain/repositories/ai_config_repository.dart';
import '../../di/injection.dart';

class CredentialSaver {
  final AIConfigRepository _configRepo;
  final AICredentialStore _credStore;
  final AIProviderClient _client;

  CredentialSaver(this._configRepo, this._credStore, this._client);

  Future<bool> testAndSave({
    required AIModelConfig config,
    required String apiKey,
    String? tavilyApiKey,
  }) async {
    final success = await _client.testConnection(config: config, apiKey: apiKey);
    if (!success) return false;

    await _configRepo.saveConfig(config);
    await _credStore.saveApiKey(config.provider.name, apiKey);
    if (tavilyApiKey != null && tavilyApiKey.isNotEmpty) {
      await _credStore.saveApiKey('tavily', tavilyApiKey);
    }
    return true;
  }
}

final credentialSaverProvider = Provider<CredentialSaver>((ref) {
  return CredentialSaver(
    ref.watch(aiConfigRepositoryProvider),
    ref.watch(aiCredentialStoreProvider),
    ref.watch(aiProviderClientProvider),
  );
});
