CareerCraft AI Engineering Design Specification
PART 3
Database Architecture, Data Models & Memory Storage
1. Philosophy

The database is not simply storing information.

It represents the user's evolving professional identity.

Every table exists because it answers one question.

Examples

Table	Question
User Profile	Who is this user?
Career DNA	What defines them professionally?
Skills	What can they currently do?
Tasks	What should they do next?
Roadmap	Where are they going?
Memory	What has the AI learned?
Events	What has happened?
2. Hybrid Storage Architecture
                    Flutter

                      │

          Repository Layer

        ┌────────┴────────┐

        │                 │

     Local             Cloud

      Isar          Supabase

        │                 │

 Offline Cache      Permanent Data

        │                 │

        └────── Sync Engine ──────┘
Local Storage (Isar)

Purpose

Fast

Offline

Zero latency

Store

Cached Profile

Recent Chat

Roadmap Cache

Current Node

Pending Tasks

Offline Changes

Settings

Theme

Temporary Memory

Recent AI Responses
Cloud Storage (Supabase)

Purpose

Permanent

Cross Device

Authentication

Store

Users

Career DNA

Embeddings

Roadmaps

Tasks

Events

Projects

Analytics

Achievements

Certificates

Progress

AI Summaries
3. Entity Relationship Diagram
User

│

├──── Profile

├──── CareerDNA

├──── Skills

├──── Projects

├──── Certificates

├──── Roadmap

├──── Tasks

├──── Memories

├──── Events

├──── Analytics

└──── Preferences
4. User Table
User

id

email

username

created_at

last_login

subscription

language

timezone

country

profile_completion

career_dna_completion

roadmap_version

Never duplicate user information elsewhere.

5. User Profile

Contains static information.

Profile

name

date_of_birth

education

college

degree

graduation_year

experience_years

current_role

linkedin

github

portfolio

resume_url
6. Career DNA Table

The most important table.

CareerDNA

user_id

dream_role

target_salary

target_companies

preferred_industries

preferred_locations

learning_style

learning_speed

motivation_score

confidence_score

risk_tolerance

communication_score

problem_solving_score

leadership_score

adaptability_score

personality_summary

long_term_goal

last_updated

Notice

These are not raw conversations.

These are distilled intelligence.

7. Skills Table

One row per skill.

Skill

id

user_id

skill_name

category

proficiency

confidence

source

last_practiced

desired_level

importance

verified

updated_at

Example

Python

Current 72

Target 95

Importance 100

Confidence 94
8. Projects Table
Project

id

user_id

title

description

technologies

github

status

difficulty

career_relevance

completion

started_at

completed_at
9. Certificate Table
Certificate

id

provider

course

certificate_url

verified

issue_date

expiry

skills_gained
10. Memory Table

Every extracted memory.

Memory

id

user_id

type

title

content

summary

importance

confidence

embedding_id

created_at

expires_at

last_used

retrieval_count

source_message

Memory Type

Preference

Weakness

Strength

Goal

Achievement

Behavior

Constraint

Learning

Reflection

Insight

Career

Project
11. Memory Embeddings

Separate table.

Embedding

id

memory_id

vector

model

dimension

created_at

Allows

Semantic Search

instead of keyword search.

12. Roadmap Table

One roadmap.

Many nodes.

Roadmap

id

user_id

version

generated_by

generation_date

overall_progress

estimated_completion

current_stage

status
13. Roadmap Nodes
RoadmapNode

id

roadmap_id

parent_node

title

summary

difficulty

estimated_hours

unlock_condition

status

position_x

position_y

generated

expanded

created_at

Status

Locked

Unlocked

Active

Completed

Skipped
14. Expanded Node

Separate.

Never store huge descriptions inside roadmap.

ExpandedNode

node_id

full_description

projects

resources

videos

books

articles

practice

reflection

expected_outcome

updated_at

This is token optimization.

15. Tasks Table
Task

id

node_id

title

description

difficulty

xp

estimated_minutes

deadline

priority

status

verification_method

completed_at

Verification

Manual

Quiz

GitHub

Certificate

AI Review

Portfolio
16. AI Conversation Table

Never use this as memory.

Conversation

id

session_id

role

message

timestamp

tokens

important

processed

After processing

↓

Memory Extraction

↓

Summary

↓

Can archive.

17. Session Summary

Instead of 300 messages.

Session Summary

Session

Today's Goal

Key Topics

Skills Learned

Challenges

Mood

Insights

AI Observations

Summary
18. Reflection Table

Generated weekly.

Reflection

Week

Strengths

Weaknesses

Growth

Recommendations

Motivation

Consistency

Confidence

Next Focus
19. Analytics Table
Analytics

Study Time

Daily XP

Weekly XP

Current Streak

Longest Streak

Task Completion

Learning Velocity

Interview Score

Consistency

Skill Growth
20. Achievement Table
Achievement

id

title

description

icon

earned_at

rarity

xp_reward
21. Resources Table

Instead of embedding URLs everywhere.

Resource

id

title

type

provider

url

difficulty

estimated_time

tags

rating

Types

Video

Course

Book

Documentation

Project

Article

GitHub

Practice
22. Sync Queue

Offline-first means writes may occur without internet.

SyncQueue

id

operation

table

payload

status

retry_count

created_at

last_attempt

When online:

SyncQueue

↓

Supabase

↓

Success

↓

Remove
23. Audit Log

Never lose important changes.

Audit

user

action

table

old_value

new_value

timestamp

Useful for

Undo

Debugging

History

24. Repository Layer

Every table has one repository.

UserRepository

CareerDNARepository

RoadmapRepository

MemoryRepository

TaskRepository

SkillRepository

AnalyticsRepository

ProjectRepository

ReflectionRepository

Repositories abstract the storage implementation, allowing Isar, Supabase, or another backend to be swapped without changing business logic.

25. Database Versioning

Your schema will evolve.

Plan for migrations from day one.

Add version numbers.
Write migration scripts.
Never assume all users are on the latest schema.
Keep migrations idempotent where possible.
26. Data Ownership

Define a single source of truth for each entity.

Example:

Career DNA → Supabase
Cached Career DNA → Isar
Session chat → Isar (then synced/archived)
Roadmap nodes → Supabase
Expanded node cache → Isar

Avoid conflicting sources of truth.

27. Data Flow Example
User:
"I completed Andrew Ng's ML course."

↓

Conversation stored

↓

Importance = High

↓

Entity Extraction

↓

Achievement

↓

Skills Updated

Machine Learning +8

↓

Certificate Added

↓

Memory Created

↓

Career DNA Updated

↓

Roadmap Re-evaluated

↓

Analytics Updated

↓

Reflection Flagged

↓

Cloud Sync

One message updates multiple subsystems.

28. Design Rule

The database should answer questions like:

What does the AI know?
How certain is it?
When did it learn it?
Where did it come from?
Is it still relevant?
How has the user changed over time?

If a design cannot answer those questions, it likely belongs in a different structure.

End of Part 3