import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:careercraft/core/theme/app_theme.dart';
import '../../domain/entities/skill_node.dart';
import '../../domain/entities/skill_roadmap.dart';
import '../../domain/entities/node_state.dart';
import '../providers/skill_roadmap_notifier.dart';

/// Main Skill Builder screen displaying the DAG roadmap tree.
///
/// Shows:
/// - Session header with progress bar
/// - Interactive node tree (available vs locked vs completed)
/// - Per-node resource links, key topics, and quiz trigger
/// - Generate roadmap CTA if no roadmap exists yet
class SkillBuilderScreen extends ConsumerWidget {
  const SkillBuilderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(skillRoadmapNotifierProvider);
    final theme = Theme.of(context);
    final accent = theme.accent;
    final fgSubtle = theme.fgSubtle;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: fgSubtle),
          onPressed: () => context.go('/'),
        ),
        title: Text(
          'SKILL BUILDER',
          style: GoogleFonts.jetBrainsMono(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            color: accent,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add_rounded, color: fgSubtle),
            tooltip: 'New Session',
            onPressed: () => context.push('/skill-builder/new'),
          ),
        ],
      ),
      body: SafeArea(
        child: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : state.activeSession == null
                ? _buildEmptyState(context, accent, fgSubtle)
                : _buildContent(context, ref, state, theme, accent, isDark, fgSubtle),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, Color accent, Color fgSubtle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: accent.withAlpha(20),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: accent.withAlpha(60)),
              ),
              child: Icon(Icons.school_rounded, color: accent, size: 36),
            ).animate().scale(duration: 500.ms, curve: Curves.easeOut),
            const SizedBox(height: 24),
            Text(
              'No Skill Sessions Yet',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 8),
            Text(
              'Create a personalized DAG skill roadmap\nlinked to your career goals.',
              textAlign: TextAlign.center,
              style: GoogleFonts.jetBrainsMono(fontSize: 12, color: fgSubtle, height: 1.6),
            ).animate().fadeIn(delay: 350.ms),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () => context.push('/skill-builder/new'),
              icon: const Icon(Icons.add_rounded),
              label: Text(
                'CREATE SKILL SESSION',
                style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.w900, letterSpacing: 1),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
            ).animate().fadeIn(delay: 500.ms),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    SkillBuilderState state,
    ThemeData theme,
    Color accent,
    bool isDark,
    Color fgSubtle,
  ) {
    final session = state.activeSession!;
    final roadmap = session.roadmap;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Error banner
            if (state.error != null)
              _ErrorBanner(
                error: state.error!,
                onDismiss: () => ref.read(skillRoadmapNotifierProvider.notifier).clearError(),
              ).animate().fadeIn(),

            // Session Header Card
            _SessionHeaderCard(
              session: session,
              roadmap: roadmap,
              accent: accent,
              isDark: isDark,
              fgSubtle: fgSubtle,
            ).animate().fadeIn(duration: 400.ms),

            const SizedBox(height: 16),

            // Roadmap content or generate CTA
            if (roadmap == null) ...[
              _GenerateCta(
                isGenerating: state.isGenerating,
                accent: accent,
                isDark: isDark,
                fgSubtle: fgSubtle,
                onGenerate: () => ref.read(skillRoadmapNotifierProvider.notifier).generateRoadmap(),
              ).animate().fadeIn(delay: 300.ms),
            ] else ...[
              _RoadmapTree(
                roadmap: roadmap,
                accent: accent,
                isDark: isDark,
                fgSubtle: fgSubtle,
                onNodeStateChange: (nodeId, newState) {
                  ref
                      .read(skillRoadmapNotifierProvider.notifier)
                      .updateNodeState(nodeId, newState);
                },
              ),
            ],

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sub-widgets
// ---------------------------------------------------------------------------

class _ErrorBanner extends StatelessWidget {
  final String error;
  final VoidCallback onDismiss;
  const _ErrorBanner({required this.error, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFEF4444).withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEF4444).withAlpha(80)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFEF4444), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              error,
              style: GoogleFonts.jetBrainsMono(fontSize: 11, color: const Color(0xFFEF4444)),
            ),
          ),
          IconButton(
            onPressed: onDismiss,
            icon: const Icon(Icons.close, size: 16, color: Color(0xFFEF4444)),
            constraints: const BoxConstraints(),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}

class _SessionHeaderCard extends StatelessWidget {
  final dynamic session;
  final SkillRoadmap? roadmap;
  final Color accent;
  final bool isDark;
  final Color fgSubtle;

