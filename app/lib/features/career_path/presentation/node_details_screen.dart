import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../application/roadmap_notifier.dart';
import '../domain/entities/node_completion_state.dart';
import '../domain/entities/learning_resource.dart';
import '../domain/entities/roadmap_node.dart';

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
    final fgSubtle = theme.fgSubtle;

    if (node == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Node Details')),
        body: Center(
          child: Text(
            'Node not found.',
            style: GoogleFonts.jetBrainsMono(),
          ),
        ),
      );
    }

    if (!_hasTriggeredExpansion && node.deepDetail == null && node.isUnlocked) {
      _hasTriggeredExpansion = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(roadmapNotifierProvider.notifier).expandNode(widget.nodeId);
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(node.title.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: _buildBody(context, node, isExpanding, roadmapState.error, theme, fgSubtle),
    );
  }

  Widget _buildBody(
    BuildContext context,
    RoadmapNode node,
    bool isExpanding,
    String? error,
    ThemeData theme,
    Color fgSubtle,
  ) {
    final fgMuted = theme.fgMuted;
    final accent = theme.accent;

    if (isExpanding) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(strokeWidth: 2),
            const SizedBox(height: 20),
            Text(
              'Generating detailed learning plan...',
              style: GoogleFonts.jetBrainsMono(
                color: fgMuted,
                fontSize: 13,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      children: [
        if (error != null)
          Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.withAlpha(20),
              border: Border.all(color: Colors.red.withAlpha(50)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              error,
              style: GoogleFonts.jetBrainsMono(color: Colors.redAccent, fontSize: 12),
            ),
          ),

        _StatusChip(status: node.status),
        const SizedBox(height: 16),

        Text(
          node.briefDescription,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 14,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WHY THIS MATTERS',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: fgMuted,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  node.whyThisMatters,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        _EffortRow(node: node, fgMuted: fgMuted),
        const SizedBox(height: 28),

        if (node.deepDetail != null) ...[
          Text(
            'DEEP DIVE',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const Divider(height: 16),
          ..._buildDeepDiveSections(context, node.deepDetail!, theme),
          const SizedBox(height: 28),
        ],

        if (node.tasks.isNotEmpty) ...[
          Text(
            'TASKS AND ACTIVITIES',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const Divider(height: 16),
          ...node.tasks.map<Widget>((String task) => CheckboxListTile(
                value: node.taskCompletionStates[task] ?? false,
                onChanged: node.isCompleted
                    ? null
                    : (_) => ref
                        .read(roadmapNotifierProvider.notifier)
                        .toggleTask(widget.nodeId, task),
                title: Text(
                  task,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 13,
                    decoration: (node.taskCompletionStates[task] ?? false)
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
              )),
          const SizedBox(height: 28),
        ],

        if (node.milestones.isNotEmpty) ...[
          Text(
            'MILESTONES',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const Divider(height: 16),
          ...node.milestones.map<Widget>((String milestone) => CheckboxListTile(
                value: node.milestoneCompletionStates[milestone] ?? false,
                onChanged: node.isCompleted
                    ? null
                    : (_) => ref
                        .read(roadmapNotifierProvider.notifier)
                        .toggleMilestone(widget.nodeId, milestone),
                title: Text(
                  milestone,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    decoration: (node.milestoneCompletionStates[milestone] ?? false)
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: Colors.green,
              )),
          const SizedBox(height: 28),
        ],

        if (node.resources.isNotEmpty) ...[
          Text(
            'RESOURCES',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const Divider(height: 16),
          ...node.resources.map<Widget>((LearningResource resource) => Card(
                child: ListTile(
                  leading: _resourceIcon(resource.type),
                  title: Text(
                    resource.title,
                    style: GoogleFonts.jetBrainsMono(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    resource.description,
                    style: GoogleFonts.jetBrainsMono(fontSize: 11, color: fgMuted),
                  ),
                  trailing: Tooltip(
                    message: 'Search: ${resource.searchQuery}',
                    child: Icon(Icons.search, size: 18, color: accent),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                ),
              )),
          const SizedBox(height: 28),
        ],

        if (node.skillTags.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: node.skillTags
                .map<Widget>((String tag) => Chip(
                      label: Text(tag.toUpperCase()),
                    ))
                .toList(),
          ),
          const SizedBox(height: 32),
        ],

        if (node.isUnlocked && !node.isCompleted && node.deepDetail != null)
          ElevatedButton.icon(
            onPressed: node.allTasksAndMilestonesChecked
                ? () => _confirmCompletion(context)
                : null,
            icon: const Icon(Icons.check_circle_outline, size: 18),
            label: Text(
              node.allTasksAndMilestonesChecked
                  ? 'MARK AS COMPLETE'
                  : 'COMPLETE CHECKLISTS FIRST',
            ),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              backgroundColor: node.allTasksAndMilestonesChecked
                  ? Colors.green
                  : theme.disabledColor,
              foregroundColor: Colors.white,
            ),
          ),

        if (node.isCompleted)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withAlpha(20),
              border: Border.all(color: Colors.green.withAlpha(50)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'MODULE COMPLETED${node.completedAt != null ? ' ON ${_formatDate(node.completedAt!)}' : ''}',
                    style: GoogleFonts.jetBrainsMono(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 48),
      ],
    );
  }

  void _confirmCompletion(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('COMPLETE MODULE?'),
        content: const Text(
          'Confirm completion of this module. This will recursively cascade unlock downstream modules.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref
                  .read(roadmapNotifierProvider.notifier)
                  .markNodeCompleted(widget.nodeId);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            child: const Text('CONFIRM'),
          ),
        ],
      ),
    );
  }

  Widget _resourceIcon(String type) {
    final icon = switch (type) {
      'documentation' => Icons.description_outlined,
      'article' => Icons.article_outlined,
      'video' => Icons.play_circle_outline,
      'course' => Icons.school_outlined,
      'exercise' => Icons.fitness_center_outlined,
      'book' => Icons.menu_book_outlined,
      _ => Icons.link_outlined,
    };
    return Icon(icon);
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  List<Widget> _buildDeepDiveSections(BuildContext context, String markdown, ThemeData theme) {
    final report = ResearchReport.parse(markdown);
    if (report.sections.isEmpty) {
      return [
        MarkdownBody(
          data: markdown,
          shrinkWrap: true,
          styleSheet: MarkdownStyleSheet(
            p: GoogleFonts.jetBrainsMono(fontSize: 13, height: 1.5, color: theme.colorScheme.onSurface),
            h1: GoogleFonts.jetBrainsMono(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
            h2: GoogleFonts.jetBrainsMono(fontSize: 14, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
            h3: GoogleFonts.jetBrainsMono(fontSize: 13, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
            listBullet: GoogleFonts.jetBrainsMono(fontSize: 13, color: theme.colorScheme.onSurface),
          ),
        )
      ];
    }

    return report.sections.map((section) {
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          title: Text(
            section.title.toUpperCase(),
            style: GoogleFonts.jetBrainsMono(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          iconColor: theme.accent,
          collapsedIconColor: theme.fgMuted,
          childrenPadding: const EdgeInsets.all(16),
          expandedAlignment: Alignment.topLeft,
          children: [
            MarkdownBody(
              data: section.content,
              shrinkWrap: true,
              styleSheet: MarkdownStyleSheet(
                p: GoogleFonts.jetBrainsMono(fontSize: 13, height: 1.5, color: theme.colorScheme.onSurface),
                h1: GoogleFonts.jetBrainsMono(fontSize: 15, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
                h2: GoogleFonts.jetBrainsMono(fontSize: 13, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
                h3: GoogleFonts.jetBrainsMono(fontSize: 12, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
                listBullet: GoogleFonts.jetBrainsMono(fontSize: 13, color: theme.colorScheme.onSurface),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}

class _StatusChip extends StatelessWidget {
  final NodeCompletionState status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      NodeCompletionState.locked => ('LOCKED', Colors.grey),
      NodeCompletionState.unlocked => ('IN PROGRESS', Colors.blue),
      NodeCompletionState.completed => ('COMPLETED', Colors.green),
    };
    return Align(
      alignment: Alignment.centerLeft,
      child: Chip(
        label: Text(label),
        backgroundColor: color.withAlpha(20),
        side: BorderSide(color: color.withAlpha(50)),
      ),
    );
  }
}

class _EffortRow extends StatelessWidget {
  final RoadmapNode node;
  final Color fgMuted;

  const _EffortRow({required this.node, required this.fgMuted});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.timer_outlined, size: 16, color: Colors.grey),
        const SizedBox(width: 6),
        Text(
          '${node.effectiveEffort} HRS',
          style: GoogleFonts.jetBrainsMono(fontSize: 12, fontWeight: FontWeight.w500, color: fgMuted),
        ),
        const SizedBox(width: 20),
        const Icon(Icons.calendar_today_outlined, size: 16, color: Colors.grey),
        const SizedBox(width: 6),
        Text(
          node.estimatedDuration.toString().toUpperCase(),
          style: GoogleFonts.jetBrainsMono(fontSize: 12, fontWeight: FontWeight.w500, color: fgMuted),
        ),
        if (node.scheduledStartDate != null) ...[
          const SizedBox(width: 20),
          const Icon(Icons.date_range_outlined, size: 16, color: Colors.grey),
          const SizedBox(width: 6),
          Text(
            '${_fmt(node.scheduledStartDate!)} → ${node.scheduledEndDate != null ? _fmt(node.scheduledEndDate!) : '?'}',
            style: GoogleFonts.jetBrainsMono(fontSize: 11, color: Colors.grey),
          ),
        ],
      ],
    );
  }

  String _fmt(DateTime d) => '${d.day}/${d.month}';
}

class ResearchSection {
  final String title;
  final String content;

  const ResearchSection(this.title, this.content);
}

class ResearchReport {
  final List<ResearchSection> sections;

  const ResearchReport(this.sections);

  /// Client-side parser that decomposes structured Markdown headings into native Expansion sections.
  static ResearchReport parse(String markdown) {
    final sections = <ResearchSection>[];
    final lines = markdown.split('\n');
    String currentTitle = 'Overview';
    final currentContent = StringBuffer();
    bool hasMatchedHeading = false;

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.startsWith('### ')) {
        hasMatchedHeading = true;
        final contentStr = currentContent.toString().trim();
        if (contentStr.isNotEmpty) {
          sections.add(ResearchSection(currentTitle, contentStr));
          currentContent.clear();
        }
        // Extract title name, ignoring numbering prefixes and markdown formatting signs
        currentTitle = trimmed.substring(4)
            .replaceAll(RegExp(r'^\d+\.\s*'), '')
            .replaceAll(RegExp(r'[\*_`]'), '');
      } else {
        currentContent.writeln(line);
      }
    }

    final contentStr = currentContent.toString().trim();
    if (contentStr.isNotEmpty) {
      sections.add(ResearchSection(currentTitle, contentStr));
    }

    if (!hasMatchedHeading) {
      return const ResearchReport([]);
    }

    return ResearchReport(sections);
  }
}
