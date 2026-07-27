-- Migration: Job Hunter Schema
-- Description: Tables for users, jobs, and user_job_matches

-- 1. Users Table
CREATE TABLE IF NOT EXISTS public.users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email TEXT NOT NULL UNIQUE,
  batch_year INT NOT NULL,
  degree TEXT NOT NULL,
  skills TEXT[] NOT NULL DEFAULT '{}',
  push_token TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Jobs Table
CREATE TABLE IF NOT EXISTS public.jobs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  source_url TEXT NOT NULL UNIQUE,
  company_name TEXT NOT NULL,
  role_title TEXT NOT NULL,
  eligible_batches INT[] NOT NULL DEFAULT '{}',
  eligible_degrees TEXT[] NOT NULL DEFAULT '{}',
  required_skills TEXT[] NOT NULL DEFAULT '{}',
  apply_url TEXT NOT NULL,
  summary_bullets TEXT[] NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. User Job Matches Table
CREATE TABLE IF NOT EXISTS public.user_job_matches (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  job_id UUID NOT NULL REFERENCES public.jobs(id) ON DELETE CASCADE,
  match_score INT NOT NULL DEFAULT 0,
  is_eligible BOOLEAN NOT NULL DEFAULT false,
  missing_skills TEXT[] NOT NULL DEFAULT '{}',
  what_to_grind_notes TEXT[] NOT NULL DEFAULT '{}',
  status TEXT NOT NULL DEFAULT 'NEW' CHECK (status IN ('NEW', 'VIEWED', 'DISLIKED', 'APPLIED')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_user_job UNIQUE (user_id, job_id)
);

-- Indexes for fast querying
CREATE INDEX IF NOT EXISTS idx_user_job_matches_user_status ON public.user_job_matches(user_id, status);
CREATE INDEX IF NOT EXISTS idx_user_job_matches_score ON public.user_job_matches(match_score DESC);
CREATE INDEX IF NOT EXISTS idx_jobs_source_url ON public.jobs(source_url);
