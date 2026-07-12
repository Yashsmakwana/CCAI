import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../application/roadmap_notifier.dart';
import '../domain/entities/node_completion_state.dart';
import '../domain/entities/learning_resource.dart';

class NodeDetailsScreen extends ConsumerStatefulWidget {
  final String nodeId;

  const NodeDetailsScreen({super.key, required this.nodeId});

  @override
  ConsumerState<NodeDetailsScreen> createState() => _NodeDetailsScreenState();
}

class _NodeDetailsScreenState extends ConsumerState<NodeDetailsScreen> {
  bool _hasTriggeredExpansion = false;

  @override
  Widget build(BuildContext context) {
    final roadmapState = ref.watch(roadmapNotifierProvider);
    final node = roadmapState.findNode(widget.nodeId);
    final isExpanding = roadmapState.expandingNodeId == widget.nodeId;
    final theme = Theme.of(context);

    if (node == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Node Details')),
        body: const Center(child: Text('Node not found.')),
      );
    }

    // Trigger AI expansion on first build if not expanded yet.
    if (!_hasTriggeredExpansion && node.deepDetail == null && node.isUnlocked) {
      _hasTriggeredExpansion = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(roadmapNotifierProvider.notifier).expandNode(widget.nodeId);
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(node.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: _buildBody(context, node, isExpanding, roadmapState.error, theme),
    );
  }

  Widget _buildBody(
    BuildContext context,
    dynamic node,
    bool isExpanding,
    String? error,
    ThemeData theme,
  ) {
    if (isExpanding) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Generating detailed learning plan...'),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Error banner
        if (error != null)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.withAlpha(30),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(error, style: TextStyle(color: Colors.red[300])),
          ),

        // Status chip
        _StatusChip(status: node.status),
        const SizedBox(height: 12),

        // Brief description
        Text(node.briefDescription, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 8),

        // Why this matters
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Why This Matters', style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(node.whyThisMatters),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Effort & schedule
        _EffortRow(node: node),
        const SizedBox(height: 16),

        // Deep detail (expanded)
        if (node.deepDetail != null) ...[
          Text('Deep Dive', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(node.deepDetail!),
          const SizedBox(height: 16),
        ],

        // Tasks checklist
        if (node.tasks.isNotEmpty) ...[
          Text('Tasks', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          ...node.tasks.map<Widget>((String task) => CheckboxListTile(
                value: node.taskCompletionStates[task] ?? false,
                onChanged: node.isCompleted
                    ? null
                    : (_) => ref
                        .read(roadmapNotifierProvider.notifier)
                        .toggleTask(widget.nodeId, task),
                title: Text(task, style: theme.textTheme.bodyMedium),
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
              )),
          const SizedBox(height: 16),
        ],

        // Milestones checklist
        if (node.milestones.isNotEmpty) ...[
          Text('Milestones', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          ...node.milestones.map<Widget>((String milestone) => CheckboxListTile(
                value: node.milestoneCompletionStates[milestone] ?? false,
                onChanged: node.isCompleted
                    ? null
                    : (_) => ref
                        .read(roadmapNotifierProvider.notifier)
                        .toggleMilestone(widget.nodeId, milestone),
                title: Text(milestone, style: theme.textTheme.bodyMedium),
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: Colors.green,
              )),
          const SizedBox(height: 16),
        ],

        // Resources
        if (node.resources.isNotEmpty) ...[
          Text('Resources', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          ...node.resources.map<Widget>((LearningResource resource) => Card(
                child: ListTile(
                  leading: _resourceIcon(resource.type),
                  title: Text(resource.title),
                  subtitle: Text(resource.description),
                  trailing: Tooltip(
                    message: 'Search: ${resource.searchQuery}',
                    child: const Icon(Icons.search, size: 20),
                  ),
                ),
              )),
          const SizedBox(height: 16),
        ],

        // Skill tags
        if (node.skillTags.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            children: node.skillTags
                .map<Widget>((String tag) => Chip(label: Text(tag)))
                .toList(),
          ),
          const SizedBox(height: 24),
        ],

        // Mark as Complete button
        if (node.isUnlocked && !node.isCompleted && node.deepDetail != null)
          ElevatedButton.icon(
            onPressed: node.allTasksAndMilestonesChecked
                ? () => _confirmCompletion(context)
                : null,
            icon: const Icon(Icons.check_circle_outline),
            label: Text(
              node.allTasksAndMilestonesChecked
                  ? 'Mark as Complete'
                  : 'Complete all tasks & milestones first',
            ),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              backgroundColor: node.allTasksAndMilestonesChecked
                  ? Colors.green
                  : null,
            ),
          ),

        // Completed indicator
        if (node.isCompleted)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withAlpha(30),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Completed${node.completedAt != null ? ' on ${_formatDate(node.completedAt!)}' : ''}',
                    style: const TextStyle(color: Colors.green),
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 32),
      ],
    );
  }

  void _confirmCompletion(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Complete This Node?'),
        content: const Text(
          'Are you sure you want to mark this node as complete? '
          'This will unlock dependent nodes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref
                  .read(roadmapNotifierProvider.notifier)
                  .markNodeCompleted(widget.nodeId);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  Widget _resourceIcon(String type) {
    final icon = switch (type) {
      'documentation' => Icons.description,
      'article' => Icons.article,
      'video' => Icons.play_circle,
      'course' => Icons.school,
      'exercise' => Icons.fitness_center,
      'book' => Icons.menu_book,
      _ => Icons.link,
    };
    return Icon(icon);
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _StatusChip extends StatelessWidget {
  final NodeCompletionState status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      NodeCompletionState.locked => ('Locked', Colors.grey),
      NodeCompletionState.unlocked => ('In Progress', Colors.blue),
      NodeCompletionState.completed => ('Completed', Colors.green),
    };
    return Align(
      alignment: Alignment.centerLeft,
      child: Chip(
        label: Text(label, style: TextStyle(color: color)),
        backgroundColor: color.withAlpha(30),
        side: BorderSide(color: color.withAlpha(80)),
      ),
    );
  }
}

class _EffortRow extends StatelessWidget {
  final dynamic node;

  const _EffortRow({required this.node});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.timer_outlined, size: 16),
        const SizedBox(width: 4),
        Text('${node.effectiveEffort}h effort'),
        const SizedBox(width: 16),
        const Icon(Icons.calendar_today, size: 16),
        const SizedBox(width: 4),
        Text(node.estimatedDuration),
        if (node.scheduledStartDate != null) ...[
          const SizedBox(width: 16),
          const Icon(Icons.date_range, size: 16),
          const SizedBox(width: 4),
          Text(
            '${_fmt(node.scheduledStartDate!)} → ${node.scheduledEndDate != null ? _fmt(node.scheduledEndDate!) : '?'}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }

  String _fmt(DateTime d) => '${d.day}/${d.month}';
}
