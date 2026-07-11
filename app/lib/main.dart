import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:careercraft/core/di/injection.dart';
import 'package:careercraft/core/env/env_config.dart';
import 'package:careercraft/core/router/app_router.dart';
import 'package:careercraft/core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EnvConfig.init();
  await setupInjection();

  runApp(
    const ProviderScope(
      child: CareerCraftApp(),
    ),
  );
}

class CareerCraftApp extends ConsumerWidget {
  const CareerCraftApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    
    return MaterialApp.router(
      title: 'CareerCraft AI',
      theme: AppTheme.darkTheme,
      routerConfig: router,
    );
  }
}
