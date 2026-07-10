CareerCraft AI Engineering Design Specification
PART 4
Prompt Orchestration Engine & Context Engineering
1. Philosophy

The biggest misconception in LLM applications is:

Better prompts produce better AI.

Not really.

Better context produces better AI.

A prompt should be assembled like a compiler assembles a program.

Not written like an essay.

2. Prompt Orchestration Engine

Instead of

System Prompt

+

Entire Chat

↓

Gemini

CareerCraft should build

System Prompt

+

Current User Goal

+

Career DNA Summary

+

Relevant Memories

+

Roadmap State

+

Unlocked Node

+

Recent Session Summary

+

Current User Message

↓

Gemini

Notice

Every component is modular.

3. Prompt Pipeline
User Message

↓

Intent Detection

↓

Context Planner

↓

Memory Retrieval

↓

Prompt Builder

↓

Gemini

↓

Output Validator

↓

Memory Extraction

↓

Database

Every LLM request follows this.

4. Intent Detection

Before asking Gemini anything

determine

What is the user trying to do?

Possible intents

Interview

Roadmap Generation

Node Expansion

Career Advice

Task Help

Skill Analysis

Reflection

Weekly Review

Roadmap Revision

Learning Recommendation

Project Recommendation

Resume Advice

Interview Simulation

General Conversation

Never use the same prompt for every request.

5. Context Budget

Every request has a token budget.

Example

System Prompt

1000 tokens

Career DNA

500

Relevant Memories

800

Roadmap

600

Conversation

1200

Output Instructions

400

Total

4500

Never exceed budget.

Context should be selected intelligently.

6. Context Builder

The builder asks

What does Gemini actually need?

Suppose

User asks

Should I learn Kubernetes now?

Don't send

Entire profile.

Instead send

Dream Role

Backend Engineer

Skills

Docker

Linux

Networking

Roadmap

Current Stage

DevOps Introduction

Learning Style

Hands-on

Relevant Memories

Enjoys infrastructure.

Current Task

Containerization

Nothing more.

7. Memory Retrieval

The retrieval engine ranks memories.

Ranking factors

Semantic Similarity

Importance

Recency

Confidence

Retrieval Frequency

Career Relevance

Current Goal

Example

User

I want to prepare for interviews.

Retrieve

Previous Interview Score

Weak DSA

Strong Communication

Recent Mock Interview

Target Company

Completed Projects

Not

Favorite Programming Font
8. Dynamic System Prompt

The system prompt is not static.

It evolves.

Base

You are CareerCraft AI.

An adaptive AI career mentor.

Never generate generic advice.

Always personalize using the provided Career DNA.

Never assume missing information.

Ask follow-up questions when confidence is low.

Explain every recommendation.

Think step-by-step before generating advice.

Optimize for long-term career growth instead of short-term satisfaction.

Additional modules are injected depending on intent.

9. Prompt Modules

CareerCraft should maintain reusable prompt blocks.

Examples

Interview Module

Roadmap Module

Reflection Module

Task Generator

Career Coach

Skill Gap Analyzer

Project Generator

Learning Planner

Progress Evaluator

Weekly Review

Monthly Review

Motivation Coach

Instead of rewriting prompts

assemble modules.

10. Structured Output

Never ask Gemini for paragraphs.

Always request JSON.

Example

{
  "career_summary": "...",

  "recommended_nodes": [],

  "skills": [],

  "projects": [],

  "confidence": 0.91,

  "reasoning": [],

  "follow_up_questions": []
}

Flutter renders UI.

Gemini provides data.

11. Output Validator

Never trust AI output.

Validate

Missing fields

Broken JSON

Empty roadmap

Duplicate tasks

Impossible timelines

Hallucinated skills

Invalid URLs

If validation fails

Retry.

12. Career Roadmap Prompt

Prompt responsibilities

Analyze Career DNA

Find Skill Gaps

Generate Milestones

Generate Nodes

Estimate Timeline

Recommend Resources

Generate Tasks

