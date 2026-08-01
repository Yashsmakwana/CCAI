import 'package:get_it/get_it.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:careercraft/core/logger/app_logger.dart';
import 'package:careercraft/core/network/dio_client.dart';
import 'package:careercraft/features/career_path/data/local/isar_storage_repository.dart';
import 'package:careercraft/features/career_path/data/local/models/career_dna_isar.dart';
import 'package:careercraft/features/career_path/data/local/models/roadmap_isar.dart';
import 'package:careercraft/features/career_path/data/local/models/chat_history_isar.dart';
import 'package:careercraft/features/chat_history/data/models/chat_session_isar.dart';
import 'package:careercraft/features/chat_history/data/models/path_version_isar.dart';
import 'package:careercraft/features/skill_builder/data/models/skill_session_isar.dart';
import 'package:careercraft/features/skill_builder/data/repositories/skill_isar_storage_repository.dart';
import 'package:careercraft/features/skill_builder/application/generate_skill_roadmap_use_case.dart';
import 'package:careercraft/core/ai/data/ai_provider_client.dart';
import 'package:careercraft/core/ai/data/secure_credential_store.dart';
import 'package:careercraft/features/settings/data/ai_config_repository.dart';
import 'package:careercraft/features/career_path/data/repositories/ai_coach_repository.dart';
import 'package:careercraft/features/career_path/application/generate_roadmap_use_case.dart';
import 'package:careercraft/features/career_path/application/calculate_roadmap_pacing_use_case.dart';
import 'package:careercraft/features/career_path/data/local/models/pacing_preferences_isar.dart';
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
    [
      CareerDnaIsarSchema,
      RoadmapIsarSchema,
      ChatHistoryIsarSchema,
      PacingPreferencesIsarSchema,
      ChatSessionIsarSchema,
      PathVersionIsarSchema,
      SkillSessionIsarSchema,
    ],
    directory: dir.path,
  );
  getIt.registerSingleton<Isar>(isar);

  // Core Dependencies
  getIt.registerLazySingleton<Logger>(() => appLogger);
  getIt.registerLazySingleton<Dio>(() => createDioClient());

  // AI Core
  getIt.registerLazySingleton<SecureCredentialStore>(() => SecureCredentialStore());
  getIt.registerLazySingleton<AIProviderClient>(() => AIProviderClient(getIt()));

  // Research Tools
  getIt.registerLazySingleton<TavilySearchProvider>(() => TavilySearchProvider(getIt(), getIt()));
  getIt.registerLazySingleton<EvidenceCurator>(() => EvidenceCurator());

  // Repositories
  getIt.registerLazySingleton<IsarStorageRepository>(() => IsarStorageRepository(getIt()));
  getIt.registerLazySingleton<AIConfigRepository>(() => AIConfigRepository());
  getIt.registerLazySingleton<AICoachRepository>(() => AICoachRepository(getIt(), getIt(), getIt(), getIt(), getIt()));
  getIt.registerLazySingleton<GenerateRoadmapUseCase>(() => GenerateRoadmapUseCase(getIt(), getIt()));
  getIt.registerLazySingleton<CalculateRoadmapPacingUseCase>(() => CalculateRoadmapPacingUseCase(getIt()));

  // Skill Builder
  getIt.registerLazySingleton<SkillIsarStorageRepository>(() => SkillIsarStorageRepository(getIt()));
  getIt.registerLazySingleton<GenerateSkillRoadmapUseCase>(
    () => GenerateSkillRoadmapUseCase(getIt(), getIt(), getIt(), getIt(), getIt()),
  );
}

// Riverpod DI Providers wrapping GetIt locator
final storageRepositoryProvider = Provider<IsarStorageRepository>((ref) => getIt<IsarStorageRepository>());
final aiCoachRepositoryProvider = Provider<AICoachRepository>((ref) => getIt<AICoachRepository>());
final aiConfigRepositoryProvider = Provider<AIConfigRepository>((ref) => getIt<AIConfigRepository>());
final aiCredentialStoreProvider = Provider<SecureCredentialStore>((ref) => getIt<SecureCredentialStore>());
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
