import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/settings/presentation/ai_settings_screen.dart';
import '../../features/career_path/presentation/interview_screen.dart';
import '../../features/career_path/presentation/career_path_screen.dart';
import '../../features/career_path/presentation/node_details_screen.dart';
import '../../features/career_path/presentation/onboarding_screen.dart';
import '../../features/career_path/domain/repositories/storage_repository.dart';
import '../../features/job_hunter/presentation/screens/job_hunter_hub_screen.dart';
import '../di/injection.dart';

final hasRoadmapProvider = FutureProvider<bool>((ref) async {
  final roadmap = await getIt<StorageRepository>().getRoadmap();
  return roadmap != null;
});

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) async {
      final isSettings = state.matchedLocation == '/settings';
      final isOnboarding = state.matchedLocation == '/onboarding';
      final isJobHunter = state.matchedLocation == '/job-hunter';

      try {
        final hasConfig = await ref.read(aiConfigStateProvider.future);
        if (!hasConfig && !isSettings && !isOnboarding && !isJobHunter) {
          return '/onboarding';
        }
        if (hasConfig && isOnboarding) {
          return '/';
        }
        if (hasConfig) {
          final hasRoadmap = await ref.read(hasRoadmapProvider.future);
          if (hasRoadmap && state.matchedLocation == '/') {
            return '/path';
          }
        }
      } catch (_) {
        if (!isSettings && !isOnboarding && !isJobHunter) return '/onboarding';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const InterviewScreen()),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const AiSettingsScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/job-hunter',
        builder: (context, state) => const JobHunterHubScreen(),
      ),
      GoRoute(
        path: '/path',
        builder: (context, state) => const CareerPathScreen(),
        routes: [
          GoRoute(
            path: 'node/:nodeId',
            builder: (context, state) {
              final nodeId = state.pathParameters['nodeId']!;
              return NodeDetailsScreen(nodeId: nodeId);
            },
          ),
        ],
      ),
    ],
  );
});
