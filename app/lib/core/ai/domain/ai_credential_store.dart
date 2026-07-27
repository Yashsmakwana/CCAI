/// @repograph
/// version: 1
/// node: AICredentialStore
/// type: interface
/// tags:
///   - core
///   - security
/// @end
abstract class AICredentialStore {
  /// Securely saves the API key for a specific provider
  Future<void> saveApiKey(String providerName, String apiKey);

  /// Retrieves the securely stored API key
  Future<String?> getApiKey(String providerName);

  /// Checks if an API key exists without returning it
  Future<bool> hasApiKey(String providerName);

  /// Deletes the API key
  Future<void> deleteApiKey(String providerName);
}
