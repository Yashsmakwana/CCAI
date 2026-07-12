import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../application/roadmap_notifier.dart';
import '../domain/entities/roadmap_node.dart';
import '../domain/entities/node_completion_state.dart';
import 'change_pace_dialog.dart';

class CareerPathScreen extends ConsumerWidget {
  const CareerPathScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roadmapState = ref.watch(roadmapNotifierProvider);
    final roadmap = roadmapState.roadmap;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Career Path'),
        actions: [
          IconButton(
            icon: const Icon(Icons.speed),
            tooltip: 'Change Pace',
            onPressed: roadmap == null
                ? null
                : () => _showChangePace(context, ref),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: _buildBody(context, roadmapState),
    );
  }

  Widget _buildBody(BuildContext context, RoadmapState roadmapState) {
    if (roadmapState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (roadmapState.error != null && roadmapState.roadmap == null) {
      return Center(child: Text('Unable to load your path: ${roadmapState.error}'));
    }

    final roadmap = roadmapState.roadmap;
    if (roadmap == null) {
      return const Center(child: Text('Your personalized path will appear here.'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (roadmapState.error != null)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.withAlpha(30),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(roadmapState.error!, style: TextStyle(color: Colors.red[300])),
          ),
        Text(roadmap.title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(roadmap.summary),
        const SizedBox(height: 8),
        Text('Estimated duration: ${roadmap.estimatedDuration}'),
        const SizedBox(height: 24),
        for (final stage in roadmap.stages) ...[
          Text(stage.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(stage.objective),
          const SizedBox(height: 12),
          for (final node in stage.nodes) _RoadmapNodeCard(node: node),
          const SizedBox(height: 20),
        ],
      ],
    );
  }

  Future<void> _showChangePace(BuildContext context, WidgetRef ref) async {
    final prefs = await ChangePaceDialog.show(context);
    if (prefs != null) {
      ref.read(roadmapNotifierProvider.notifier).applyPacing(prefs);
    }
  }
}

class _RoadmapNodeCard extends ConsumerWidget {
  final RoadmapNode node;

  const _RoadmapNodeCard({required this.node});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLocked = node.status == NodeCompletionState.locked;
    final isCompleted = node.status == NodeCompletionState.completed;

    return Opacity(
      opacity: isLocked ? 0.5 : 1.0,
      child: Card(
        child: InkWell(
          onTap: () => _handleTap(context, ref),
          borderRadius: BorderRadius.circular(12),
          child: ListTile(
            leading: _buildLeadingIcon(isLocked, isCompleted),
            title: Text(node.title),
            subtitle: Text(
              isLocked
                  ? 'Locked until prerequisites are complete.'
                  : isCompleted
                      ? 'Completed • ${node.estimatedDuration}'
                      : '${node.briefDescription}\n${node.estimatedDuration}',
            ),
            isThreeLine: !isLocked,
            trailing: _buildTrailing(node),
          ),
        ),
      ),
    );
  }

  Widget _buildLeadingIcon(bool isLocked, bool isCompleted) {
    if (isCompleted) {
      return const Icon(Icons.check_circle, color: Colors.green);
    }
    if (isLocked) {
      return const Icon(Icons.lock, color: Colors.grey);
    }
    return const Icon(Icons.lock_open, color: Colors.blue);
  }

  Widget? _buildTrailing(RoadmapNode node) {
    if (node.scheduledEndDate != null && !node.isCompleted) {
      return Text(
        '${node.scheduledEndDate!.day}/${node.scheduledEndDate!.month}',
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      );
    }
    return null;
  }

  void _handleTap(BuildContext context, WidgetRef ref) {
    if (node.status == NodeCompletionState.locked) {
      _showLockedBottomSheet(context, ref);
    } else {
      context.push('/path/node/${node.id}');
    }
  }

  void _showLockedBottomSheet(BuildContext context, WidgetRef ref) {
    final roadmapState = ref.read(roadmapNotifierProvider);
    final prereqTitles = node.prerequisiteIds.map((id) {
      final prereqNode = roadmapState.findNode(id);
      return prereqNode?.title ?? id;
    }).toList();

    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.lock, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    node.title,
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Complete these prerequisites to unlock:'),
            const SizedBox(height: 8),
            for (final title in prereqTitles)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    const Icon(Icons.subdirectory_arrow_right, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(title)),
                  ],
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
