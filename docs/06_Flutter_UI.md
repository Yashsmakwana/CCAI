CareerCraft AI Engineering Design Specification
PART 6
Flutter Architecture & UI/UX System
1. Design Philosophy

CareerCraft is not a messaging app.

It is not a dashboard.

It is not a learning platform.

It is a Career Operating System.

Every screen should answer one question:

"What is the next best action for this user?"

The interface should minimize cognitive load and maximize clarity.

2. UX Principles
Progressive Disclosure

Never show everything at once.

Reveal information only when it becomes relevant.

Context Over Navigation

The user shouldn't dig through menus.

The application should surface the most relevant information automatically.

AI as an Assistant

The AI should never dominate the interface.

Instead

Chat

↓

Assistant

↓

Mentor

↓

Background Intelligence

The AI becomes less visible as personalization improves.

3. Main Navigation

Bottom Navigation

Home

Career

Projects

Insights

Profile

Floating AI Assistant

Always Available

Never force users into chat.

4. Application Flow
Launch

↓

Authentication

↓

Onboarding

↓

Career Interview

↓

Career DNA Complete

↓

Roadmap Generation

↓

Career Dashboard

↓

Daily Usage
5. Onboarding Flow

Instead of

100 Form Fields

Use conversational onboarding.

Example

Welcome

↓

Dream Career

↓

Experience

↓

Projects

↓

Goals

↓

Learning Style

↓

Availability

↓

Generate Roadmap

Feels natural.

6. Chat Interface

Chat is temporary.

────────────────────────

Hello!

Let's build your roadmap.

────────────────────────

Question

↓

Answer

↓

Question

↓

Answer

↓

Generate

After generation

Chat disappears.

7. Floating AI Assistant

Instead of keeping chat open forever

Transform it.

Animation

Chat Window

↓

Collapse

↓

Floating Orb

↓

Sidebar Assistant

The assistant becomes

Ask

Explain

Expand

Recommend

Reflect

Not the main interface.

8. Home Screen

Should answer

What should I do today?

Widgets

Today's Mission

Current Node

Progress

Upcoming Milestone

Daily XP

AI Insight

Continue Learning

Nothing unnecessary.

9. Career Dashboard

Primary screen.

Contains

Roadmap Graph

Current Stage

Current Level

Unlocked Nodes

Progress

Estimated Completion

AI Recommendation

Everything revolves around the roadmap.

10. Roadmap Visualization

Don't use a checklist.

Instead

Mission

 │

Stage

 │

Level

 │

Node

 │

Branch

 │

Milestone

Zoomable.

Scrollable.

Animated.

11. Node States

Every node has visual states.

Locked

Unlocked

Active

Completed

Skipped

Recommended

Each state uses distinct visual language.

12. Node Interaction

Tap

↓

Expand

↓

View Summary

↓

Resources

↓

Tasks

↓

Reflection

↓

Complete

Smooth transitions.

13. Expanded Node

Instead of navigating away

Expand inline.

Display

Overview

Why

Tasks

Resources

Projects

Reflection

Progress

XP

Feels connected.

14. Roadmap Graph

Should support

Zoom

Pan

Mini Map

Search

Filter

Focus Mode

Collapse Branches

Large roadmaps remain usable.

15. Current Focus Mode

Only highlight

Current Node

Dependencies

Next Nodes

Everything else fades.

Reduces overwhelm.

16. Daily Dashboard

Daily experience

Today's Goal

↓

Estimated Time

↓

Continue

↓

XP

↓

Reflection

Not

Entire Career Roadmap
17. Progress Indicators

Instead of one progress bar

Multiple dimensions

Career Readiness

Skill Growth

Projects

Interview Readiness

Portfolio

Confidence

Each independently tracked.

18. Skill Graph

Radar chart.

Displays

Python

SQL

Cloud

ML

System Design

Communication

Leadership

Updates dynamically.

19. XP System

Display

Current XP

↓

Level

↓

XP Needed

↓

Next Achievement

Should feel rewarding.

20. Achievement Screen

Categories

Learning

Projects

Consistency

Interview

Community

Career

Achievements should encourage useful behavior rather than arbitrary grinding.

21. AI Insight Cards

Instead of random notifications

Surface insights.

Example

Your Python confidence increased 9%.

Your interview readiness improved.

You learn faster through projects.

Your roadmap has adapted.

Small.

Actionable.

Personalized.

22. Reflection Screen

Weekly.

Questions

What went well?

What slowed you?

What surprised you?

What changed?

What is next?

Minimal UI.

23. Search

Search everything.

Nodes

Projects

Skills

Resources

Tasks

Certificates

Reflections

Semantic search later.

24. Resource Screen

Each node

↓

Resources

Grouped

Documentation

Videos

Projects

Books

Practice

Community

Never overwhelm.

25. Animations

Animations communicate state.

Never decorative.

Examples

Node Unlock

XP Gain

Roadmap Expansion

AI Thinking

Reflection Complete

Achievement Earned

Duration

150–350ms

Smooth.

26. Theme

Material 3.

Dark Mode First.

Accent colors driven by progress.

Examples

Learning

Blue

Projects

Purple

Achievements

Gold

Reflection

Green

Consistent semantics.

27. Responsive Layout

Desktop

Tablet

Mobile

All first-class citizens.

Desktop

Roadmap

+

Sidebar AI

+

Details Panel

Mobile

Roadmap

↓

Bottom Sheet

↓

Assistant
28. Widget Architecture

Widgets should be dumb.

Business logic belongs elsewhere.

Example

RoadmapNodeCard

NodeStatusBadge

XPIndicator

MilestoneWidget

CareerDNAWidget

TaskCard

ReflectionCard

FloatingAssistant

RoadmapGraph

SkillRadarChart

Reusable.

29. State Management

Riverpod.

Separate providers.

Example

careerDNAProvider

roadmapProvider

taskProvider

memoryProvider

reflectionProvider

analyticsProvider

settingsProvider

Avoid giant global providers.

30. Design Language

The application should feel

Calm

Professional

Modern

Premium

Minimal

Purposeful

Intelligent

Avoid

Gaming UI

Crypto Dashboard

Admin Panel

Chat App
31. Accessibility

Support

Dynamic text sizing.
Screen readers.
High-contrast mode.
Keyboard navigation (desktop/web).
Color-independent status indicators.
Reduced-motion mode.

Accessibility is part of the design, not an afterthought.

32. Empty States

Every empty screen should guide action.

Example:

"No projects yet."

Instead of leaving it blank:

"Build your first portfolio project to unlock personalized feedback."

33. Error States

Errors should be actionable.

Example:

Instead of:

"Something went wrong."

Show:

"Roadmap generation couldn't complete because your connection was interrupted. Your interview progress has been saved. Retry when you're back online."

34. Design Principle

The interface should make the user feel they are progressing through a career, not navigating an application.

End of Part 6