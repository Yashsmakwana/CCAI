# CareerCraft AI MVP Tasks

## Current Sprint
MVP Sprint (5 Days)

---

## Day 1: Domain & Foundation
- [x] Update tracking docs (ROADMAP, TASKS)
- [x] Define Domain Models: CareerDNA, Roadmap, RoadmapNode
- [x] Define Interfaces: AILayer, StorageLayer
- [x] Scaffold Isar Collections & Run build_runner
- [x] Setup Dependency Injection for Storage

## Day 2: AI & Interview Engine (Including 2.5 Stabilization)
- [x] Implement DioAICoachRepository (OpenRouterProviderClient)
- [x] Develop System Prompts for Interview Engine (Bounded, Information Value optimized)
- [x] Wire UI to AI (Chat interface, history restoration, bounded adaptive questioning)
- [x] Detect "Completion" (Deterministic bounds, Generation Offer UX)

## Day 3: Roadmap Generation & Skeleton UI
- [x] Generate Roadmap Skeleton from CareerDNA
- [x] Parse structured JSON response (strict verification, cyclic prerequisites, stage count)
- [x] Build Gamified Path UI (Locked vs Unlocked, basic layout)

## Day 4: Node Expansion & Progression
- [x] Implement Deep Detail Generation (unlocking nodes)
- [x] Build Node Details UI
- [x] Implement Progression Logic (unlocking next nodes)

## Day 5: Polish & Handoff
- [x] Error handling & Loading states
- [x] Micro-animations
- [x] Final code cleanup

---

## Completed
- [x] Phase 0 - Foundation setup (Riverpod, GoRouter, DI, Env, Network, Material 3)