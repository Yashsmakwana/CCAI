import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/job_hunter_notifier.dart';
import '../widgets/eligibility_grind_modal.dart';

/// @repograph
/// version: 1
/// node: JobSwiperScreen
/// type: widget
/// depends_on:
///   - JobHunterNotifier
///   - JobMatch
///   - EligibilityGrindModal
/// owns:
///   - EligibilityGrindModal
/// @end
class JobSwiperScreen extends ConsumerStatefulWidget {
  const JobSwiperScreen({super.key});

  @override
  ConsumerState<JobSwiperScreen> createState() => _JobSwiperScreenState();
}

class _JobSwiperScreenState extends ConsumerState<JobSwiperScreen> {
  int _currentIndex = 0;

  Color _getScoreColor(int score, bool isEligible) {
    if (!isEligible) return Colors.red;
    if (score >= 70) return Colors.green;
    if (score >= 40) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(jobHunterNotifierProvider);
    final notifier = ref.read(jobHunterNotifierProvider.notifier);
    final theme = Theme.of(context);

    final activeMatches = state.matches.where((m) => m.status != 'DISLIKED').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Job Hunter Deck'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => notifier.fetchFeed(),
          ),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : activeMatches.isEmpty || _currentIndex >= activeMatches.length
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle_outline, size: 64, color: Colors.green),
                      const SizedBox(height: 16),
                      Text(
                        'All caught up!',
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Trigger Job Hunter Agent to discover new listings.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            _currentIndex = 0;
                          });
                          notifier.startAgent();
                        },
                        icon: const Icon(Icons.radar),
                        label: const Text('Run Agent Now'),
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Card Deck Container
                      Expanded(
                        child: PageView.builder(
                          itemCount: activeMatches.length,
                          controller: PageController(viewportFraction: 0.95),
                          onPageChanged: (index) {
                            setState(() {
                              _currentIndex = index;
                            });
                          },
                          itemBuilder: (context, index) {
                            final match = activeMatches[index];
                            final job = match.job;
                            final scoreColor = _getScoreColor(match.matchScore, match.isEligible);

                            return Dismissible(
                              key: Key(match.id),
                              direction: DismissDirection.horizontal,
                              onDismissed: (direction) {
                                if (direction == DismissDirection.startToEnd) {
                                  // Swipe Right: Dislike
                                  notifier.markMatchDisliked(match.id);
                                } else {
                                  // Swipe Left: Show Modal
                                  EligibilityGrindModal.show(
                                    context,
                                    match,
                                    onApplyPressed: () => notifier.markMatchApplied(match.id),
                                  );
                                }
                              },
                              child: Card(
                                elevation: 4,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(20.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Top Header Badges
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Chip(
                                            avatar: const Icon(Icons.business, size: 16),
                                            label: Text(job.companyName),
                                            backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                            decoration: BoxDecoration(
                                              color: scoreColor.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(20),
                                              border: Border.all(color: scoreColor),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(Icons.star, color: scoreColor, size: 16),
                                                const SizedBox(width: 4),
                                                Text(
                                                  match.isEligible ? '${match.matchScore}% MATCH' : 'INELIGIBLE',
                                                  style: TextStyle(
                                                    color: scoreColor,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),

                                      // Role Title
                                      Text(
                                        job.roleTitle,
                                        style: theme.textTheme.titleLarge?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 8),

                                      // Batches tag
                                      Row(
                                        children: [
                                          const Icon(Icons.school_outlined, size: 16, color: Colors.grey),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Batches: ${job.eligibleBatches.join(', ')}',
                                            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700),
                                          ),
                                        ],
                                      ),
                                      const Divider(height: 24),

                                      // Summary Bullets
                                      Text(
                                        'Quick Summary',
                                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 8),
                                      ...job.summaryBullets.take(3).map(
                                            (b) => Padding(
                                              padding: const EdgeInsets.only(bottom: 6.0),
                                              child: Row(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                                                  Expanded(
                                                    child: Text(
                                                      b,
                                                      style: theme.textTheme.bodyMedium,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                      const Spacer(),

                                      // Required Skills
                                      Text(
                                        'Required Tech Stack',
                                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: job.requiredSkills
                                            .map(
                                              (s) => Chip(
                                                label: Text(s, style: const TextStyle(fontSize: 12)),
                                                visualDensity: VisualDensity.compact,
                                              ),
                                            )
                                            .toList(),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Gesture Action Bar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          FloatingActionButton.extended(
                            heroTag: 'fab-dislike',
                            onPressed: () {
                              if (_currentIndex < activeMatches.length) {
                                notifier.markMatchDisliked(activeMatches[_currentIndex].id);
                              }
                            },
                            backgroundColor: Colors.red.shade100,
                            foregroundColor: Colors.red.shade800,
                            icon: const Icon(Icons.close),
                            label: const Text('Dislike (Swipe R)'),
                          ),
                          FloatingActionButton.extended(
                            heroTag: 'fab-grind',
                            onPressed: () {
                              if (_currentIndex < activeMatches.length) {
                                EligibilityGrindModal.show(
                                  context,
                                  activeMatches[_currentIndex],
                                  onApplyPressed: () => notifier.markMatchApplied(activeMatches[_currentIndex].id),
                                );
                              }
                            },
                            backgroundColor: theme.primaryColor,
                            foregroundColor: Colors.white,
                            icon: const Icon(Icons.psychology),
                            label: const Text('What to Grind'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
    );
  }
}
