# CareerCraft AI (CCAI) — Deep Research Viability Audit

This document audits the proposed Deep Research feature for CareerCraft AI (CCAI). It reviews the technical, economic, and product feasibility of integrating real-time market intelligence into the career roadmap generation pipeline.

> [!NOTE]
> **Decision:** Use Single-Query Sequential Retrieval (SQSR) instead of multi-agent loops.

> [!WARNING]
> **Risk:** Hallucinated URLs and community forum SEO spam.

> [!TIP]
> **Cost:** ≈ $0.30–$0.50 / active user / month (or $0.016 per node expansion).

---

## Part 1 — Is Deep Research Justified?

### Rigorous Evaluation
Static LLM models suffer from knowledge cutoff drift. In software engineering and high-tech fields, this cutoff leads to outdated roadmaps recommending deprecated libraries, dead APIs, or old architectural paradigms (e.g., recommending Riverpod `StateNotifierProvider` instead of class-based `@riverpod` code generation, or recommending Next.js Page Router instead of App Router).

However, **90% of this problem is solved by standard, highly targeted search queries**, not open-ended recursive deep research loops. 

> [!IMPORTANT]
> The primary value of web retrieval in a career roadmap application is to verify the **current industry adoption** of stack components and locate **official documentation**, rather than synthesizing novel scientific research.

### Viability Assessment
*   **Will users notice?** Yes. A roadmap that points to actual, active 2026 documentation and uses modern syntax feels premium. A roadmap that recommends using dead 2022 libraries feels cheap and AI-generated.
*   **Can simpler prompting solve this?** Only partially. Prompts can enforce modern styles, but cannot know if a library was deprecated last month or if a new framework version (e.g., React 19 or Flutter 4) has changed best practices.
*   **Verdict on Justification:** **Justified**, but only for real-time validation of tools, syntax, and libraries, not for general career planning theory.

---

## Part 2 — Where Should Research Occur?

We analyze the potential insertion points for the research pipeline:

| Approach | Latency | API Cost | UX Churn | Recommendation |
| :--- | :--- | :--- | :--- | :--- |
| **A. Initial Roadmap Generation** | Extremely High (30s+) | High | Low | **NO** (Blocks initial onboarding) |
| **B. Every Stage Generation** | High (15s+) | Medium | Medium | **NO** (Creates stuttered UX) |
| **C. Every Node Expansion** | **Low (3-5s)** | **Low** | **Zero** | **YES** (Wired directly to lazy-load) |
| **D. Scheduled Background Refresh**| Zero (Async) | Extreme | High | **NO** (Mutates stable roadmaps) |
| **E. On-demand User Refresh** | Medium (5-10s) | Low | Low | **YES** (Puts user in control) |
| **F. Hybrid Architecture** | Medium | Medium | Medium | **NO** (Unnecessary complexity) |

### Optimal Approach
**Option C (Before every node expansion) combined with Option E (On-demand user refresh).**
CCAI roadmaps are generated as skeletons first, and then expanded *incrementally* when a user taps a node. Running a lightweight research query at the moment of node expansion fits the existing asynchronous loading state ("Generating detailed learning plan...") perfectly. This keeps initial onboarding latency under 2 seconds.

---

## Part 3 — Minimum Viable Research Architecture (MVRA)

To avoid the massive operational and developer overhead of multi-agent runtimes like LangGraph or Odysseus, we design the **Single-Query Sequential Retrieval (SQSR)** pipeline augmented with an **Evidence Curation** stage:

```mermaid
graph TD
    User([User opens Node]) --> DNA[Fetch CareerDNA & Node Title]
    DNA --> QGen[Query Generator LLM]
    QGen -- "Search Queries" --> Search[SearchProvider Interface]
    Search --> Curate[Evidence Curation & Deduplication]
    Curate -- "Curated Evidence Packet" --> Expander[Node Expander LLM]
    Expander --> Cache[Save to Isar Cache]
    Cache --> UI[Render Node Details]
```

### Component Responsibilities

