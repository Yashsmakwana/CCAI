# careercraft-core Skill Dump
Source: D:\Projects\CCAI\.agents\skills\careercraft-core\SKILL.md

Master engineering policy for CareerCraft AI.
Defines architecture, engineering behavior, decision hierarchy, workflow and quality standards.

P0: Repository integrity
P1: Architecture (Presentation -> Application -> Domain -> Repository -> Datasource)
P2: Correctness
P3: Modularity
P4: Readability
P5: Performance
P6: Optimization

Architecture Rules:
- ARCH-001: Presentation -> Application -> Domain -> Repository -> Datasource
- ARCH-002: Business logic in Application Layer Only
- ARCH-003: Repositories expose interfaces, implementations remain hidden
- ARCH-004: Everything injectable
- ARCH-005: Feature First Architecture

State & UI Rules:
- Riverpod Only, Immutable State
- Widgets Render Only, No API/DB calls or business logic
