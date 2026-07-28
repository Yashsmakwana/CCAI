import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/settings/presentation/ai_settings_screen.dart';
import '../../features/career_path/presentation/interview_screen.dart';
import '../../features/career_path/presentation/career_path_screen.dart';
import '../../features/career_path/presentation/node_details_screen.dart';
import '../../features/career_path/presentation/onboarding_screen.dart';
import '../../features/career_path/domain/repositories/storage_repository.dart';
import '../../features/job_hunter/presentation/screens/job_hunter_hub_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/chat_history/presentation/screens/version_archive_screen.dart';
import '../di/injection.dart';

final hasRoadmapProvider = FutureProvider<bool>((ref) async {
  final roadmap = await getIt<StorageRepository>().getRoadmap();
  return roadmap != null;
});

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) async {
      final loc = state.matchedLocation;
      final isSettings = loc == '/settings';
      final isOnboarding = loc == '/onboarding';

      try {
        final hasConfig = await ref.read(aiConfigStateProvider.future);
        if (!hasConfig && !isSettings && !isOnboarding) {
          return '/onboarding';
        }
        if (hasConfig && isOnboarding) {
          return '/';
        }
      } catch (_) {
        if (!isSettings && !isOnboarding) return '/onboarding';
      }
      return null;
    },
    routes: [
      // Home Hub — main landing page
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),

      // Onboarding
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Settings
      GoRoute(
        path: '/settings',
        builder: (context, state) => const AiSettingsScreen(),
      ),

      // Career Path Generator flow
      GoRoute(
        path: '/career-path',
        builder: (context, state) => const InterviewScreen(),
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
          // Per-path version archive
          GoRoute(
            path: 'archive/:sessionId',
            builder: (context, state) {
              final sessionId = state.pathParameters['sessionId']!;
              return VersionArchiveScreen(sessionId: sessionId);
            },
          ),
        ],
      ),

      // Job Hunter
      GoRoute(
        path: '/job-hunter',
        builder: (context, state) => const JobHunterHubScreen(),
      ),

      // Deep Research (placeholder for now)
      GoRoute(
        path: '/deep-research',
        builder: (context, state) => const _DeepResearchPlaceholder(),
      ),

      // Global Archive
      GoRoute(
        path: '/archive',
        builder: (context, state) => const VersionArchiveScreen(),
      ),
    ],
  );
});

/// Temporary placeholder for the Deep Research feature screen.
class _DeepResearchPlaceholder extends StatelessWidget {
  const _DeepResearchPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Deep Research Agent')),
      body: const Center(
        child: Text('Deep Research Agent — coming soon.'),
      ),
    );
  }
}
