import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../application/roadmap_notifier.dart';
import '../domain/entities/roadmap_node.dart';
import '../domain/entities/node_completion_state.dart';
import 'change_pace_dialog.dart';

class CareerPathScreen extends ConsumerWidget {
  const CareerPathScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasRoadmap = ref.watch(roadmapNotifierProvider.select((s) => s.roadmap != null));
    final theme = Theme.of(context);
    final fgSubtle = theme.fgSubtle;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.home_outlined, size: 20),
          onPressed: () => context.go('/'),
        ),
        title: Row(
          children: [
            const Text('CCAI'),
            const SizedBox(width: 8),
            Text('•', style: TextStyle(color: fgSubtle)),
            const SizedBox(width: 8),
            Text('MY PATH', style: GoogleFonts.jetBrainsMono(color: fgSubtle, fontSize: 11)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.inventory_2_outlined, size: 20),
            tooltip: 'Version Archive',
            onPressed: () {
              final sessionId = ref.read(roadmapNotifierProvider.notifier).sessionId;
              context.push('/path/archive/$sessionId');
            },
          ),
          IconButton(
            icon: const Icon(Icons.work_outline),
            tooltip: 'Job Hunting Agent',
            onPressed: () => context.push('/job-hunter'),
          ),
          IconButton(
            icon: const Icon(Icons.speed),
            tooltip: 'Change Pace',
            onPressed: !hasRoadmap
                ? null
                : () => _showChangePace(context, ref),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: const _CareerPathBody(),
    );
  }

  Future<void> _showChangePace(BuildContext context, WidgetRef ref) async {
    final prefs = await ChangePaceDialog.show(context);
    if (prefs != null) {
      ref.read(roadmapNotifierProvider.notifier).applyPacing(prefs);
    }
  }
}

class _CareerPathBody extends ConsumerWidget {
  const _CareerPathBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(roadmapNotifierProvider.select((s) => s.isLoading));
    final error = ref.watch(roadmapNotifierProvider.select((s) => s.error));
    final hasRoadmap = ref.watch(roadmapNotifierProvider.select((s) => s.roadmap != null));

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final theme = Theme.of(context);
    final fgMuted = theme.fgMuted;

    if (error != null && !hasRoadmap) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Unable to load your path: $error',
            style: GoogleFonts.jetBrainsMono(color: Colors.redAccent),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (!hasRoadmap) {
      return Center(
        child: Text(
          'Your personalized path will appear here.',
          style: GoogleFonts.jetBrainsMono(color: fgMuted),
        ),
      );
    }

    // Watch structure version to only rebuild when list layout changes (stages or nodes added/removed)
    ref.watch(roadmapNotifierProvider.select((s) => s.roadmap?.structuralVersion ?? 0));