  const _SessionHeaderCard({
    required this.session,
    required this.roadmap,
    required this.accent,
    required this.isDark,
    required this.fgSubtle,
  });

  @override
  Widget build(BuildContext context) {
    final progress = roadmap?.calculateProgress() ?? 0.0;
    final borderColor = isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.school_rounded, color: accent, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.title,
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '${session.targetRole} · ${session.experienceLevel} · ${session.weeklyHourBudget}h/wk',
                      style: GoogleFonts.jetBrainsMono(fontSize: 10, color: fgSubtle),
                    ),
                  ],
                ),
              ),
              if (session.webSearchEnabled)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withAlpha(20),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFF10B981).withAlpha(60)),
                  ),
                  child: Text(
                    'WEB ON',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF10B981),
                      letterSpacing: 1,
                    ),
                  ),
                ),
            ],
          ),
          if (roadmap != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Text(
                  'PROGRESS',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: fgSubtle,
                    letterSpacing: 1.5,
                  ),
                ),
                const Spacer(),
                Text(
                  '${(progress * 100).round()}%',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: accent.withAlpha(25),
                valueColor: AlwaysStoppedAnimation<Color>(accent),
                minHeight: 6,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GenerateCta extends StatelessWidget {
  final bool isGenerating;
  final Color accent;
  final bool isDark;
  final Color fgSubtle;
  final VoidCallback onGenerate;

  const _GenerateCta({
    required this.isGenerating,
    required this.accent,
    required this.isDark,
    required this.fgSubtle,
    required this.onGenerate,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Icon(Icons.auto_graph_rounded, color: accent, size: 40),
          const SizedBox(height: 16),
          Text(
            'Generate Your Skill Roadmap',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'AI will design a personalized DAG skill tree with\nlearning resources and mastery quizzes.',
            style: GoogleFonts.jetBrainsMono(fontSize: 11, color: fgSubtle, height: 1.6),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: isGenerating ? null : onGenerate,
            icon: isGenerating
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white.withAlpha(200),
                    ),
                  )
                : const Icon(Icons.play_arrow_rounded),
            label: Text(
              isGenerating ? 'GENERATING DAG...' : 'GENERATE SKILL ROADMAP',
              style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.w900, letterSpacing: 1),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: accent,
              disabledBackgroundColor: accent.withAlpha(80),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoadmapTree extends StatelessWidget {
  final SkillRoadmap roadmap;
  final Color accent;
  final bool isDark;
  final Color fgSubtle;
  final void Function(String nodeId, NodeState newState) onNodeStateChange;

  const _RoadmapTree({
    required this.roadmap,
    required this.accent,
    required this.isDark,
    required this.fgSubtle,
    required this.onNodeStateChange,
  });

  @override
  Widget build(BuildContext context) {
    // Sort nodes topologically for rendering order
    List<SkillNode> orderedNodes;
    try {
      final orderedIds = _topologicalSort(roadmap.nodes);
      orderedNodes = orderedIds
          .map((id) => roadmap.nodes[id])
          .whereType<SkillNode>()
          .toList();
    } catch (_) {
      orderedNodes = roadmap.nodes.values.toList();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SKILL DAG · ${roadmap.nodes.length} NODES',
          style: GoogleFonts.jetBrainsMono(
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            color: accent,
          ),
        ),
        const SizedBox(height: 12),
        ...orderedNodes.asMap().entries.map((entry) {
          final i = entry.key;
          final node = entry.value;
          final isUnlocked = node.isUnlocked(roadmap.nodes);
          return _SkillNodeCard(
            node: node,
            isUnlocked: isUnlocked,
            accent: accent,
            isDark: isDark,
            fgSubtle: fgSubtle,
            onStateChange: (newState) => onNodeStateChange(node.id, newState),
          )
              .animate()
              .fadeIn(delay: Duration(milliseconds: i * 80), duration: 400.ms)
              .slideY(begin: 0.05, end: 0, delay: Duration(milliseconds: i * 80), duration: 400.ms);
        }),
      ],
    );
  }

  List<String> _topologicalSort(Map<String, SkillNode> nodes) {
    final inDegree = <String, int>{};
    final dependents = <String, List<String>>{};
    for (final id in nodes.keys) {
      inDegree[id] = 0;
      dependents[id] = [];
    }
    for (final entry in nodes.entries) {
      for (final prereqId in entry.value.prerequisiteIds) {
        if (nodes.containsKey(prereqId)) {
          inDegree[entry.key] = (inDegree[entry.key] ?? 0) + 1;
          dependents[prereqId]?.add(entry.key);
        }
      }
    }
    final queue = nodes.keys.where((id) => (inDegree[id] ?? 0) == 0).toList()..sort();
    final result = <String>[];
    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      result.add(current);
      for (final next in dependents[current] ?? []) {
        inDegree[next] = (inDegree[next] ?? 0) - 1;
        if (inDegree[next] == 0) {
          queue.add(next);
          queue.sort();
        }
      }
    }
    return result;
  }
}

