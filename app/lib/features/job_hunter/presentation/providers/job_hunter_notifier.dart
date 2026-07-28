import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../domain/entities/job_match.dart';
import '../../data/repositories/job_hunter_repository.dart';

final jobHunterRepositoryProvider = Provider<JobHunterRepository>((ref) {
  return JobHunterRepository(dio: Dio());
});

/// @repograph
/// version: 1
/// node: JobHunterState
/// type: state
/// depends_on:
///   - JobMatch
/// owns: []
/// @end
class JobHunterState {
  final bool isLoading;
  final bool isAgentRunning;
  final List<JobMatch> matches;
  final String? errorMessage;

  const JobHunterState({
    this.isLoading = false,
    this.isAgentRunning = false,
    this.matches = const [],
    this.errorMessage,
  });

  JobHunterState copyWith({
    bool? isLoading,
    bool? isAgentRunning,
    List<JobMatch>? matches,
    String? errorMessage,
  }) {
    return JobHunterState(
      isLoading: isLoading ?? this.isLoading,
      isAgentRunning: isAgentRunning ?? this.isAgentRunning,
      matches: matches ?? this.matches,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

/// @repograph
/// version: 1
/// node: JobHunterNotifier
/// type: controller
/// depends_on:
///   - JobHunterRepository
///   - JobMatch
/// owns:
///   - JobHunterState
/// @end
class JobHunterNotifier extends StateNotifier<JobHunterState> {
  final JobHunterRepository repository;
  final String userId;

  JobHunterNotifier({
    required this.repository,
    this.userId = 'user-fresher-123',
  }) : super(const JobHunterState()) {
    fetchFeed();
  }

  Future<void> fetchFeed() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final feed = await repository.getJobFeed(userId: userId);
      state = state.copyWith(isLoading: false, matches: feed);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to fetch job feed: $e',
      );
    }
  }

  Future<void> startAgent() async {
    state = state.copyWith(isAgentRunning: true);
    try {
      await repository.startJobHunterAgent(userId: userId);
      // Simulate background processing time
      await Future.delayed(const Duration(seconds: 3));
      final updatedFeed = await repository.getJobFeed(userId: userId);
      state = state.copyWith(isAgentRunning: false, matches: updatedFeed);
    } catch (e) {
      state = state.copyWith(isAgentRunning: false);
    }
  }

  Future<void> markMatchDisliked(String matchId) async {
    state = state.copyWith(
      matches: state.matches.where((m) => m.id != matchId).toList(),
    );
    try {
      await repository.updateMatchStatus(matchId: matchId, status: 'DISLIKED');
    } catch (_) {}
  }

  Future<void> markMatchApplied(String matchId) async {
    state = state.copyWith(
      matches: state.matches.map((m) {
        if (m.id == matchId) {
          return m.copyWith(status: 'APPLIED');
        }
        return m;
      }).toList(),
    );
    try {
      await repository.updateMatchStatus(matchId: matchId, status: 'APPLIED');
    } catch (_) {}
  }
}

final jobHunterNotifierProvider = StateNotifierProvider<JobHunterNotifier, JobHunterState>((ref) {
  final repo = ref.watch(jobHunterRepositoryProvider);
  return JobHunterNotifier(repository: repo);
});
