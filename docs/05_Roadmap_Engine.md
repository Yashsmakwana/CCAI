CareerCraft AI Engineering Design Specification
PART 5
Roadmap Generation Engine
1. Philosophy

The roadmap should not answer:

"What should I learn?"

Instead it should answer:

"What is the optimal sequence for THIS user based on their current state?"

No two users should receive identical roadmaps.

2. Roadmap Lifecycle
Career DNA

↓

Skill Gap Analysis

↓

Goal Analysis

↓

Dependency Graph

↓

Milestone Generation

↓

Node Generation

↓

Task Generation

↓

Validation

↓

Roadmap

↓

Continuous Evolution

Notice

The roadmap is generated.

Not retrieved.

3. Roadmap Hierarchy

Instead of

Course

↓

Task

↓

Done

CareerCraft uses

Mission

↓

Stage

↓

Level

↓

Node

↓

Task

↓

Subtask

This makes long-term planning manageable.

4. Example Structure
Mission

Become AI Engineer

↓

Stage

Foundations

↓

Level

Programming

↓

Node

Master Python

↓

Task

Complete Python Crash Course

↓

Subtask

Functions

Loops

OOP

Generators
5. Roadmap Graph

Roadmaps are graphs.

Not lists.

Example

Python

 │

 ├─────────────┐

 │             │

SQL         Git

 │             │

 └─────Docker──┘

        │

Linux

        │

Cloud

        │

ML Deployment

Some nodes unlock multiple paths.

6. Node Model

Every node contains

ID

Title

Summary

Difficulty

Estimated Hours

XP Reward

Required Skills

Dependencies

Unlock Condition

Career Impact

Importance

Confidence

Generated Date

Status
7. Node Types

CareerCraft supports multiple node types.

Learning

Practice

Project

Certification

Interview

Resume

Portfolio

Networking

Soft Skills

Research

Reflection

Each type behaves differently.

8. Skill Dependency Graph

Suppose

Goal

Machine Learning Engineer

Dependencies

Python

↓

Statistics

↓

Linear Algebra

↓

Pandas

↓

Scikit Learn

↓

Machine Learning

↓

Projects

↓

Deployment

CareerCraft automatically builds dependency graphs.

9. Unlock Engine

Nodes never unlock randomly.

Example

Learn Python

↓

Python Project

↓

Git

↓

GitHub Portfolio

↓

Intermediate Python

↓

ML Libraries

The engine evaluates

Completed Tasks

Skill Confidence

Quiz Scores

Project Quality

Reflection

Learning Velocity

before unlocking.

10. Dynamic Difficulty

Suppose

User finishes Python in half expected time.

Roadmap adjusts.

Example

Instead of

Python

↓

Basic Project

↓

Intermediate Project

AI changes to

Python

↓

Large Project

↓

Backend API

↓

ML Pipeline

Difficulty evolves.

11. Adaptive Roadmaps

The roadmap is never frozen.

Triggers

Completed Project

New Certificate

Failed Interview

Career Goal Change

Technology Trend

Learning Speed

Skill Regression

Each trigger can regenerate portions of the roadmap.

12. Partial Regeneration

Never regenerate everything.

Example

Roadmap

50 Nodes

User completes

Node 12

Only regenerate

Nodes 13-18

Everything else remains stable.

13. Progressive Generation

Critical optimization.

Do NOT generate

50 detailed nodes

Instead

Generate

Entire Skeleton

↓

Detailed

Node 1

Node 2

Node 3

↓

Summaries

Node 4-50

When Node 3 finishes

Expand Node 4

This reduces token costs dramatically.

14. Hidden Intelligence

Locked nodes should still contain metadata.

Example

Node 21

Title

Docker Swarm

Summary

Container orchestration.

Estimated Hours

16

XP

600

Locked

No detailed explanation yet.

15. XP Engine

XP reflects effort.

Example

Watch Video

20 XP

Quiz

40 XP

Small Project

120 XP

Medium Project

400 XP

Large Project

1000 XP

Internship

3000 XP

XP is not arbitrary.

It should correlate with estimated learning effort.

16. Difficulty Formula

Difficulty should be computed.

Example

Difficulty

=

Concept Complexity

+

Prerequisites

+

Project Size

+

Estimated Hours

+

Skill Novelty

Return

Easy

Medium

Hard

Expert
17. Milestone System

Milestones provide motivation.

Example

Python Foundations

↓

Backend Basics

↓

API Development

↓

Cloud Deployment

↓

Junior Backend Ready

↓

Interview Ready

Each milestone unlocks achievements.

18. Skill Progress Engine

Each completed task updates skills.

Example

Python

71

↓

74

Confidence also changes.

Example

Python

Confidence

89%

↓

94%

Roadmap adapts accordingly.

19. Node Completion

Completion is not always manual.

Possible verification methods

AI Review

GitHub Repository

Quiz

Certificate

Portfolio

Reflection

Manual Confirmation

Future versions can integrate automated evaluation.

20. Resource Recommendation Engine

Every node recommends resources.

Priority order

CareerCraft Library

↓

Verified Internal Resources

↓

Official Documentation

↓

High Quality Courses

↓

Books

↓

Practice Platforms

↓

Community

Avoid random internet links.

21. Project Generator

Every roadmap stage should include projects.

Example

Python

↓

Calculator

↓

Expense Tracker

↓

REST API

↓

Machine Learning API

↓

AI SaaS

Projects increase in complexity.

22. Reflection Nodes

Roadmaps should occasionally pause.

Example

Reflection

What felt difficult?

↓

Update Career DNA

↓

Continue

Reflection is a first-class node type.

23. Branching Paths

Suppose

User discovers

Loves DevOps

Instead of

Backend

↓

Continue Backend

Roadmap becomes

Backend

├─────────────┐

│             │

DevOps      Backend

│             │

Cloud       Microservices

CareerCraft supports branching.

24. Roadmap Versioning

Every roadmap receives

Version

Created

Reason

Generator Version

Career DNA Version

Allows comparison.

Example

Roadmap V1

↓

Roadmap V2

↓

Compare Changes
25. Timeline Prediction

Each node estimates

Hours

Days

Weeks

Overall roadmap predicts

Current Pace

↓

Estimated Job Ready

↓

9 Months

Updates automatically.

26. AI Explanation Engine

Every recommendation must answer

Why this node?

Why now?

Why before another topic?

What happens if skipped?

Users should understand sequencing.

27. Roadmap Health Score

Measure roadmap quality.

Metrics

Dependency Integrity

Difficulty Balance

Motivation

Skill Coverage

Project Coverage

Interview Readiness

Career Alignment

Used internally for validation.

28. Roadmap Evolution Timeline

Example

January

Generate

↓

February

Projects Added

↓

March

Branch Added

↓

April

Cloud Focus

↓

June

Interview Preparation

Users should be able to view how their roadmap evolved over time.

29. AI Planner Pipeline
Career DNA

↓

Skill Gap Analysis

↓

Dependency Graph Builder

↓

Roadmap Generator

↓

Task Generator

↓

Resource Engine

↓

Validation Engine

↓

Roadmap Storage

↓

Flutter UI

Each stage is independently testable.

30. Design Principle

A roadmap is not a document. It is a living graph that evolves with the user's knowledge, goals, and performance.

End of Part 5