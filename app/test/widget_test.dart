import 'package:flutter_test/flutter_test.dart';
import 'package:careercraft/main.dart';
import 'package:careercraft/core/di/injection.dart';
import 'package:careercraft/features/career_path/domain/repositories/storage_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'helpers/fake_storage_repository.dart';

import 'package:careercraft/features/settings/domain/repositories/ai_config_repository.dart';
import 'package:careercraft/core/ai/domain/ai_credential_store.dart';
import 'package:careercraft/core/ai/domain/ai_model_config.dart';
import 'package:careercraft/core/ai/domain/ai_provider_client.dart';

class FakeAIConfigRepository implements AIConfigRepository {
  @override Future<void> saveConfig(AIModelConfig config) async {}
  @override Future<AIModelConfig?> getConfig() async => null;
  @override Future<void> clearConfig() async {}
}

class FakeAICredentialStore implements AICredentialStore {
  @override Future<void> saveApiKey(String providerName, String apiKey) async {}
  @override Future<String?> getApiKey(String providerName) async => null;
  @override Future<bool> hasApiKey(String providerName) async => false;
  @override Future<void> deleteApiKey(String providerName) async {}
}
class FakeAIProviderClient implements AIProviderClient {
  @override Future<String> generateText({required config, required apiKey, required systemPrompt, required userPrompt, history = const []}) async => '';
  @override Future<bool> testConnection({required config, required apiKey}) async => true;
}

void main() {
  setUpAll(() async {
    getIt.reset();
    getIt.allowReassignment = true;
    await setupInjection();
    
    // Override with test fakes
    getIt.registerSingleton<StorageRepository>(FakeStorageRepository());
    getIt.registerSingleton<AIConfigRepository>(FakeAIConfigRepository());
    getIt.registerSingleton<AICredentialStore>(FakeAICredentialStore());
    getIt.registerSingleton<AIProviderClient>(FakeAIProviderClient());
  });

  testWidgets('CareerCraftApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: CareerCraftApp()));
    await tester.pumpAndSettle();

    // Verify we are redirected to Settings (since fake config is null)
    expect(find.text('AI Configuration'), findsOneWidget);
  });
}
