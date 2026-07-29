import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:careercraft/features/chat_history/presentation/widgets/chat_sidebar.dart';
import 'package:careercraft/features/chat_history/presentation/providers/chat_session_notifier.dart';
import '../providers/job_hunter_notifier.dart';
import 'job_swiper_screen.dart';

/// @repograph
/// version: 1
/// node: JobHunterHubScreen
/// type: widget
/// depends_on:
///   - JobHunterNotifier
///   - JobSwiperScreen
///   - ChatSidebar
///   - ChatSessionNotifier
/// owns:
///   - JobHunterNotifier
///   - JobSwiperScreen
/// @end
class JobHunterHubScreen extends ConsumerWidget {
  const JobHunterHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(jobHunterNotifierProvider);
    final notifier = ref.read(jobHunterNotifierProvider.notifier);
    final theme = Theme.of(context);

    final eligibleCount = state.matches.where((m) => m.isEligible && m.status != 'DISLIKED').length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.home_outlined, size: 20),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Job Hunting Agent Hub'),
        actions: [
          IconButton(
            icon: const Icon(Icons.style),
            tooltip: 'Open Swiper Feed',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const JobSwiperScreen()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Main Body Content
            Positioned.fill(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Summary Card
                    Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 28,
                                  backgroundColor: theme.primaryColor.withValues(alpha: 0.1),
                                  child: Icon(Icons.person, color: theme.primaryColor, size: 32),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Job Hunting Agent',
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'B.E. Computer Engineering',
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.blue.shade300),
                                  ),
                                  child: Text(
                                    '2026 BATCH',
                                    style: TextStyle(
                                      color: Colors.blue.shade900,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            Text(
                              'Candidate Tech Skills',
                              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: ['Java', 'Data Structures', 'Algorithms', 'Flutter', 'SQL', 'Git']
                                  .map((skill) => Chip(
                                        label: Text(skill, style: const TextStyle(fontSize: 12)),
                                        backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                        visualDensity: VisualDensity.compact,
                                      ))
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Agent Launcher Card
                    Card(
                      elevation: 4,
                      color: theme.colorScheme.primaryContainer,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.radar, size: 32, color: Colors.blueAccent),
                                const SizedBox(width: 12),
                                Text(
                                  'Autonomous RSS Hunter',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.onPrimaryContainer,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Parses offcampusjobs4u, dailyoffcampus, and freshershunt RSS feeds in real-time. Calls OpenRouter LLM to extract requirements, compute batch eligibility, and generate "What to Grind" checklists.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.9),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Agent CTA & Status
                            state.isAgentRunning
                                ? Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.9),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: const Row(
                                      children: [
                                        SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(strokeWidth: 3),
                                        ),
                                        SizedBox(width: 16),
                                        Expanded(
                                          child: Text(
                                            'Agent pipeline active... Fetching RSS & evaluating eligibility.',
                                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : SizedBox(
                                    width: double.infinity,
                                    height: 52,
                                    child: ElevatedButton.icon(
                                      onPressed: () => notifier.startAgent(),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: theme.primaryColor,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                      ),
                                      icon: const Icon(Icons.bolt),
                                      label: const Text(
                                        'Start Job Hunting Agent',
                                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Navigation to Feed Card
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        leading: CircleAvatar(
                          backgroundColor: Colors.green.shade100,
                          child: Icon(Icons.style, color: Colors.green.shade800),
                        ),
                        title: const Text(
                          'Job Match Feed',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          state.isLoading ? 'Loading matches...' : '$eligibleCount eligible match(es) available',
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (context) => const JobSwiperScreen()),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Slim Chat Sidebar overlay
            ChatSidebar(
              feature: 'job_hunter',
              onSessionSelected: (sessionId) {
                ref.read(chatSessionNotifierProvider.notifier).setActiveSession(sessionId);
              },
              onNewSession: () async {
                await ref.read(chatSessionNotifierProvider.notifier).createNewSession(
                      feature: 'job_hunter',
                      title: 'Job Hunting ${DateTime.now().day}/${DateTime.now().month}',
                      iconName: 'radar',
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
}
