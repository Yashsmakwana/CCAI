import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/di/injection.dart';
import '../domain/entities/roadmap.dart';
import '../domain/entities/roadmap_node.dart';
import '../domain/repositories/storage_repository.dart';

final roadmapProvider = FutureProvider.autoDispose<Roadmap?>((ref) {
  return getIt<StorageRepository>().getRoadmap();
});

class CareerPathScreen extends ConsumerWidget {
  const CareerPathScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roadmap = ref.watch(roadmapProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Career Path'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: roadmap.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Unable to load your path: $error')),
        data: (value) => value == null
            ? const Center(child: Text('Your personalized path will appear here.'))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(value.title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(value.summary),
                  const SizedBox(height: 8),
                  Text('Estimated duration: ${value.estimatedDuration}'),
                  const SizedBox(height: 24),
                  for (final stage in value.stages) ...[
                    Text(stage.title, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(stage.objective),
                    const SizedBox(height: 12),
                    for (final node in stage.nodes) _RoadmapNodeCard(node: node),
                    const SizedBox(height: 20),
                  ],
                ],
              ),
      ),
    );
  }
}

class _RoadmapNodeCard extends StatelessWidget {
  final RoadmapNode node;

  const _RoadmapNodeCard({required this.node});

  @override
  Widget build(BuildContext context) {
    final unlocked = node.isUnlocked;
    return Card(
      child: ListTile(
        leading: Icon(unlocked ? Icons.lock_open : Icons.lock),
        title: Text(node.title),
        subtitle: Text(unlocked
            ? '${node.briefDescription}\nWhy it matters: ${node.whyThisMatters}\n${node.estimatedDuration}'
            : 'Locked until its prerequisite nodes are complete.'),
        isThreeLine: unlocked,
        enabled: unlocked,
      ),
    );
  }
}