class _SkillNodeCard extends StatefulWidget {
  final SkillNode node;
  final bool isUnlocked;
  final Color accent;
  final bool isDark;
  final Color fgSubtle;
  final void Function(NodeState) onStateChange;

  const _SkillNodeCard({
    required this.node,
    required this.isUnlocked,
    required this.accent,
    required this.isDark,
    required this.fgSubtle,
    required this.onStateChange,
  });

  @override
  State<_SkillNodeCard> createState() => _SkillNodeCardState();
}

class _SkillNodeCardState extends State<_SkillNodeCard> {
  bool _expanded = false;
  int? _quizAnswerIndex;
  bool _quizSubmitted = false;

  Color get _stateColor {
    return switch (widget.node.state) {
      NodeState.completed => const Color(0xFF10B981),
      NodeState.inProgress => const Color(0xFFF59E0B),
      NodeState.skipped => const Color(0xFF6B7280),
      NodeState.notStarted => widget.isUnlocked ? widget.accent : const Color(0xFF374151),
    };
  }

  IconData get _stateIcon {
    return switch (widget.node.state) {
      NodeState.completed => Icons.check_circle_rounded,
      NodeState.inProgress => Icons.play_circle_rounded,
      NodeState.skipped => Icons.skip_next_rounded,
      NodeState.notStarted =>
        widget.isUnlocked ? Icons.radio_button_unchecked_rounded : Icons.lock_outline_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = widget.isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB);
    final locked = !widget.isUnlocked;
    final stateColor = _stateColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF111827) : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: widget.node.state != NodeState.notStarted
              ? stateColor.withAlpha(80)
              : borderColor,
        ),
      ),
      child: Column(
        children: [
          // Node header
          InkWell(
            onTap: locked ? null : () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(_stateIcon, color: stateColor, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.node.title,
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: locked
                                ? widget.fgSubtle
                                : Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        if (!locked) ...[
                          const SizedBox(height: 2),
                          Text(
                            '${widget.node.estimatedHours}h · ${widget.node.keyTopics.take(3).join(", ")}',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 10,
                              color: widget.fgSubtle,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (!locked)
                    Icon(
                      _expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                      color: widget.fgSubtle,
                      size: 20,
                    ),
                ],
              ),
            ),
          ),

          // Expanded content
          if (_expanded && !locked)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(color: borderColor, height: 1),
                  const SizedBox(height: 14),

                  // Description
                  Text(
                    widget.node.description,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 12,
                      color: widget.fgSubtle,
                      height: 1.6,
                    ),
                  ),

                  // Key Topics
                  if (widget.node.keyTopics.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _sectionLabel('KEY TOPICS', widget.accent),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: widget.node.keyTopics.map((t) => _chip(t, widget.accent)).toList(),
                    ),
                  ],

                  // Resources
                  if (widget.node.resources.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _sectionLabel('RESOURCES', widget.accent),
                    const SizedBox(height: 8),
                    ...widget.node.resources.take(3).map((r) => _ResourceTile(
                          resource: r,
                          accent: widget.accent,
                          fgSubtle: widget.fgSubtle,
                          isDark: widget.isDark,
                        )),
                  ],

                  // Quiz (first question)
                  if (widget.node.quizQuestions.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _QuizWidget(
                      question: widget.node.quizQuestions.first,
                      accent: widget.accent,
                      isDark: widget.isDark,
                      fgSubtle: widget.fgSubtle,
                      selectedIndex: _quizAnswerIndex,
                      submitted: _quizSubmitted,
                      onSelect: (i) => setState(() {
                        _quizAnswerIndex = i;
                        _quizSubmitted = false;
                      }),
                      onSubmit: () => setState(() => _quizSubmitted = true),
                    ),
                  ],

                  // State Actions
                  const SizedBox(height: 16),
                  _StateActions(
                    state: widget.node.state,
                    isUnlocked: widget.isUnlocked,
                    accent: stateColor,
                    fgSubtle: widget.fgSubtle,
                    isDark: widget.isDark,
                    onStateChange: widget.onStateChange,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text, Color accent) {
    return Text(
      text,
      style: GoogleFonts.jetBrainsMono(
        fontSize: 9,
        fontWeight: FontWeight.w900,
        letterSpacing: 2,
        color: accent,
      ),
    );
  }

  Widget _chip(String text, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: accent.withAlpha(20),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: accent.withAlpha(50)),
      ),
      child: Text(
        text,
        style: GoogleFonts.jetBrainsMono(fontSize: 10, color: accent),
      ),
    );
  }
}

