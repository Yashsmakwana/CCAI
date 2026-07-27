import { Queue, Worker, Job } from 'bullmq';
import Redis from 'ioredis';
import { config } from '../config/env';
import { fetchRssFeeds } from '../services/rssIngestion';
import { extractJobFromRssItem, generateWhatToGrindNotes } from '../services/openrouter';
import { evaluateCandidateJobMatch, UserProfile, JobRecord } from '../services/matchingEngine';
import { dispatchPushNotification } from '../services/notificationService';
import { supabase } from '../services/supabase';

export interface JobHunterJobData {
  userId: string;
}

let redisClient: Redis | null = null;
let jobHunterQueue: Queue | null = null;

try {
  redisClient = new Redis({
    host: config.redisHost,
    port: config.redisPort,
    maxRetriesPerRequest: 2,
    retryStrategy: (times) => (times > 3 ? null : Math.min(times * 200, 1000)),
    lazyConnect: true,
  });

  jobHunterQueue = new Queue('job-hunter-queue', {
    connection: redisClient,
    defaultJobOptions: {
      attempts: 3,
      backoff: {
        type: 'exponential',
        delay: 2000,
      },
    },
  });
} catch (err) {
  console.warn('[BullMQ Queue] Redis client initialization skipped, operating in-memory mode.');
}

// Memory fallback store for matches when database is unmigrated/mock
export const memoryMatchStore: Map<string, any[]> = new Map();

export async function processJobHunterPipeline(userId: string): Promise<{ success: boolean; matchCount: number }> {
  console.log(`[Job Hunter Worker] Pipeline started for userId: ${userId}`);

  // 1. Fetch User Profile
  let user: UserProfile = {
    id: userId,
    email: 'engineering.fresher@careercraft.ai',
    batch_year: 2026,
    degree: 'B.E. Computer Engineering',
    skills: ['Java', 'Data Structures', 'Algorithms', 'Flutter', 'SQL', 'Git'],
    push_token: 'mock_fcm_token_12345',
  };

  try {
    const { data: dbUser } = await supabase.from('users').select('*').eq('id', userId).single();
    if (dbUser) {
      user = dbUser as UserProfile;
    }
  } catch (e) {
    console.log('[Job Hunter Worker] Using default fresher user profile for candidate.');
  }

  // 2. Fetch RSS items
  const rssItems = await fetchRssFeeds();
  console.log(`[Job Hunter Worker] Parsed ${rssItems.length} job postings from RSS feeds.`);

  const matchResults: any[] = [];

  for (const rssItem of rssItems.slice(0, 10)) {
    // 3. Extract via OpenRouter / LLM
    const extractedData = await extractJobFromRssItem(rssItem.title, rssItem.content, rssItem.link);

    // 4. Save/Upsert Job into Database or local object
    let jobRecord: JobRecord = {
      id: `job-${Math.random().toString(36).substring(2, 9)}`,
      source_url: rssItem.link,
      company_name: extractedData.company_name,
      role_title: extractedData.role_title,
      eligible_batches: extractedData.eligible_batches,
      eligible_degrees: extractedData.eligible_degrees,
      required_skills: extractedData.required_skills,
      apply_url: extractedData.apply_url,
      summary_bullets: extractedData.summary_bullets,
    };

    try {
      const { data: insertedJob } = await supabase
        .from('jobs')
        .upsert(
          {
            source_url: jobRecord.source_url,
            company_name: jobRecord.company_name,
            role_title: jobRecord.role_title,
            eligible_batches: jobRecord.eligible_batches,
            eligible_degrees: jobRecord.eligible_degrees,
            required_skills: jobRecord.required_skills,
            apply_url: jobRecord.apply_url,
            summary_bullets: jobRecord.summary_bullets,
          },
          { onConflict: 'source_url' }
        )
        .select()
        .single();

      if (insertedJob) {
        jobRecord.id = insertedJob.id;
      }
    } catch (dbErr) {
      // Fallback
    }

    // 5. Match candidate eligibility & skill gaps
    const evaluation = evaluateCandidateJobMatch(user, jobRecord);

    // 6. Generate "What to Grind" LLM prep notes
    const grindNotes = await generateWhatToGrindNotes(
      jobRecord.role_title,
      jobRecord.company_name,
      evaluation.matched_skills,
      evaluation.missing_skills
    );

    const matchPayload = {
      id: `match-${Math.random().toString(36).substring(2, 9)}`,
      user_id: user.id,
      job_id: jobRecord.id,
      match_score: evaluation.match_score,
      is_eligible: evaluation.is_eligible,
      missing_skills: evaluation.missing_skills,
      what_to_grind_notes: grindNotes,
      status: 'NEW',
      created_at: new Date().toISOString(),
      job: jobRecord,
      matched_skills: evaluation.matched_skills,
    };

    // Save match to DB
    try {
      await supabase.from('user_job_matches').upsert(
        {
          user_id: user.id,
          job_id: jobRecord.id,
          match_score: matchPayload.match_score,
          is_eligible: matchPayload.is_eligible,
          missing_skills: matchPayload.missing_skills,
          what_to_grind_notes: matchPayload.what_to_grind_notes,
          status: 'NEW',
        },
        { onConflict: 'user_id,job_id' }
      );
    } catch (e) {
      // DB fallback
    }

    matchResults.push(matchPayload);
  }

  // Store in memory cache
  const existingMemory = memoryMatchStore.get(userId) || [];
  memoryMatchStore.set(userId, [...matchResults, ...existingMemory]);

  // 7. Dispatch push notification
  await dispatchPushNotification(
    user.push_token,
    '🎯 Job Hunter Agent Finished!',
    `Found ${matchResults.filter((m) => m.is_eligible).length} eligible job matches for your profile!`
  );

  console.log(`[Job Hunter Worker] Pipeline complete. Generated ${matchResults.length} matches.`);
  return { success: true, matchCount: matchResults.length };
}

// Start BullMQ worker if Redis is connected
if (redisClient) {
  try {
    const worker = new Worker(
      'job-hunter-queue',
      async (job: Job<JobHunterJobData>) => {
        await processJobHunterPipeline(job.data.userId);
      },
      {
        connection: redisClient,
        concurrency: 2,
      }
    );

    worker.on('failed', (job, err) => {
      console.error(`[BullMQ Worker] Job ${job?.id} failed:`, err);
    });
  } catch (e) {
    console.warn('[BullMQ Worker] Redis worker initialization skipped.');
  }
}

export async function addJobHunterTask(userId: string): Promise<string> {
  if (jobHunterQueue) {
    try {
      const job = await jobHunterQueue.add(
        'process-job-hunt',
        { userId },
        {
          attempts: 3,
          backoff: { type: 'exponential', delay: 2000 },
        }
      );
      return job.id || `job-${Date.now()}`;
    } catch (e) {
      console.warn('[BullMQ Queue] Could not queue job to Redis, executing asynchronously in memory.');
    }
  }

  // Asynchronous trigger in background
  setImmediate(() => {
    processJobHunterPipeline(userId).catch(console.error);
  });

  return `async-${Date.now()}`;
}
