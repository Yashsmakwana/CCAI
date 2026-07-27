export interface UserProfile {
  id: string;
  email: string;
  batch_year: number;
  degree: string;
  skills: string[];
  push_token?: string;
}

export interface JobRecord {
  id: string;
  source_url: string;
  company_name: string;
  role_title: string;
  eligible_batches: number[];
  eligible_degrees: string[];
  required_skills: string[];
  apply_url: string;
  summary_bullets: string[];
}

export interface MatchResult {
  is_eligible: boolean;
  match_score: number;
  matched_skills: string[];
  missing_skills: string[];
}

export function evaluateCandidateJobMatch(user: UserProfile, job: JobRecord): MatchResult {
  // 1. Hard Criteria check: batch year match
  const batchEligible = job.eligible_batches.includes(user.batch_year);
  
  if (!batchEligible) {
    return {
      is_eligible: false,
      match_score: 0,
      matched_skills: [],
      missing_skills: job.required_skills,
    };
  }

  // Normalize skill arrays for comparison
  const userSkillsLower = user.skills.map((s) => s.trim().toLowerCase());
  
  const matched_skills: string[] = [];
  const missing_skills: string[] = [];

  for (const skill of job.required_skills) {
    const sLower = skill.trim().toLowerCase();
    if (userSkillsLower.some((us) => us.includes(sLower) || sLower.includes(us))) {
      matched_skills.push(skill);
    } else {
      missing_skills.push(skill);
    }
  }

  // 2. Skill match calculation
  const totalRequired = Math.max(job.required_skills.length, 1);
  const rawSkillScore = Math.round((matched_skills.length / totalRequired) * 100);
  
  // Base eligible score is at least 40 if candidate batch matches
  const match_score = Math.max(rawSkillScore, 40);

  return {
    is_eligible: true,
    match_score: Math.min(match_score, 100),
    matched_skills,
    missing_skills,
  };
}
