import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:careercraft/core/di/injection.dart';
import 'package:careercraft/core/env/env_config.dart';
import 'package:careercraft/core/logger/app_logger.dart';
import 'package:careercraft/core/router/app_router.dart';
import 'package:careercraft/core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await EnvConfig.init();
    await setupInjection();
    runApp(const ProviderScope(child: CareerCraftApp()));
  } catch (error, stackTrace) {
    appLogger.e('Application startup failed', error: error, stackTrace: stackTrace);
    runApp(StartupFailureApp(error: error));
  }
}

class CareerCraftApp extends ConsumerWidget {
  const CareerCraftApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    
    return MaterialApp.router(
      title: 'CCAI',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}

class StartupFailureApp extends StatelessWidget {
  final Object error;

  const StartupFailureApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('CareerCraft could not open local storage. Restart the app and try again.\n$error'),
          ),
        ),
      ),
    );
  }
}
