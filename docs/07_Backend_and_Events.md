CareerCraft AI Engineering Design Specification
PART 7
Event System, Backend Architecture & AI Service Layer
1. Philosophy

Nothing inside CareerCraft should directly trigger everything else.

Instead,

everything should communicate through events.

Example

Instead of

Complete Task

↓

Update XP

↓

Update Skill

↓

Update Roadmap

↓

Update Analytics

↓

Unlock Achievement

↓

Notify User

One function calling six others...

Use

TaskCompleted Event

↓

Subscribers react independently

Loose coupling.

Much easier to maintain.

2. Event Architecture
User Action

↓

Command

↓

Domain Service

↓

Repository

↓

Event Published

↓

Event Bus

↓

Subscribers

↓

Updates

No service knows who is listening.

3. Example

User completes

Python Task

System publishes

TaskCompleted

Subscribers

XP Service

Skill Service

Roadmap Service

Analytics Service

Achievement Service

Reflection Service

Notification Service

Each reacts independently.

4. Event Types
User Events
UserRegistered

LoggedIn

LoggedOut

ProfileUpdated
AI Events
RoadmapGenerated

NodeExpanded

CareerDNAUpdated

ReflectionGenerated

MemoryStored

MemoryUpdated

PromptExecuted
Learning Events
TaskStarted

TaskCompleted

NodeUnlocked

MilestoneCompleted

ProjectSubmitted

CertificateAdded
Analytics Events
StudySessionStarted

StudySessionEnded

DailyXPUpdated

StreakIncreased

ConsistencyChanged
System Events
SyncStarted

SyncCompleted

OfflineMode

OnlineMode

MigrationCompleted

CacheUpdated
5. Command Pattern

Instead of calling repositories directly.

Use commands.

Example

CompleteTaskCommand

↓

CompleteTaskHandler

↓

Repository

↓

TaskCompleted Event

Benefits

Easier testing
Logging
Undo
Retry
Analytics
6. Query Pattern

Commands change data.

Queries read data.

Example

GetRoadmapQuery

↓

RoadmapRepository

↓

Roadmap

No side effects.

7. Backend Architecture
Flutter

↓

REST

↓

Supabase Edge Functions

↓

Application Layer

↓

Domain Layer

↓

Repositories

↓

Postgres

↓

Storage

↓

Analytics

Business rules should not live inside Flutter.

8. Edge Functions

Use Edge Functions for

Roadmap Generation

Memory Processing

Node Expansion

Weekly Reviews

CareerDNA Updates

Embedding Generation

Analytics

Notifications

Keep API keys server-side.

9. AI Service Layer

Instead of

Flutter

↓

Gemini

Use

Flutter

↓

Career AI API

↓

AI Orchestrator

↓

Gemini

This abstraction allows future model changes.

10. AI Orchestrator

Responsibilities

Intent Detection

Prompt Assembly

Memory Retrieval

Tool Selection

Output Validation

Retry Logic

Logging

Cost Tracking

Flutter should never know prompt details.

11. Specialized AI Services

Do not build one giant AI service.

Split responsibilities.

Interview Service

Builds Career DNA.

Planner Service

Creates roadmaps.

Memory Service

Extracts memories.

Reflection Service

Creates weekly reviews.

Task Service

Generates tasks.

Recommendation Service

Suggests resources.

Analytics Service

Generates insights.

12. Internal AI Pipeline
Request

↓

Authentication

↓

Load Career DNA

↓

Retrieve Memories

↓

Choose Prompt

↓

Build Context

↓

Call Gemini

↓

Validate JSON

↓

Save Memory

↓

Return Result

Every AI request follows this.

13. Tool Calling

Eventually Gemini should use tools.

Example

Instead of hallucinating

Your current streak is 14 days.

Call

GetUserAnalytics()

↓

Returns

17 Days

Then answer.

Possible tools

GetCareerDNA

SearchResources

GetRoadmap

UpdateSkill

SaveReflection

SearchProjects

GenerateEmbedding

SearchMemory

GetAnalytics

GetCurrentNode

AI reasons using real data.

14. Background Jobs

Some work should happen asynchronously.

Examples

Generate Embeddings

Weekly Reflection

Roadmap Optimization

Analytics

Cache Cleanup

Memory Compression

Notification Scheduling

Never block the UI.

15. Memory Pipeline

When user sends a message

Conversation

↓

Memory Extractor

↓

Importance Classifier

↓

Embedding Generator

↓

Summary Generator

↓

CareerDNA Updater

↓

Database

↓

Done

Each stage independent.

16. Sync Engine

Offline-first.

Flow

Local Change

↓

Queue

↓

Internet Available

↓

Upload

↓

Conflict Resolution

↓

Success

↓

Delete Queue
17. Conflict Resolution

Suppose

Laptop

Completed Task

Phone

Skipped Task

Conflict.

Resolution

Latest Timestamp

+

Domain Rules

+

User Confirmation if Needed
18. Notification Engine

Notifications should be event-driven.

Examples

Milestone Completed

↓

Achievement Earned

↓

Reminder

↓

Roadmap Updated

↓

Interview Tomorrow

Never spam.

19. Recommendation Engine

Runs periodically.

Inputs

Career DNA

Progress

Projects

Industry Trends

Learning Velocity

Interview Results

Outputs

Today's Recommendation

Weekly Recommendation

Resource Recommendation

Project Recommendation
20. Analytics Engine

Calculates

Skill Growth

XP

Consistency

Velocity

Focus Time

Career Readiness

Interview Readiness

Never calculate inside widgets.

21. Logging

Every important action logged.

Example

Task Completed

Roadmap Generated

AI Failed

Retry

Sync Failed

Prompt Version

Latency

Token Usage

Useful for debugging and optimization.

22. Cost Tracking

Every AI request stores

Model

Prompt Tokens

Output Tokens

Latency

Estimated Cost

Purpose

Over time you'll know which features are expensive.

23. Feature Flags

Support controlled rollout.

Example

Experimental Roadmap

Semantic Search

AI Resume

Voice Assistant

Auto Reflection

Enable per user.

24. Rate Limiting

Prevent abuse.

Examples

Roadmap Generation

2/day

Node Expansion

20/day

Reflection

Unlimited

Interview

5/day

Configurable by subscription tier.

25. Security

Never expose

Gemini Key

Supabase Service Key

Prompt Templates

Admin APIs

Client only receives necessary data.

26. Monitoring

Track

AI Success Rate

Prompt Failure

JSON Failure

Roadmap Quality

Sync Errors

Crash Rate

API Latency

Measure before optimizing.

27. Deployment Strategy

Separate environments.

Development

Testing

Staging

Production

Independent configuration.

28. Scalability

Design every service to be replaceable.

Future possibilities

Gemini

↓

Claude

↓

OpenAI

↓

Local LLM

↓

Hybrid

Flutter code should remain unchanged.

29. Service Interfaces

Every service exposes interfaces.

Example

RoadmapService

generate()

expandNode()

regenerate()

validate()

Implementation hidden.

30. Architecture Principle

Services own behavior. Events coordinate behavior. The UI only reflects behavior.

End of Part 7