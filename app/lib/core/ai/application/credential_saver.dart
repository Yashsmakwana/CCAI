import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/secure_credential_store.dart';
import '../data/ai_provider_client.dart';
import '../domain/ai_model_config.dart';
import '../../../features/settings/data/ai_config_repository.dart';
import '../../di/injection.dart';

class CredentialSaver {
  final AIConfigRepository _configRepo;
  final SecureCredentialStore _credStore;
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
    if (tavilyApiKey != null && tavilyApiKey.trim().isNotEmpty) {
      await _credStore.saveApiKey('tavily', tavilyApiKey.trim());
    } else {
      await _credStore.deleteApiKey('tavily');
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
