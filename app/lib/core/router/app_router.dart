import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/settings/presentation/ai_settings_controller.dart';
import '../../features/settings/presentation/ai_settings_screen.dart';
import '../../features/career_path/presentation/interview_screen.dart';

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
        if (hasConfig && isSettings) {
          return '/';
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
    ],
  );
});
