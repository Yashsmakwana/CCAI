import { Router, Request, Response } from 'express';
import { addJobHunterTask, memoryMatchStore } from '../queues/jobHunterQueue';
import { supabase } from '../services/supabase';

const router = Router();

// R2.1: POST /api/job-hunter/start
router.post('/start', async (req: Request, res: Response) => {
  const userId = req.body.userId || (req.headers['x-user-id'] as string) || 'default-user-uuid';

  try {
    const queueJobId = await addJobHunterTask(userId);

    res.status(202).json({
      status: 'IN_PROGRESS',
      jobId: queueJobId,
      message: 'Job Hunter Agent started in background.',
    });
  } catch (error) {
    res.status(500).json({ error: 'Failed to trigger Job Hunter Agent', details: (error as Error).message });
  }
});

// R2.2: GET /api/job-hunter/feed
router.get('/feed', async (req: Request, res: Response) => {
  const userId = (req.query.userId as string) || (req.headers['x-user-id'] as string) || 'default-user-uuid';

  try {
    // Try fetching from Supabase DB
    const { data: dbMatches, error } = await supabase
      .from('user_job_matches')
      .select('*, job:jobs(*)')
      .eq('user_id', userId)
      .neq('status', 'DISLIKED')
      .order('match_score', { ascending: false });

    if (!error && dbMatches && dbMatches.length > 0) {
      return res.json({ matches: dbMatches });
    }
  } catch (e) {
    // DB fallback
  }

  // Memory fallback if DB is unpopulated
  const memMatches = memoryMatchStore.get(userId) || [];
  const filtered = memMatches.filter((m) => m.status !== 'DISLIKED').sort((a, b) => b.match_score - a.match_score);

  // If empty, generate immediate starter feed for Flutter app preview
  if (filtered.length === 0) {
    const defaultSampleFeed = [
      {
        id: 'match-sample-1',
        user_id: userId,
        match_score: 92,
        is_eligible: true,
        missing_skills: ['Docker'],
        what_to_grind_notes: [
          'Revise Sliding Window & Graph Traversal DSA patterns.',
          'Practice System Design basics (REST, Microservices architecture).',
          'Add a Docker containerized project to your GitHub profile.',
        ],
        status: 'NEW',
        matched_skills: ['Java', 'SQL', 'Data Structures', 'Flutter'],
        job: {
          id: 'job-sample-1',
          company_name: 'Google',
          role_title: 'Software Engineer (Fresher 2026)',
          eligible_batches: [2025, 2026],
          eligible_degrees: ['B.E.', 'B.Tech'],
          required_skills: ['Java', 'SQL', 'Data Structures', 'Flutter', 'Docker'],
          apply_url: 'https://careers.google.com/jobs/results/swe-fresher-2026',
          summary_bullets: [
            'Direct fresher hiring for 2026 batch Computer Engineering graduates.',
            'Competitive Compensation Package with tech mentorship.',
            'Requires strong problem solving & core CS fundamentals.',
          ],
        },
      },
      {
        id: 'match-sample-2',
        user_id: userId,
        match_score: 78,
        is_eligible: true,
        missing_skills: ['Azure', 'C#'],
        what_to_grind_notes: [
          'Brush up C# syntax and ASP.NET Core web framework basics.',
          'Understand cloud deployment basics on Azure App Service.',
          'Prepare for live coding interview rounds on LeetCode Mediums.',
        ],
        status: 'NEW',
        matched_skills: ['SQL', 'Git', 'Algorithms'],
        job: {
          id: 'job-sample-2',
          company_name: 'Microsoft',
          role_title: 'Graduate Engineer Trainee',
          eligible_batches: [2025, 2026],
          eligible_degrees: ['B.E.', 'B.Tech', 'MCA'],
          required_skills: ['C#', 'SQL', 'Azure', 'Git', 'Algorithms'],
          apply_url: 'https://careers.microsoft.com/us/en/job/ms-get-2026',
          summary_bullets: [
            'Join Cloud & AI engineering teams as a fresher.',
            'Work on enterprise cloud infrastructure and developer tools.',
            'Online assessment followed by technical interviews.',
          ],
        },
      },
      {
        id: 'match-sample-3',
        user_id: userId,
        match_score: 0,
        is_eligible: false,
        missing_skills: ['Go', 'Kubernetes'],
        what_to_grind_notes: [
          'Ineligible match due to batch requirement mismatch (requires 2024 batch).',
          'Learn Go syntax and concurrent programming channels.',
          'Understand Kubernetes pod management and container orchestration.',
        ],
        status: 'NEW',
        matched_skills: [],
        job: {
          id: 'job-sample-3',
          company_name: 'Uber',
          role_title: 'Backend Systems Engineer',
          eligible_batches: [2024],
          eligible_degrees: ['B.E.'],
          required_skills: ['Go', 'Kubernetes', 'Distributed Systems'],
          apply_url: 'https://uber.com/careers/backend-2024',
          summary_bullets: [
            'High scale distributed systems engineering.',
            'Requires prior backend experience or 2024 batch eligibility.',
            'Fast-paced technical interview process.',
          ],
        },
      },
    ];

    memoryMatchStore.set(userId, defaultSampleFeed);
    return res.json({ matches: defaultSampleFeed });
  }

  res.json({ matches: filtered });
});

// R2.3: PATCH /api/job-hunter/match/:id
router.patch('/match/:id', async (req: Request, res: Response) => {
  const matchId = req.params.id;
  const { status } = req.body;

  if (!status || !['NEW', 'VIEWED', 'DISLIKED', 'APPLIED'].includes(status)) {
    return res.status(400).json({ error: 'Invalid status parameter' });
  }

  try {
    const { data: updated, error } = await supabase
      .from('user_job_matches')
      .update({ status })
      .eq('id', matchId)
      .select()
      .single();

    if (!error && updated) {
      return res.json({ match: updated });
    }
  } catch (e) {
    // DB fallback
  }

  // Memory fallback
  for (const [uId, matches] of memoryMatchStore.entries()) {
    const match = matches.find((m) => m.id === matchId);
    if (match) {
      match.status = status;
      memoryMatchStore.set(uId, matches);
      return res.json({ match });
    }
  }

  res.json({ match: { id: matchId, status } });
});

export default router;
