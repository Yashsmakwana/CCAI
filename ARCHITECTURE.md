# CareerCraft AI Architecture

Version 1.0

---

# Overview

CareerCraft AI is an AI-native Career Operating System.

The platform continuously learns about the user and generates personalized career guidance.

The architecture is modular, event-driven, offline-first, and AI-native.

---

# High Level Architecture

```
                        Flutter App

                              │

────────────────────────────────────────────────────────

                    Presentation Layer

────────────────────────────────────────────────────────

                        Application Layer

────────────────────────────────────────────────────────

                          Domain Layer

────────────────────────────────────────────────────────

                     Repository Interfaces

────────────────────────────────────────────────────────

                    Repository Implementations

────────────────────────────────────────────────────────

         Isar             Supabase            AI Gateway

────────────────────────────────────────────────────────

                    OpenRouter / Gemini
```

---

# Core Philosophy

Business Logic

↓

Application Layer

AI Reasoning

↓

AI Layer

Memory

↓

Database

Rendering

↓

Presentation Layer

---

# Platform Components

## Shared Infrastructure

- Authentication
- Configuration
- Logging
- Networking
- Storage
- Event Bus
- Analytics
- Theme
- Dependency Injection

---

## AI Infrastructure

- Prompt Orchestrator
- Memory Engine
- Context Builder
- Model Router
- AI Gateway
- Career DNA Engine

---

## Feature Modules

- Career Path
- Resume
- Interview
- Learning
- Portfolio
- Dashboard
- Analytics

Each feature is independent.

---

# Layer Responsibilities

## Presentation

Flutter UI

Widgets

Animations

Navigation

No business logic.

---

## Application

Use Cases

Controllers

State Management

Commands

Queries

Workflow Coordination

---

## Domain

Entities

Value Objects

Interfaces

Business Rules

No Flutter imports.

---

## Data

Repositories

Datasource

Caching

Synchronization

Serialization

---

## Infrastructure

Supabase

Isar

OpenRouter

Gemini

Analytics

Notifications

Logging

---

# Event System

Everything communicates using events.

Examples

TaskCompleted

RoadmapGenerated

CareerDNAUpdated

NodeUnlocked

SkillUpdated

AchievementUnlocked

No module should directly depend on another module.

---

# AI Pipeline

```
User

↓

Intent Detection

↓

Memory Retrieval

↓

Prompt Composition

↓

Model Router

↓

OpenRouter / Gemini

↓

Output Validation

↓

Memory Extraction

↓

Database
```

---

# Memory Philosophy

LLM

↓

Reasoning

Database

↓

Memory

Never confuse these responsibilities.

---

# Roadmap Engine

Career DNA

↓

Skill Gap Analysis

↓

Dependency Graph

↓

Roadmap Graph

↓

Tasks

↓

Progress

↓

Reflection

↓

Adaptive Updates

---

# Repository Structure

Every feature contains

Presentation

Application

Domain

Data

Widgets

Services

Repositories

Models

No feature accesses another feature directly.

---

# Development Rules

Follow

- Clean Architecture
- SOLID
- Feature First
- Repository Pattern
- Dependency Injection
- Event Driven Design

---

# Long Term Vision

CareerCraft AI becomes a platform.

Future modules reuse

- Career DNA
- Memory
- Analytics
- AI Gateway
- Event Bus
- Authentication

No duplicated intelligence.

---

# Architecture Goal

The architecture should remain understandable,

maintainable,

and scalable

after five years of development.