    final roadmapState = ref.read(roadmapNotifierProvider);
    final roadmap = roadmapState.roadmap!;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (roadmapState.error != null)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.withAlpha(20),
              border: Border.all(color: Colors.red.withAlpha(50)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              roadmapState.error!,
              style: GoogleFonts.jetBrainsMono(color: Colors.redAccent, fontSize: 12),
            ),
          ),
        Text(
          roadmap.title.toUpperCase(),
          style: GoogleFonts.jetBrainsMono(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          roadmap.summary,
          style: GoogleFonts.jetBrainsMono(
            color: fgMuted,
            fontSize: 13,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(Icons.timer_outlined, size: 16, color: Colors.grey),
            const SizedBox(width: 6),
            Text(
              'ESTIMATED METRIC: ${roadmap.estimatedDuration.toUpperCase()}',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        for (final stage in roadmap.stages) ...[
          Text(
            stage.title.toUpperCase(),
            style: GoogleFonts.jetBrainsMono(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            stage.objective,
            style: GoogleFonts.jetBrainsMono(
              color: fgMuted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          for (final node in stage.nodes) ...[
            _RoadmapNodeCard(nodeId: node.id),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 24),
        ],

        // Bottom Section: Personalize Further & Version Archive
        const Divider(height: 32, thickness: 1),
        const SizedBox(height: 8),
        Text(
          'PATH ACTIONS & HISTORY',
          style: GoogleFonts.jetBrainsMono(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
            color: theme.fgSubtle,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.school_rounded, size: 18),
                label: Text(
                  'Generate Targeted Skill Path',
                  style: GoogleFonts.jetBrainsMono(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  final role = Uri.encodeComponent(roadmap.generatedForRole);
                  context.push('/skill-builder/new?role=$role');
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.edit_note_rounded, size: 18),
                label: Text(
                  'Personalize Further',
                  style: GoogleFonts.jetBrainsMono(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => context.push('/career-path'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: InkWell(
            onTap: () {
              final sessionId = ref.read(roadmapNotifierProvider.notifier).sessionId;
              context.push('/path/archive/$sessionId');
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.accent.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.history_rounded,
                      color: theme.accent,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Version History & Archives',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'View past iterations, changes & global archive',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 10,
                            color: fgMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: theme.fgSubtle,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 40),
      ],
    );
  }
}

class _RoadmapNodeCard extends ConsumerWidget {
  final String nodeId;

  const _RoadmapNodeCard({required this.nodeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final node = ref.watch(roadmapNotifierProvider.select((s) => s.nodeLookup[nodeId]));

    if (node == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isLocked = node.status == NodeCompletionState.locked;
    final isCompleted = node.status == NodeCompletionState.completed;

    final fgMuted = theme.fgMuted;
    final accent = theme.accent;

    return Opacity(
      opacity: isLocked ? 0.4 : 1.0,
      child: Card(
        child: InkWell(
          onTap: () => _handleTap(context, ref, node),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2.0),
                  child: _buildLeadingIcon(isLocked, isCompleted, accent),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        node.title,
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isLocked
                            ? 'Locked until prerequisite modules are complete.'
                            : node.briefDescription,
                        style: GoogleFonts.jetBrainsMono(
                          color: fgMuted,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                      if (!isLocked) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.timer_outlined, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              node.estimatedDuration,
                              style: GoogleFonts.jetBrainsMono(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Icon(Icons.fitness_center_outlined, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              '${node.effectiveEffort} hrs',
                              style: GoogleFonts.jetBrainsMono(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (node.scheduledEndDate != null && !node.isCompleted) ...[
                  const SizedBox(width: 12),
                  Text(
                    'BY ${_fmt(node.scheduledEndDate!)}',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: accent,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLeadingIcon(bool isLocked, bool isCompleted, Color accent) {
    if (isCompleted) {
      return const Icon(Icons.check_circle, color: Colors.green, size: 20);
    }
    if (isLocked) {
      return const Icon(Icons.lock_outline, color: Colors.grey, size: 20);
    }
    return Icon(Icons.radio_button_unchecked, color: accent, size: 20);
  }

  String _fmt(DateTime d) => '${d.day}/${d.month}';

  void _handleTap(BuildContext context, WidgetRef ref, RoadmapNode node) {
    if (node.status == NodeCompletionState.locked) {
      _showLockedBottomSheet(context, ref, node);
    } else {
      context.push('/path/node/${node.id}');
    }
  }

  void _showLockedBottomSheet(BuildContext context, WidgetRef ref, RoadmapNode node) {
    final roadmapState = ref.read(roadmapNotifierProvider);
    final prereqTitles = node.prerequisiteIds.map((id) {
      final prereqNode = roadmapState.findNode(id);
      return prereqNode?.title ?? id;
    }).toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.lock_outline, color: Colors.grey, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'MODULE LOCKED',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'You must complete the following prerequisite modules to unlock "${node.title}":',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              for (final title in prereqTitles)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      const Icon(Icons.arrow_right_alt, size: 18, color: Colors.grey),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          title,
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
