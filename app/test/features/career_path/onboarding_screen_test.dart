@Tags(['ui'])
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:careercraft/core/di/injection.dart';
import 'package:careercraft/core/ai/data/secure_credential_store.dart';
import 'package:careercraft/core/ai/data/ai_provider_client.dart';
import 'package:careercraft/core/ai/domain/ai_model_config.dart';
import 'package:careercraft/features/settings/data/ai_config_repository.dart';
import 'package:careercraft/features/career_path/domain/repositories/storage_repository.dart';
import 'package:careercraft/features/career_path/presentation/onboarding_screen.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../helpers/fake_storage_repository.dart';

class FakeAIConfigRepository implements AIConfigRepository {
  AIModelConfig? currentConfig;
  @override Future<void> saveConfig(AIModelConfig config) async { currentConfig = config; }
  @override Future<AIModelConfig?> getConfig() async => currentConfig;
  @override Future<void> clearConfig() async { currentConfig = null; }
}

class FakeAICredentialStore implements SecureCredentialStore {
  final Map<String, String> keys = {};
  @override Future<void> saveApiKey(String providerName, String apiKey) async { keys[providerName] = apiKey; }
  @override Future<String?> getApiKey(String providerName) async => keys[providerName];
  @override Future<bool> hasApiKey(String providerName) async => keys.containsKey(providerName);
  @override Future<void> deleteApiKey(String providerName) async { keys.remove(providerName); }
}

class FakeAIProviderClient implements AIProviderClient {
  @override
  Dio get dio => Dio();
  bool shouldSucceed = true;
  @override
  Future<String> generateText({required config, required apiKey, required systemPrompt, required userPrompt, history = const []}) async => '';
  @override
  Future<bool> testConnection({required config, required apiKey}) async => shouldSucceed;
}

void main() {
  late FakeAIConfigRepository fakeConfigRepo;
  late FakeAICredentialStore fakeCredStore;
  late FakeAIProviderClient fakeClient;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() async {
    await getIt.reset();
    getIt.allowReassignment = true;
    fakeConfigRepo = FakeAIConfigRepository();
    fakeCredStore = FakeAICredentialStore();
    fakeClient = FakeAIProviderClient();

    getIt.registerSingleton<StorageRepository>(FakeStorageRepository());
    getIt.registerSingleton<AIConfigRepository>(fakeConfigRepo);
    getIt.registerSingleton<SecureCredentialStore>(fakeCredStore);
    getIt.registerSingleton<AIProviderClient>(fakeClient);
  });

  testWidgets('OnboardingScreen intro animation completes and goes to Step 1', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: OnboardingScreen(),
        ),
      ),
    );

    // Initial state: Intro splash sequence should be running
    expect(find.byType(BlinkingCursor), findsOneWidget);
    
    // Advance typewriter timers so the intro animation completes naturally
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // After settling, we should be on Step 1
    expect(find.text('STEP 1 OF 3'), findsOneWidget);
    expect(find.text('Select Provider'), findsOneWidget);
    expect(find.text('Next ↵'), findsOneWidget);
  });

  testWidgets('OnboardingScreen navigates through step wizard with validation', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: OnboardingScreen(),
        ),
      ),
    );

    // Advance typewriter timers so the intro animation completes naturally
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Step 1: Click next
    await tester.tap(find.text('Next ↵'));
    await tester.pumpAndSettle();

    // Now on Step 2
    expect(find.text('STEP 2 OF 3'), findsOneWidget);
    expect(find.text('Enter Model Name'), findsOneWidget);

    // Clear model ID and try to advance
    await tester.enterText(find.byType(TextFormField), '');
    await tester.tap(find.text('Next ↵'));
    await tester.pumpAndSettle();

    // Validation should prevent advancing
    expect(find.text('Model ID is required'), findsOneWidget);

    // Fill in model ID and click next
    await tester.enterText(find.byType(TextFormField), 'meta-llama/llama-3');
    await tester.tap(find.text('Next ↵'));
    await tester.pumpAndSettle();

    // Now on Step 3
    expect(find.text('STEP 3 OF 3'), findsOneWidget);
    expect(find.text('Enter your API Key'), findsOneWidget);

    // Verify back navigation works
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 2 OF 3'), findsOneWidget);

    // Go to step 3 again
    await tester.tap(find.text('Next ↵'));
    await tester.pumpAndSettle();

    // Try to finish without API key
    await tester.tap(find.text('Finish & Save ↵'));
    await tester.pumpAndSettle();
    expect(find.text('API Key is required'), findsOneWidget);

    // Fill API key and finish successfully
    await tester.enterText(find.byType(TextFormField), 'test-api-key');
    await tester.tap(find.text('Finish & Save ↵'));
    
    // Settle transition/outro animations
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Verify config is saved
    expect(fakeConfigRepo.currentConfig?.modelId, 'meta-llama/llama-3');
    expect(await fakeCredStore.getApiKey('openRouter'), 'test-api-key');
  });

  testWidgets('OnboardingScreen displays connection error if testConnection fails', (WidgetTester tester) async {
    fakeClient.shouldSucceed = false;

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: OnboardingScreen(),
        ),
      ),
    );

    // Advance typewriter timers so the intro animation completes naturally
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Go to Step 2
    await tester.tap(find.text('Next ↵'));
    await tester.pumpAndSettle();

    // Enter model name at Step 2 to pass validation
    await tester.enterText(find.byType(TextFormField), 'meta-llama/llama-3');
    await tester.tap(find.text('Next ↵'));
    await tester.pumpAndSettle();

    // Enter API key and tap finish
    await tester.enterText(find.byType(TextFormField), 'bad-api-key');
    await tester.tap(find.text('Finish & Save ↵'));
    await tester.pumpAndSettle();

    // Verify connection failed error is shown
    expect(find.text('Connection failed. Check API key and model ID.'), findsOneWidget);
  });
}
