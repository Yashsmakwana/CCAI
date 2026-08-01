import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/settings/presentation/ai_settings_screen.dart';
import '../../features/career_path/presentation/interview_screen.dart';
import '../../features/career_path/presentation/career_path_screen.dart';
import '../../features/career_path/presentation/node_details_screen.dart';
import '../../features/career_path/presentation/onboarding_screen.dart';
import '../../features/career_path/data/local/isar_storage_repository.dart';
import '../../features/job_hunter/presentation/screens/job_hunter_hub_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/deep_research/presentation/screens/deep_research_screen.dart';
import '../../features/chat_history/presentation/screens/version_archive_screen.dart';
import '../../features/skill_builder/presentation/screens/skill_builder_screen.dart';
import '../../features/skill_builder/presentation/screens/skill_wizard_screen.dart';
import '../di/injection.dart';

final hasRoadmapProvider = FutureProvider<bool>((ref) async {
  final roadmap = await getIt<IsarStorageRepository>().getRoadmap();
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
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => _fadePage(const HomeScreen(), state),
      ),

      // Onboarding
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) => _fadePage(const OnboardingScreen(), state),
      ),

      // Settings
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) => _fadePage(const AiSettingsScreen(), state),
      ),

      // Career Path Generator flow
      GoRoute(
        path: '/career-path',
        pageBuilder: (context, state) => _fadePage(const InterviewScreen(), state),
      ),
      GoRoute(
        path: '/path',
        pageBuilder: (context, state) => _fadePage(const CareerPathScreen(), state),
        routes: [
          GoRoute(
            path: 'node/:nodeId',
            pageBuilder: (context, state) {
              final nodeId = state.pathParameters['nodeId']!;
              return _fadePage(NodeDetailsScreen(nodeId: nodeId), state);
            },
          ),
          // Per-path version archive
          GoRoute(
            path: 'archive/:sessionId',
            pageBuilder: (context, state) {
              final sessionId = state.pathParameters['sessionId']!;
              return _fadePage(VersionArchiveScreen(sessionId: sessionId), state);
            },
          ),
        ],
      ),

      // Job Hunter
      GoRoute(
        path: '/job-hunter',
        pageBuilder: (context, state) => _fadePage(const JobHunterHubScreen(), state),
      ),

      // Deep Research Agent
      GoRoute(
        path: '/deep-research',
        pageBuilder: (context, state) => _fadePage(const DeepResearchScreen(), state),
      ),

      // Skill Builder Agent
      GoRoute(
        path: '/skill-builder',
        pageBuilder: (context, state) => _fadePage(const SkillBuilderScreen(), state),
        routes: [
          GoRoute(
            path: 'new',
            pageBuilder: (context, state) {
              final inheritedRole = state.uri.queryParameters['role'];
              return _fadePage(SkillWizardScreen(inheritedRole: inheritedRole), state);
            },
          ),
        ],
      ),

      // Global Archive
      GoRoute(
        path: '/archive',
        pageBuilder: (context, state) => _fadePage(const VersionArchiveScreen(), state),
      ),
    ],
  );
});

/// Returns a [CustomTransitionPage] with a smooth fade transition.
CustomTransitionPage<void> _fadePage(Widget child, GoRouterState state) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}
