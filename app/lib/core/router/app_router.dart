import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/settings/presentation/ai_settings_controller.dart';
import '../../features/settings/presentation/ai_settings_screen.dart';
import '../../features/career_path/presentation/interview_screen.dart';
import '../../features/career_path/presentation/career_path_screen.dart';
import '../../features/career_path/presentation/node_details_screen.dart';
import '../../features/career_path/domain/repositories/storage_repository.dart';
import '../di/injection.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) async {
      final isSettings = state.matchedLocation == '/settings';
      
      try {
        final hasConfig = await ref.read(aiConfigStateProvider.future);
        if (!hasConfig && !isSettings) {
          return '/settings';
        }
        if (hasConfig && state.matchedLocation == '/') {
          final roadmap = await getIt<StorageRepository>().getRoadmap();
          if (roadmap != null) return '/path';
        }
      } catch (_) {
        if (!isSettings) return '/settings';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const InterviewScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const AiSettingsScreen(),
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
