import 'package:get_it/get_it.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:careercraft/core/logger/app_logger.dart';
import 'package:careercraft/core/network/dio_client.dart';
import 'package:careercraft/features/career_path/domain/repositories/storage_repository.dart';
import 'package:careercraft/features/career_path/data/local/isar_storage_repository.dart';
import 'package:careercraft/features/career_path/data/local/models/career_dna_isar.dart';
import 'package:careercraft/features/career_path/data/local/models/roadmap_isar.dart';
import 'package:careercraft/features/career_path/data/local/models/chat_history_isar.dart';
import 'package:careercraft/core/ai/domain/ai_credential_store.dart';
import 'package:careercraft/core/ai/domain/ai_provider_client.dart';
import 'package:careercraft/core/ai/data/openrouter_provider_client.dart';
import 'package:careercraft/core/ai/data/secure_credential_store.dart';
import 'package:careercraft/features/settings/domain/repositories/ai_config_repository.dart';
import 'package:careercraft/features/settings/data/local_ai_config_repository.dart';
import 'package:careercraft/features/career_path/domain/repositories/ai_coach_repository.dart';
import 'package:careercraft/features/career_path/data/repositories/default_ai_coach_repository.dart';
import 'package:careercraft/features/career_path/application/generate_roadmap_use_case.dart';
import 'package:careercraft/features/career_path/application/calculate_roadmap_pacing_use_case.dart';
import 'package:careercraft/features/career_path/data/local/models/pacing_preferences_isar.dart';
import 'package:careercraft/features/career_path/domain/repositories/search_provider.dart';
import 'package:careercraft/features/career_path/data/repositories/tavily_search_provider.dart';
import 'package:careercraft/features/career_path/domain/services/evidence_curator.dart';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

final getIt = GetIt.instance;

Future<void> setupInjection() async {
  final dir = await getApplicationDocumentsDirectory();
  final isar = await Isar.open(
    [CareerDnaIsarSchema, RoadmapIsarSchema, ChatHistoryIsarSchema, PacingPreferencesIsarSchema],
    directory: dir.path,
  );
  getIt.registerSingleton<Isar>(isar);

  // Core Dependencies
  getIt.registerLazySingleton<Logger>(() => appLogger);
  getIt.registerLazySingleton<Dio>(() => createDioClient());
  
  // AI Core
  getIt.registerLazySingleton<AICredentialStore>(() => SecureCredentialStore());
  getIt.registerLazySingleton<AIProviderClient>(() => OpenRouterProviderClient(getIt()));
  
  // Research Tools
  getIt.registerLazySingleton<SearchProvider>(() => TavilySearchProvider(getIt(), getIt()));
  getIt.registerLazySingleton<EvidenceCurator>(() => EvidenceCurator());
  
  // Repositories
  getIt.registerLazySingleton<StorageRepository>(() => IsarStorageRepository(getIt()));
  getIt.registerLazySingleton<AIConfigRepository>(() => LocalAIConfigRepository());
  getIt.registerLazySingleton<AICoachRepository>(() => DefaultAICoachRepository(getIt(), getIt(), getIt(), getIt(), getIt()));
  getIt.registerLazySingleton<GenerateRoadmapUseCase>(() => GenerateRoadmapUseCase(getIt(), getIt()));
  getIt.registerLazySingleton<CalculateRoadmapPacingUseCase>(() => CalculateRoadmapPacingUseCase(getIt()));
}

// Riverpod DI Providers wrapping GetIt locator
final storageRepositoryProvider = Provider<StorageRepository>((ref) => getIt<StorageRepository>());
final aiCoachRepositoryProvider = Provider<AICoachRepository>((ref) => getIt<AICoachRepository>());
final aiConfigRepositoryProvider = Provider<AIConfigRepository>((ref) => getIt<AIConfigRepository>());
final aiCredentialStoreProvider = Provider<AICredentialStore>((ref) => getIt<AICredentialStore>());
final aiProviderClientProvider = Provider<AIProviderClient>((ref) => getIt<AIProviderClient>());
final calculateRoadmapPacingUseCaseProvider = Provider<CalculateRoadmapPacingUseCase>((ref) => getIt<CalculateRoadmapPacingUseCase>());
final generateRoadmapUseCaseProvider = Provider<GenerateRoadmapUseCase>((ref) => getIt<GenerateRoadmapUseCase>());

final aiConfigStateProvider = FutureProvider<bool>((ref) async {
  final repo = ref.watch(aiConfigRepositoryProvider);
  final cred = ref.watch(aiCredentialStoreProvider);
  
  final config = await repo.getConfig();
  if (config == null) return false;
  
  return await cred.hasApiKey(config.provider.name);
});

