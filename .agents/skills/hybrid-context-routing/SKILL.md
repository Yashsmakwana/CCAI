---
name: hybrid-context-routing
description: Efficient codebase exploration using CostWise-MCP for both macro architecture and micro AST symbol lookups. RepoGraph has been deprecated.
---

# CostWise-MCP Context Routing

> **These are mandatory rules, not suggestions.** Breaking them means you are bloating context and wasting budget. Every violation is a failure mode.

## Mandatory Session Start
```
session_brief(repo_path="D:/Projects/CCAI", sessions=5)
```
Call this FIRST, before any file reads, code writes, or analysis. No exceptions.

## Decision Table — No Ambiguity

| What you want | Call this | NEVER call this |
|---|---|---|
| Repo structure overview | `get_repository_summary` | `list_dir` |
| Location of class/fn/provider | `find_symbol(name=X)` | `view_file`, `grep_search` |
| Full implementation of a symbol | `read_symbol(name=X)` | `view_file` on the whole file |
| Who calls function X | `find_callers(name=X)` | grep, manual scan |
| What X imports/depends on | `find_references(name=X)` | reading import lists |
| Conceptual/semantic code search | `search_code(query=...)` | `grep_search` for discovery |
| Tool output >500 tokens | `stash_context(content=..., label=...)` | inline paste |
| Pull a slice from a stash | `recall(source=handle, query=...)` | re-running the tool |
| Persist a fact across turns | `remember(key=..., fact=...)` | restating from memory |
| Retrieve a remembered fact | `recall(query=...)` | re-deriving from scratch |
| Line-level edit (confirmed file) | `view_file(StartLine=N, EndLine=M)` | `view_file` without line range |

## Anti-Pattern Blacklist — These Are Bugs

- ❌ `view_file` without prior `find_symbol`/`search_code` confirming the target
- ❌ `list_dir` for any reason — use `get_repository_summary`
- ❌ `grep_search` for discovery — use `search_code`
- ❌ Pasting tool output >500 tokens inline — use `stash_context`
- ❌ Calling any tool to re-discover something already `remember`-ed
- ❌ Skipping `session_brief` at session start
- ❌ Using `size=large` without trying `medium` first

## Stash Protocol (>500 token outputs)
1. `stash_context(content=<output>, label="descriptive-label")` → receive `handle`
2. `remember(key="stash_descriptive-label", fact=handle)`
3. All future references: `recall(source=handle, query="specific question")`
4. Never re-run the expensive call — always query the stash

## remember/recall Protocol
Call `remember` immediately upon discovering:
- Key file paths (`key="roadmap_notifier_path"`)
- Root causes of bugs
- Architectural decisions
- Test results with their meaning
- Any fact you would otherwise state again next turn

Call `recall(query=...)` **before** any exploration step.

## Verification Gate (Required Before Completion)
```bash
flutter analyze   # Exit code 0, "No issues found"
dart analyze      # Exit code 0, "No issues found"
flutter test      # Exit code 0, "All tests passed"
```
Do not report work as done without all verification gates passing.