Estimate Difficulty

Generate XP

Generate Unlock Conditions

Return JSON

Never generate UI.

13. Node Expansion Prompt

When user unlocks a node

Gemini receives

Current Node

Career DNA

Previous Node

Completed Tasks

Learning Style

Current Skills

Only then generate

Deep Explanation

Projects

Resources

Practice

Reflection

Success Criteria

Not entire roadmap again.

14. Interview Prompt

Responsibilities

Fill missing Career DNA.

Do not repeat known questions.

Generate one question.

Wait.

Update confidence.

Repeat.

Termination

Career DNA Confidence

>=90%
15. Weekly Review Prompt

Input

Tasks Completed

Study Hours

Learning Velocity

Failures

Skipped Tasks

Notes

Output

Wins

Weaknesses

Recommendations

Next Week Plan

Motivation

Roadmap Adjustments
16. Reflection Prompt

Every week

AI asks

What slowed you down?

What energized you?

Which topic felt easiest?

Which felt frustrating?

What changed about your goals?

Store answers

Update memory.

17. Skill Gap Prompt

Input

Dream Role

Current Skills

Projects

Resume

Interview Results

Output

Critical Gaps

High Priority Skills

Nice-to-Have Skills

Learning Order

Confidence
18. Prompt Versioning

Prompts change.

Never overwrite.

Store

Version

Date

Author

Changes

Reason

Allows

Rollback.

19. Prompt Registry

Think of prompts as plugins.

PromptRegistry

InterviewPrompt

RoadmapPrompt

ReflectionPrompt

TaskPrompt

NodePrompt

SkillGapPrompt

ResumePrompt

MockInterviewPrompt

Each exposes

build()

validate()

version()

requiredContext()
20. Prompt Composer

Prompt assembly

Base Prompt

↓

Intent Prompt

↓

Career DNA

↓

Retrieved Memories

↓

Roadmap

↓

Output Schema

↓

Safety Rules

↓

User Message

Generated dynamically.

21. Safety Layer

Before Gemini

Filter

PII

Prompt Injection

Malicious Instructions

SQL Injection

Jailbreak Attempts

Sensitive Data Leakage

Reject unsafe context.

22. Hallucination Reduction

Never ask

Recommend resources.

Instead

Use internal resources first.

Only recommend verified resources stored in your database.

This keeps recommendations consistent and lets you curate quality.

23. Multi-Step Reasoning

Do not let Gemini jump to the answer.

Internally request reasoning stages such as:

Step 1

Understand goal

↓

Step 2

Analyze Career DNA

↓

Step 3

Detect skill gaps

↓

Step 4

Generate roadmap

↓

Step 5

Validate dependencies

↓

Step 6

Return JSON

The intermediate reasoning should remain internal; only the structured result is used.

24. Prompt Cost Optimization

Expensive

Entire Profile

Entire Chat

Entire Roadmap

Entire Memory

Cheap

Career DNA Summary

Top 15 Memories

Current Node

Session Summary

Current Goal

This alone can reduce token usage by over 80%.

25. Streaming Strategy

Enable streaming responses where appropriate.

Flow

Thinking

↓

Roadmap Skeleton

↓

Node 1

↓

Node 2

↓

Node 3

↓

Complete

The user sees progress rather than waiting for one large response.

26. Confidence-Based AI

Every response includes confidence.

Example

Career Match

0.94

Skill Estimate

0.82

Roadmap Confidence

0.88

Learning Style Confidence

0.91

If confidence is low

Ask more questions.

Do not fabricate certainty.

27. Prompt Testing

Every prompt should have automated tests.

Questions to verify:

Does it return valid JSON?
Does it avoid generic advice?
Does it use Career DNA?
Does it ask follow-up questions when confidence is low?
Does it stay within the token budget?
Does it avoid repeating known facts?

Treat prompts as software artifacts, not static text.

28. Guiding Principle

The prompt should contain only what the model needs to solve the current problem—nothing more, nothing less.

End of Part 4