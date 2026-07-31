import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureCredentialStore {
  final FlutterSecureStorage _storage;

  SecureCredentialStore([FlutterSecureStorage? storage]) 
      : _storage = storage ?? const FlutterSecureStorage();

  String _getKey(String providerName) => 'ai_key_$providerName';

  Future<void> saveApiKey(String providerName, String apiKey) async {
    await _storage.write(key: _getKey(providerName), value: apiKey);
  }

  Future<String?> getApiKey(String providerName) async {
    return await _storage.read(key: _getKey(providerName));
  }

  Future<bool> hasApiKey(String providerName) async {
    final key = await getApiKey(providerName);
    return key != null && key.isNotEmpty;
  }

  Future<void> deleteApiKey(String providerName) async {
    await _storage.delete(key: _getKey(providerName));
  }
}

