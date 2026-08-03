import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:careercraft/core/theme/app_theme.dart';
import 'package:careercraft/features/chat_history/presentation/widgets/chat_sidebar.dart';
import 'package:careercraft/features/chat_history/presentation/providers/chat_session_notifier.dart';
import '../providers/deep_research_notifier.dart';

class DeepResearchScreen extends ConsumerStatefulWidget {
  const DeepResearchScreen({super.key});

  @override
  ConsumerState<DeepResearchScreen> createState() => _DeepResearchScreenState();
}

class _DeepResearchScreenState extends ConsumerState<DeepResearchScreen> {
  final TextEditingController _queryController = TextEditingController();

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  void _runResearch() {
    final query = _queryController.text.trim();
    if (query.isEmpty) return;

    FocusScope.of(context).unfocus();
    ref.read(deepResearchNotifierProvider.notifier).runResearch(query);
    _queryController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(deepResearchNotifierProvider);
    final notifier = ref.read(deepResearchNotifierProvider.notifier);

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const accent = Color(0xFFA855F7); // Purple accent for Deep Research
    final fgMuted = theme.fgMuted;
    final fgSubtle = theme.fgSubtle;
    final borderColor = isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.home_outlined, size: 20),
          onPressed: () => context.go('/'),
        ),
        title: Row(
          children: [
            const Icon(Icons.hub_rounded, size: 18, color: accent),
            const SizedBox(width: 8),
            Text(
              'DEEP RESEARCH AGENT',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        actions: [
          // Credit Expenditure Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: accent.withAlpha(25),
              border: Border.all(color: accent.withAlpha(80)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.bolt_rounded, size: 14, color: Colors.amber),
                const SizedBox(width: 4),
                Text(
                  '${state.sessionCreditsSpent} Credits',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Main Body
            Positioned.fill(
              child: Column(
                children: [
                  // Top Input & Controls Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: borderColor, width: 1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'RESEARCH TOPIC & MARKET INTELLIGENCE',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: fgSubtle,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _queryController,
                                enabled: !state.isSearching,
                                style: GoogleFonts.jetBrainsMono(fontSize: 13),
                                decoration: InputDecoration(
                                  hintText: 'e.g. Flutter Riverpod 3.0 migration guide...',
                                  hintStyle: GoogleFonts.jetBrainsMono(color: fgSubtle, fontSize: 12),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(color: borderColor),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                ),
                                onSubmitted: (_) => _runResearch(),
                              ),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton.icon(
                              onPressed: state.isSearching ? null : _runResearch,
                              icon: state.isSearching
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Icon(Icons.saved_search_rounded, size: 18),
                              label: Text(
                                state.isSearching ? 'THROTTLING...' : 'ANALYZE',
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accent,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Depth Mode Selector
                        Row(
                          children: [
                            Text(
                              'DEPTH:',
                              style: GoogleFonts.jetBrainsMono(fontSize: 10, color: fgSubtle, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 8),
                            _buildDepthChip(context, notifier, state.selectedDepth, 'standard', 'Standard (1 Cr)', accent),
                            const SizedBox(width: 6),
                            _buildDepthChip(context, notifier, state.selectedDepth, 'deep', 'Deep (2 Cr)', accent),
                            const SizedBox(width: 6),
                            _buildDepthChip(context, notifier, state.selectedDepth, 'exhaustive', 'Exhaustive (2 Cr)', accent),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Error / Rate Limit Notification Banner
                  if (state.errorMessage != null)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.all(12),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: state.isRateLimited
                            ? Colors.orange.withAlpha(25)
                            : Colors.red.withAlpha(25),
                        border: Border.all(
                          color: state.isRateLimited ? Colors.orange : Colors.redAccent,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            state.isRateLimited ? Icons.timer_outlined : Icons.error_outline_rounded,
                            color: state.isRateLimited ? Colors.orange : Colors.redAccent,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              state.errorMessage!,
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 11,
                                color: state.isRateLimited ? Colors.orange.shade800 : Colors.redAccent,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 16),
                            onPressed: notifier.clearError,
                          ),
                        ],
                      ),
                    ),

                  // Research Results Feed
                  Expanded(
                    child: state.researchHistory.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.hub_outlined, size: 48, color: fgSubtle.withAlpha(100)),
                                const SizedBox(height: 16),
                                Text(
                                  'Deep Research Engine Active',
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: fgMuted,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 32),
                                  child: Text(
                                    'Enter any technology, API, or skill topic to execute Tavily RAG search & evidence curation.',
                                    style: GoogleFonts.jetBrainsMono(
                                      fontSize: 11,
                                      color: fgSubtle,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: state.researchHistory.length,
                            itemBuilder: (context, index) {
                              final item = state.researchHistory[index];
                              final domains = (item['domains'] as List?)?.cast<String>() ?? [];
                              final evidenceItems = (item['evidenceItems'] as List?) ?? [];

                              return Container(
                                margin: const EdgeInsets.only(bottom: 14),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  border: Border.all(color: borderColor, width: 1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.search_rounded, size: 16, color: accent),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            item['query'] ?? '',
                                            style: GoogleFonts.jetBrainsMono(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: accent.withAlpha(20),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            '${item['creditsUsed'] ?? 1} Cr',
                                            style: GoogleFonts.jetBrainsMono(fontSize: 10, color: accent, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          item['timestamp'] ?? '',
                                          style: GoogleFonts.jetBrainsMono(fontSize: 10, color: fgSubtle),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      item['summary'] ?? '',
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 11,
                                        color: fgMuted,
                                        height: 1.4,
                                      ),
                                    ),
                                    if (domains.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: domains.map((domain) => Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: borderColor),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.public_rounded, size: 10, color: accent),
                                              const SizedBox(width: 4),
                                              Text(
                                                domain,
                                                style: GoogleFonts.jetBrainsMono(fontSize: 9, color: fgMuted),
                                              ),
                                            ],
                                          ),
                                        )).toList(),
                                      ),
                                    ],
                                    if (evidenceItems.isNotEmpty) ...[
                                      const SizedBox(height: 12),
                                      ExpansionTile(
                                        tilePadding: EdgeInsets.zero,
                                        childrenPadding: const EdgeInsets.only(top: 8),
                                        title: Text(
                                          'VIEW ${evidenceItems.length} CURATED EVIDENCE SNIPPETS',
                                          style: GoogleFonts.jetBrainsMono(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: accent,
                                          ),
                                        ),
                                        children: evidenceItems.map<Widget>((e) {
                                          final evMap = e as Map;
                                          return Container(
                                            margin: const EdgeInsets.only(bottom: 8),
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: isDark ? const Color(0xFF111827) : const Color(0xFFF9FAFB),
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(color: borderColor),
                                            ),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  evMap['title']?.toString() ?? '',
                                                  style: GoogleFonts.jetBrainsMono(fontSize: 11, fontWeight: FontWeight.bold),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  evMap['content']?.toString() ?? '',
                                                  style: GoogleFonts.jetBrainsMono(fontSize: 10, color: fgSubtle, height: 1.3),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ],
                                ),
                              ).animate().fadeIn(duration: 300.ms);
                            },
                          ),
                  ),
                ],
              ),
            ),

            // Slim Chat Sidebar overlay
            ChatSidebar(
              feature: 'deep_research',
              onSessionSelected: (sessionId) {
                ref.read(chatSessionNotifierProvider.notifier).setActiveSession(sessionId);
              },
              onNewSession: () async {
                await ref.read(chatSessionNotifierProvider.notifier).createNewSession(
                      feature: 'deep_research',
                      title: 'Research ${DateTime.now().day}/${DateTime.now().month}',
                      iconName: 'hub',
                    );
              },
              onFork: () async {
                await ref.read(chatSessionNotifierProvider.notifier).forkActiveSession();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDepthChip(
    BuildContext context,
    DeepResearchNotifier notifier,
    String currentDepth,
    String value,
    String label,
    Color accent,
  ) {
    final isSelected = currentDepth == value;
    return InkWell(
      onTap: () => notifier.setDepth(value),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? accent.withAlpha(20) : Colors.transparent,
          border: Border.all(
            color: isSelected ? accent : Theme.of(context).fgSubtle.withAlpha(50),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 9,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? accent : Theme.of(context).fgSubtle,
          ),
        ),
      ),
    );
  }
}
