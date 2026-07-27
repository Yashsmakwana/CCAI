import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../domain/ai_credential_store.dart';

/// @repograph
/// version: 1
/// node: SecureCredentialStore
/// type: repository
/// implements:
///   - AICredentialStore
/// owns:
///   - AICredentialStore
/// @end
class SecureCredentialStore implements AICredentialStore {
  final FlutterSecureStorage _storage;

  SecureCredentialStore([FlutterSecureStorage? storage]) 
      : _storage = storage ?? const FlutterSecureStorage();

  String _getKey(String providerName) => 'ai_key_$providerName';

  @override
  Future<void> saveApiKey(String providerName, String apiKey) async {
    await _storage.write(key: _getKey(providerName), value: apiKey);
  }

  @override
  Future<String?> getApiKey(String providerName) async {
    return await _storage.read(key: _getKey(providerName));
  }

  @override
  Future<bool> hasApiKey(String providerName) async {
    final key = await getApiKey(providerName);
    return key != null && key.isNotEmpty;
  }

  @override
  Future<void> deleteApiKey(String providerName) async {
    await _storage.delete(key: _getKey(providerName));
  }
}
