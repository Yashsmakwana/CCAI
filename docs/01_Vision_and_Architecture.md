CareerCraft AI Engineering Design Specification (EDS)
Version 1.0

PART 1
Vision, Product Philosophy & System Architecture
1. Executive Summary

CareerCraft AI is not another chatbot.

It is an AI career operating system.

Instead of simply answering questions, CareerCraft AI builds a long-term understanding of each user, continuously models their capabilities, and generates an evolving, personalized career roadmap.

The AI should gradually become more knowledgeable about the user over weeks and months, enabling increasingly personalized recommendations while minimizing repetitive questioning.

The system is designed around three principles:

Persistent memory
Adaptive planning
Progressive generation

The LLM is used as a reasoning engine—not as the system's memory.

2. Vision

Most career platforms are reactive.

Examples:

"How do I become a Data Scientist?"

↓

Generic answer.

↓

Conversation forgotten.

↓

Start over next session.

CareerCraft instead behaves like:

A mentor who has worked with you for six months.

It remembers:

your strengths
weaknesses
projects
learning speed
interview history
certifications
preferred learning style
schedule
confidence

The roadmap continuously evolves.

3. Product Philosophy

The application follows one principle:

Every interaction should increase personalization.

Nothing the user tells the AI should be wasted.

Every conversation should improve future recommendations.

4. Core Product Pillars
1. Persistent Memory

The AI remembers.

Not through prompts.

Through structured data.

2. Dynamic Roadmaps

Roadmaps are living systems.

They evolve after:

completing tasks
skipping tasks
changing goals
learning faster
learning slower
3. Progressive Disclosure

Never overwhelm users.

Only reveal what they need today.

Future content remains summarized.

4. Gamification

Career growth should feel like an RPG.

Users level up.

Unlock new abilities.

Complete quests.

Gain XP.

Earn achievements.

5. Explainability

Every recommendation should answer

Why?

Why now?

Why this resource?

Why this order?

5. Product Goals

CareerCraft should help users:

✔ discover career paths

✔ identify skill gaps

✔ generate learning plans

✔ manage projects

✔ prepare interviews

✔ track progress

✔ build portfolios

✔ receive AI coaching

Eventually it becomes an AI career companion.

6. Non Goals

The application is NOT:

❌ ChatGPT clone

❌ Resume builder

❌ Learning platform

❌ LMS

❌ Course marketplace

Those may become modules later.

7. Design Principles
Modular

Every feature removable.

Every feature reusable.

Offline First

The app should function even without internet for:

cached roadmap
tasks
profile
notes
Cloud Enhanced

Cloud adds:

sync
AI
authentication
analytics
AI Native

AI is integrated into workflows.

Not bolted on.

Feature Driven

Every feature owns:

UI

Domain

Data

Presentation

Logic

8. High-Level Architecture
                  Flutter App

                       │

               Feature Modules

────────────────────────────────────

Career Path

Resume

Interview

Learning

Projects

Analytics

Settings

────────────────────────────────────

Shared Core Layer

Navigation

Authentication

Theme

Networking

Storage

Memory

Logging

Caching

Configuration

────────────────────────────────────

Repositories

Career Repository

Memory Repository

Task Repository

Roadmap Repository

Analytics Repository

────────────────────────────────────

Data Sources

Isar

Supabase

REST APIs

Gemini API

────────────────────────────────────

Cloud

Supabase

Edge Functions

Storage

Postgres

Authentication

────────────────────────────────────

AI Layer

Gemini

Prompt Engine

Memory Retrieval

Career Planner

Task Generator

Reflection Engine

9. Folder Structure
lib/

core/

config/

constants/

router/

theme/

errors/

network/

storage/

analytics/

logging/

utils/

di/

shared/

widgets/

animations/

extensions/

features/

career_path/

resume/

learning/

interview/

projects/

dashboard/

profile/

settings/


Every feature contains

career_path/

presentation/

domain/

data/

application/

widgets/

services/

models/

repositories/

controllers/

providers/


No feature accesses another feature directly.

10. Tech Stack

Flutter Stable

Riverpod

GoRouter

Freezed

Isar

Supabase

Dio

Flutter Hooks

Google Gemini

Material 3

11. Coding Principles

Follow SOLID.

Dependency Injection.

Clean Architecture.

Repository Pattern.

Immutable Models.

Single Responsibility.

No business logic inside widgets.

No direct API calls inside UI.

No static mutable state.

No singleton abuse.

12. Dependency Rules

Presentation

↓

Application

↓

Domain

↓

Repository Interfaces

↓

Data Sources

Never reverse.

13. Public Feature API

Every feature exposes only

CareerPathFeature.initialize()

CareerPathFeature.open()

CareerPathFeature.resume()

CareerPathFeature.dispose()

CareerPathFeature.generateRoadmap()

CareerPathFeature.completeTask()

CareerPathFeature.expandNode()

Nothing else.

14. Scalability Goals

The system should support:

10 users

↓

100 users

↓

10,000 users

↓

1 million users

without architectural redesign.

15. Future Modules

Career Path

Interview Coach

Resume AI

Learning Engine

Portfolio Builder

Job Matcher

Skill Analyzer

Community

Mentorship

Recruiter Dashboard

Everything should integrate through shared infrastructure.

16. Success Metric

A successful CareerCraft session should end with the user feeling:

"This roadmap feels like it was designed specifically for me."

Not:

"This looks like ChatGPT."

End of Part 1