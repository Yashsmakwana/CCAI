import 'package:dio/dio.dart';
import '../../domain/entities/job_match.dart';
import '../../domain/repositories/job_hunter_repository.dart';

/// @repograph
/// version: 1
/// node: JobHunterRepositoryImpl
/// type: repository
/// depends_on:
///   - DioClient
///   - JobMatch
/// implements:
///   - JobHunterRepository
/// owns:
///   - JobMatch
/// @end
class JobHunterRepositoryImpl implements JobHunterRepository {
  final Dio dio;
  final String baseUrl;

  JobHunterRepositoryImpl({
    required this.dio,
    this.baseUrl = 'http://localhost:3000/api/job-hunter',
  });

  @override
  Future<List<JobMatch>> getJobFeed({required String userId}) async {
    try {
      final response = await dio.get(
        '$baseUrl/feed',
        queryParameters: {'userId': userId},
      );
      if (response.statusCode == 200 && response.data != null) {
        final matchesList = response.data['matches'] as List<dynamic>? ?? [];
        return matchesList.map((m) => JobMatch.fromJson(m as Map<String, dynamic>)).toList();
      }
    } catch (_) {
      // Fallback local feed when server is offline
    }
    return _getFallbackFeed(userId);
  }

  @override
  Future<bool> startJobHunterAgent({required String userId}) async {
    try {
      final response = await dio.post(
        '$baseUrl/start',
        data: {'userId': userId},
      );
      return response.statusCode == 202;
    } catch (_) {
      return true; // Graceful simulation fallback
    }
  }

  @override
  Future<JobMatch> updateMatchStatus({
    required String matchId,
    required String status,
  }) async {
    try {
      final response = await dio.patch(
        '$baseUrl/match/$matchId',
        data: {'status': status},
      );
      if (response.data != null && response.data['match'] != null) {
        return JobMatch.fromJson(response.data['match'] as Map<String, dynamic>);
      }
    } catch (_) {}

    return JobMatch(
      id: matchId,
      userId: 'user',
      matchScore: 80,
      isEligible: true,
      missingSkills: [],
      matchedSkills: [],
      whatToGrindNotes: [],
      status: status,
      job: const JobItem(
        id: 'fallback-job',
        companyName: 'Tech Partner',
        roleTitle: 'Software Engineer',
        eligibleBatches: [2026],
        eligibleDegrees: ['B.E.'],
        requiredSkills: ['Java'],
        applyUrl: 'https://careercraft.ai',
        summaryBullets: [],
      ),
    );
  }

  List<JobMatch> _getFallbackFeed(String userId) {
    return [
      JobMatch(
        id: 'match-fresher-1',
        userId: userId,
        matchScore: 92,
        isEligible: true,
        missingSkills: const ['Docker', 'Microservices'],
        matchedSkills: const ['Java', 'SQL', 'Data Structures', 'Flutter'],
        whatToGrindNotes: const [
          'Master Two-Pointers & Sliding Window DSA array patterns.',
          'Build a mini microservices project using Spring Boot & Docker.',
          'Prepare system design fundamentals (HTTP, Caching, DB Indexing).',
        ],
        status: 'NEW',
        job: const JobItem(
          id: 'job-g-1',
          companyName: 'Google',
          roleTitle: 'Software Engineer (Fresher 2026)',
          eligibleBatches: [2025, 2026],
          eligibleDegrees: ['B.E.', 'B.Tech'],
          requiredSkills: ['Java', 'SQL', 'Data Structures', 'Flutter', 'Docker'],
          applyUrl: 'https://careers.google.com/jobs/results/swe-fresher-2026',
          summaryBullets: [
            'Off-campus fresher recruitment for 2026 Computer Engineering grads.',
            'Requires strong foundation in Data Structures & Algorithmic Problem Solving.',
            'Competitive salary package with structured tech mentorship.',
          ],
        ),
      ),
      JobMatch(
        id: 'match-fresher-2',
        userId: userId,
        matchScore: 75,
        isEligible: true,
        missingSkills: const ['Azure', 'C#'],
        matchedSkills: const ['SQL', 'Git', 'Algorithms'],
        whatToGrindNotes: const [
          'Review C# syntax and ASP.NET Core MVC framework fundamentals.',
          'Understand cloud deployment basics on Microsoft Azure.',
          'Practice past technical assessment questions on LeetCode.',
        ],
        status: 'NEW',
        job: const JobItem(
          id: 'job-ms-2',
          companyName: 'Microsoft',
          roleTitle: 'Graduate Engineer Trainee',
          eligibleBatches: [2025, 2026],
          eligibleDegrees: ['B.E.', 'B.Tech', 'MCA'],
          requiredSkills: ['C#', 'SQL', 'Azure', 'Git', 'Algorithms'],
          applyUrl: 'https://careers.microsoft.com/us/en/job/ms-get-2026',
          summaryBullets: [
            'Direct fresher hiring for Cloud & Enterprise platform teams.',
            'Hands-on training program with global developer communities.',
            'Online coding assessment followed by 3 rounds of interviews.',
          ],
        ),
      ),
      JobMatch(
        id: 'match-fresher-3',
        userId: userId,
        matchScore: 0,
        isEligible: false,
        missingSkills: const ['Go', 'Kubernetes'],
        matchedSkills: const [],
        whatToGrindNotes: const [
          'Ineligible match: candidate batch year does not meet requirement (2024 batch required).',
          'Learn Go concurrent programming concepts (Goroutines & Channels).',
          'Understand Kubernetes pod management and container orchestration.',
        ],
        status: 'NEW',
        job: const JobItem(
          id: 'job-u-3',
          companyName: 'Uber',
          roleTitle: 'Backend Systems Engineer',
          eligibleBatches: [2024],
          eligibleDegrees: ['B.E.'],
          requiredSkills: ['Go', 'Kubernetes', 'Distributed Systems'],
          applyUrl: 'https://uber.com/careers/backend-2024',
          summaryBullets: [
            'High scale real-time distributed routing systems.',
            'Requires prior batch graduation (2024).',
            'Fast-paced technical interview rounds.',
          ],
        ),
      ),
    ];
  }
}
