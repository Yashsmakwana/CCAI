import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:careercraft/core/theme/app_theme.dart';
import 'package:careercraft/features/chat_history/presentation/widgets/chat_sidebar.dart';
import 'package:careercraft/features/chat_history/presentation/providers/chat_session_notifier.dart';

/// @repograph
/// version: 1
/// node: DeepResearchScreen
/// type: widget
/// depends_on:
///   - ChatSidebar
///   - ChatSessionNotifier
/// owns: []
/// @end
class DeepResearchScreen extends ConsumerStatefulWidget {
  const DeepResearchScreen({super.key});

  @override
  ConsumerState<DeepResearchScreen> createState() => _DeepResearchScreenState();
}

class _DeepResearchScreenState extends ConsumerState<DeepResearchScreen> {
  final TextEditingController _queryController = TextEditingController();
  String _selectedDepth = 'standard';
  bool _isSearching = false;
  final List<Map<String, String>> _researchResults = [];

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  void _runResearch() {
    final query = _queryController.text.trim();
    if (query.isEmpty) return;

    setState(() => _isSearching = true);
    FocusScope.of(context).unfocus();

    // Simulate Deep Research agent synthesizing findings
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _researchResults.insert(0, {
          'query': query,
          'depth': _selectedDepth,
          'summary': 'Synthesized multi-source analysis for "$query". Key trends, market demands, and strategic skill prerequisites identified.',
          'timestamp': '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
        });
        _queryController.clear();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = const Color(0xFFA855F7); // Purple accent for Deep Research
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
            Icon(Icons.hub_rounded, size: 18, color: accent),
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
            // Main Deep Research Body
            Positioned.fill(
              child: Column(
                children: [
                  // Top Input Bar
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: borderColor, width: 1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'RESEARCH TOPIC & INDUSTRY ANALYSIS',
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
                                style: GoogleFonts.jetBrainsMono(fontSize: 13),
                                decoration: InputDecoration(
                                  hintText: 'e.g. AI Engineer demand in 2026...',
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
                              onPressed: _isSearching ? null : _runResearch,
                              icon: _isSearching
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Icon(Icons.saved_search_rounded, size: 18),
                              label: Text(
                                'ANALYZE',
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
                            _buildDepthChip('standard', 'Standard', accent),
                            const SizedBox(width: 6),
                            _buildDepthChip('deep', 'Deep Synthesis', accent),
                            const SizedBox(width: 6),
                            _buildDepthChip('exhaustive', 'Exhaustive Audit', accent),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Research Feed / Results
                  Expanded(
                    child: _researchResults.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.hub_outlined, size: 48, color: fgSubtle.withAlpha(100)),
                                const SizedBox(height: 16),
                                Text(
                                  'Deep Research Agent',
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: fgMuted,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Enter any technology, career path, or market topic to run automated multi-source research.',
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 11,
                                    color: fgSubtle,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _researchResults.length,
                            itemBuilder: (context, index) {
                              final item = _researchResults[index];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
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
                                        Icon(Icons.search_rounded, size: 14, color: accent),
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
                                        Text(
                                          item['timestamp'] ?? '',
                                          style: GoogleFonts.jetBrainsMono(fontSize: 10, color: fgSubtle),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      item['summary'] ?? '',
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 11,
                                        color: fgMuted,
                                        height: 1.4,
                                      ),
                                    ),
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

  Widget _buildDepthChip(String value, String label, Color accent) {
    final isSelected = _selectedDepth == value;
    return InkWell(
      onTap: () => setState(() => _selectedDepth = value),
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