1.  **Query Generator (LLM):** Translates the target node title and stack constraints into search-engine-optimized queries.
2.  **SearchProvider (Interface):** An abstraction layer shielding the app from specific search vendors. Initial concrete wrapper is `TavilySearchProvider`, but extensible to `SerperSearchProvider`, `GoogleSearchProvider`, or custom scrape layers.
3.  **Evidence Curation & Deduplication:** Cleans raw text, strips all raw URLs to prevent hallucinations, resolves duplicate snippets, and ranks evidence based on freshness and source domain authority. It compiles a clean **Evidence Packet** for the LLM rather than passing raw API blobs.
4.  **Context-Injected Node Expander (LLM):** The current `expandNodeDetail` prompt, augmented with the curated evidence packet inside a `<MARKET_INTELLIGENCE>` section.
5.  **Local Storage (Isar Cache):** Persists the expanded details under a time-based cache policy.

### User Intent-Based Research Policies

To balance user speed expectations with retrieval depth, the UI will present a selector before generating the path. This maps directly to a `ResearchPolicy` object rather than a hardcoded query budget:

```dart
class ResearchPolicy {
  final String name;
  final String description;
  final int maxQueries;
  final List<String> targetSources;
  final Duration cacheTtl;
  final bool enableReranking;
  final double costLimit;

  const ResearchPolicy({
    required this.name,
    required this.description,
    required this.maxQueries,
    required this.targetSources,
    required this.cacheTtl,
    required this.enableReranking,
    required this.costLimit,
  });
}
```

The user selects their target profile, and the system executes the corresponding policy:

| User-Facing Profile | Technical Intent | Under-the-Hood Policy Parameters | Target Latency |
| :--- | :--- | :--- | :--- |
| **Speed First** | Official documentation + package ecosystem only | `maxQueries: 2`, `cacheTtl: 30 days`, `enableReranking: false` | ~1.2s |
| **Balanced** | Adds implementation examples and community guidance | `maxQueries: 5`, `cacheTtl: 14 days`, `enableReranking: true` | ~1.8s |
| **Maximum Accuracy**| Comprehensive ecosystem scan | `maxQueries: 10`, `cacheTtl: 1 day`, `enableReranking: true` | ~3.0s |

---

## Part 4 — Operational Cost Estimation

### Parameters & Assumptions
*   **Active Users:** 1,000
*   **Roadmaps per User/Month:** 2
*   **Node Expansions per Roadmap:** 15
*   **Total Expansions/Month:** 30,000
*   **Target Model:** Gemini 2.5 Flash / OpenRouter (Input: $0.000075/1k tokens, Output: $0.0003/1k tokens)
*   **Search API:** Tavily ($0.015 per query beyond the 1,000 free tier)

### Cost Breakdown per Node Expansion

*   **Query Generation Call:** ~1,000 input tokens, ~100 output tokens = **$0.0001**
*   **Search API Call:** 1 query to Tavily = **$0.0150**
*   **Node Expansion Call (Injected with 3k tokens of search snippets):** ~5,000 input tokens, ~1,000 output tokens = **$0.0006**
*   **Total cost per node expansion:** **$0.0157**

### Expected Monthly Cost per Active User
*   30 node expansions × $0.0157 = **$0.47 per user / month**

> [!TIP]
> **Largest Cost Driver:** Search API queries ($0.015/query).
> **Mitigation:** Implement aggressive caching in local database (Isar) and deduplicate queries on the backend so that identical node titles across different users share cached research snippets.

---

## Part 5 — Failure Modes and Mitigations

| Failure Mode | Impact | Mitigation |
| :--- | :--- | :--- |
| **Hallucinated Sources** | High (Breaks trust) | Regex-strip all URLs from search outputs. Enforce that resources only output descriptive `searchQuery` strings, not active links. |
| **Contradictory Evidence** | Medium | System instructions mandate the LLM act as the **Principal Career Architect** to make the final determination based on maximum employability. |
| **Stale Research** | Low | Implement a 30-day Time-To-Live (TTL) expiration on cached node details in Isar. |
| **Prompt Injection via Search** | High (Security) | Insulate search snippets inside strict `<evidence>` tags and apply system instruction overrides at the end of the context payload. |
| **SEO Spam / Clickbait** | Medium | Exclude domain list (e.g., Medium, generic blog networks) and force-weight official docs and GitHub repositories. |
| **Excessive Roadmap Churn** | High (UX fatigue) | Keep the roadmap skeleton static; only allow the node deep detail to be modified during refresh. |
| **High Latency** | High (UX lag) | Restrict research to the lazy-load node expansion phase. Keep Tavily search parameters capped at 5 results. |