class _ResourceTile extends StatelessWidget {
  final dynamic resource;
  final Color accent;
  final Color fgSubtle;
  final bool isDark;

  const _ResourceTile({
    required this.resource,
    required this.accent,
    required this.fgSubtle,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final isGrounded = resource.isRealtimeWebResult as bool;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0D1117) : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isGrounded
              ? const Color(0xFF10B981).withAlpha(50)
              : (isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB)),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isGrounded ? Icons.wifi_rounded : Icons.menu_book_rounded,
            size: 14,
            color: isGrounded ? const Color(0xFF10B981) : fgSubtle,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resource.title?.toString() ?? '',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  resource.url?.toString() ?? '',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 9,
                    color: accent,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (isGrounded)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withAlpha(20),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Text(
                'LIVE',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF10B981),
                  letterSpacing: 1,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuizWidget extends StatelessWidget {
  final dynamic question;
  final Color accent;
  final bool isDark;
  final Color fgSubtle;
  final int? selectedIndex;
  final bool submitted;
  final void Function(int) onSelect;
  final VoidCallback onSubmit;

  const _QuizWidget({
    required this.question,
    required this.accent,
    required this.isDark,
    required this.fgSubtle,
    required this.selectedIndex,
    required this.submitted,
    required this.onSelect,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB);
    final options = question.options as List<String>;
    final correctIndex = question.correctAnswerIndex as int;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withAlpha(10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withAlpha(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.quiz_rounded, size: 14, color: accent),
              const SizedBox(width: 6),
              Text(
                'MASTERY QUIZ',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  color: accent,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            question.question?.toString() ?? '',
            style: GoogleFonts.jetBrainsMono(fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: 10),
          ...options.asMap().entries.map((entry) {
            final i = entry.key;
            final opt = entry.value;
            Color? optColor;
            if (submitted) {
              if (i == correctIndex) {
                optColor = const Color(0xFF10B981);
              } else if (i == selectedIndex) {
                optColor = const Color(0xFFEF4444);
              }
            } else if (i == selectedIndex) {
              optColor = accent;
            }

            return GestureDetector(
              onTap: submitted ? null : () => onSelect(i),
              child: Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: optColor?.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: optColor?.withAlpha(80) ?? borderColor,
                    width: optColor != null ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      '${String.fromCharCode(65 + i)}.',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: optColor ?? fgSubtle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        opt,
                        style: GoogleFonts.jetBrainsMono(fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          if (submitted && question.explanation != null) ...[
            const SizedBox(height: 8),
            Text(
              question.explanation?.toString() ?? '',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 10,
                color: const Color(0xFF10B981),
                height: 1.5,
              ),
            ),
          ],
          if (!submitted && selectedIndex != null) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onSubmit,
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                child: Text(
                  'SUBMIT',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StateActions extends StatelessWidget {
  final NodeState state;
  final bool isUnlocked;
  final Color accent;
  final Color fgSubtle;
  final bool isDark;
  final void Function(NodeState) onStateChange;

  const _StateActions({
    required this.state,
    required this.isUnlocked,
    required this.accent,
    required this.fgSubtle,
    required this.isDark,
    required this.onStateChange,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (state == NodeState.notStarted)
          _actionBtn('START', Icons.play_arrow_rounded, const Color(0xFFF59E0B), () {
            onStateChange(NodeState.inProgress);
          }),
        if (state == NodeState.inProgress)
          _actionBtn('MARK DONE', Icons.check_circle_rounded, const Color(0xFF10B981), () {
            onStateChange(NodeState.completed);
          }),
        if (state != NodeState.skipped && state != NodeState.completed)
          _actionBtn('SKIP', Icons.skip_next_rounded, fgSubtle, () {
            onStateChange(NodeState.skipped);
          }),
        if (state == NodeState.completed || state == NodeState.skipped)
          _actionBtn('REDO', Icons.refresh_rounded, accent, () {
            onStateChange(NodeState.notStarted);
          }),
      ],
    );
  }

  Widget _actionBtn(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withAlpha(60)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: GoogleFonts.jetBrainsMono(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: color,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
