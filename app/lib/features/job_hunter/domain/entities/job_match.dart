/// @repograph
/// version: 1
/// node: JobItem
/// type: model
/// @end
class JobItem {
  final String id;
  final String companyName;
  final String roleTitle;
  final List<int> eligibleBatches;
  final List<String> eligibleDegrees;
  final List<String> requiredSkills;
  final String applyUrl;
  final List<String> summaryBullets;

  const JobItem({
    required this.id,
    required this.companyName,
    required this.roleTitle,
    required this.eligibleBatches,
    required this.eligibleDegrees,
    required this.requiredSkills,
    required this.applyUrl,
    required this.summaryBullets,
  });

  factory JobItem.fromJson(Map<String, dynamic> json) {
    return JobItem(
      id: json['id'] as String? ?? 'job-unknown',
      companyName: json['company_name'] as String? ?? 'Tech Company',
      roleTitle: json['role_title'] as String? ?? 'Software Engineer',
      eligibleBatches: (json['eligible_batches'] as List<dynamic>?)?.map((e) => e as int).toList() ?? [2025, 2026],
      eligibleDegrees: (json['eligible_degrees'] as List<dynamic>?)?.map((e) => e as String).toList() ?? ['B.E.', 'B.Tech'],
      requiredSkills: (json['required_skills'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      applyUrl: json['apply_url'] as String? ?? 'https://careercraft.ai',
      summaryBullets: (json['summary_bullets'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
    );
  }
}

/// @repograph
/// version: 1
/// node: JobMatch
/// type: entity
/// depends_on:
///   - JobItem
/// owns:
///   - JobItem
/// @end
class JobMatch {
  final String id;
  final String userId;
  final int matchScore;
  final bool isEligible;
  final List<String> missingSkills;
  final List<String> matchedSkills;
  final List<String> whatToGrindNotes;
  final String status;
  final JobItem job;

  const JobMatch({
    required this.id,
    required this.userId,
    required this.matchScore,
    required this.isEligible,
    required this.missingSkills,
    required this.matchedSkills,
    required this.whatToGrindNotes,
    required this.status,
    required this.job,
  });

  factory JobMatch.fromJson(Map<String, dynamic> json) {
    return JobMatch(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      matchScore: (json['match_score'] as num?)?.toInt() ?? 0,
      isEligible: json['is_eligible'] as bool? ?? false,
      missingSkills: (json['missing_skills'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      matchedSkills: (json['matched_skills'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      whatToGrindNotes: (json['what_to_grind_notes'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      status: json['status'] as String? ?? 'NEW',
      job: JobItem.fromJson((json['job'] as Map<String, dynamic>?) ?? {}),
    );
  }

  JobMatch copyWith({String? status}) {
    return JobMatch(
      id: id,
      userId: userId,
      matchScore: matchScore,
      isEligible: isEligible,
      missingSkills: missingSkills,
      matchedSkills: matchedSkills,
      whatToGrindNotes: whatToGrindNotes,
      status: status ?? this.status,
      job: job,
    );
  }
}