---

## Part 6 — Is a Multi-Agent Architecture Necessary?

No. Implementing a multi-agent system (like EDR or LangGraph loops) is **an overengineering anti-pattern** for this feature.

```
Multi-Agent Loop:   Planner -> Researcher -> Critic -> Planner (Latency: 20-40s, Cost: $0.50-$2.00)
Sequential RAG:     Query Gen -> Search -> LLM Context (Latency: 3-5s, Cost: $0.015)
```

### Why a Sequential Pipeline Wins:
1.  **Latency:** A multi-agent loop takes 20-40 seconds to resolve. A sequential pipeline completes in 3-5 seconds, which fits in-app loading screens.
2.  **Cost:** EDR/LangGraph agents make dozens of LLM calls per run, spiking costs to $0.50-$2.00 per search. Sequential pipelines require exactly 2 cheap LLM calls and 1 search API call ($0.015).
3.  **Maintainability:** Sequential code is deterministic, easy to log, and matches standard software testing suites (e.g., standard widget and integration tests).

---

## Part 7 — Proposal Critique

### Critical Weaknesses of the Candidate Architecture
1.  **Over-reliance on Scraping Volatile Forums:** The proposal suggests scraping Reddit, LinkedIn, and industry blogs. LinkedIn and Reddit employ heavy anti-scraping walls. Building and maintaining proxy scrapers creates a massive engineering bottleneck.
2.  **Lack of Semantic Caching:** Without a centralized search cache, the system will execute redundant Tavily/Google queries for identical node titles (e.g., "Learn basic Git operations"), wasting hundreds of dollars.
3.  **Onboarding Churn:** Researching during the initial roadmap creation phase introduces a 30-second barrier to entry, severely impacting user conversion.

---

## Part 8 — Final Recommendation

### Verdict: GO WITH CONDITIONS
*   **Confidence:** 95%

### Conditions for Implementation
1.  **No Swarm Agents:** Avoid multi-agent orchestration frameworks (LangGraph, EDR). Build a sequential RAG pipeline.
2.  **Lazy Loading Only:** Execute research tasks only during node expansion, never during roadmap generation.
3.  **Strict URL Safety:** Filter and strip all URLs in the evidence curation layer to prevent LLM hallucinations.
4.  **Abstracted Search Infrastructure:** Implement a decoupled `SearchProvider` interface rather than hardcoding Tavily or Google.
5.  **Evidence Curation Stage:** Integrate an evidence ranking/deduplication stage before feeding context snippets to the LLM.

### Recommended MVP Scope
1.  Define the `SearchProvider` interface and implement `TavilySearchProvider` as the first concrete implementation.
2.  Create `EvidenceCurator` to clean, deduplicate, and rank search snippets, outputting a structured `EvidencePacket`.
3.  In `default_ai_coach_repository.dart`, modify `expandNodeDetail` to accept a `ResearchPolicy` parameter, fetch context via the `SearchProvider` based on policy limits, curate it, and present the `EvidencePacket` to the LLM.

---

## Future Evolution

```mermaid
graph TD
    v1[v1: Single Search SQSR] --> v2[v2: Multi-source & Ranking]
    v2 --> v3[v3: Background Watchers]
    v3 --> v4[v4: Continuous Market Intelligence Layer]
```

### v1 (Current MVP)
*   **Pipeline:** `Roadmap → Node Expansion → Single Search → LLM`
*   **Focus:** Verify and update specific libraries and syntax. Minimize latency (<3s).

### v2 (Multi-source Retrieval & Ranking)
*   **Pipeline:** `Roadmap → Node Expansion → Multi-source Search → Evidence Ranking → LLM`
*   **Focus:** Aggregate multiple search sources (documentation + GitHub issues). Add heuristics to filter out low-relevance results.

### v3 (Background Intelligence)
*   **Pipeline:** `Roadmap → Background Watchers → Cached Intelligence → User Refresh`
*   **Focus:** Pre-fetch market data asynchronously to guarantee instantaneous node expansion. Add explicit on-demand user refresh buttons.

### v4 (Continuous Market Intelligence Layer)
*   **Pipeline:** `Continuous Market Intelligence Layer`
*   **Focus:** Establish a centralized, vector-indexed market database that periodically pulls community trends and official release notes, serving as a unified RAG context for all active users.

