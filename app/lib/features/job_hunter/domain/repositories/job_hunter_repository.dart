import '../entities/job_match.dart';

/// @repograph
/// version: 1
/// node: JobHunterRepository
/// type: interface
/// depends_on:
///   - JobMatch
/// @end
abstract class JobHunterRepository {
  Future<List<JobMatch>> getJobFeed({required String userId});
  Future<bool> startJobHunterAgent({required String userId});
  Future<JobMatch> updateMatchStatus({required String matchId, required String status});
}
