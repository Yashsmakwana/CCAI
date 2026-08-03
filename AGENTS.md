<!-- costwise-session:start (managed by `costwise skill` — do not edit) -->

## costwise-session

This project is connected to the **costwise** MCP server. Its tools keep the session cheap: the dominant cost is the prompt cache re-reading everything each turn, so keep the window small.

**Route large content out of context, don't paste it inline.**
- For large output, call `stash_context` to park it and get a short handle, then `recall(source=<handle>, query=…)` for only what you need.
- Persist facts with `remember`; retrieve with `recall` instead of re-pasting.

**MANDATORY: Use CostWise-MCP before any raw file tools.**
- `view_file` and `list_dir` are **PROHIBITED for discovery**. Use `find_symbol`, `read_symbol`, `search_code`, or `get_repository_summary` instead.
- Only use `view_file` when making a targeted line-level edit **after** a CostWise tool call has already identified the exact file and line range.
- Tool priority: `find_symbol` → `read_symbol` → `search_code` → `get_repository_summary` → *(last resort)* `view_file`.
- Default budget unless insufficient — one `large` call can add ~10k uncached tokens.

**Start with `session_brief`** to catch up on prior context before re-deriving it from scratch. Use `sessions=5` to recall the last 5 sessions' work.

<!-- costwise-session:end -->

## CostWise-MCP: Full Enforcement Policy

> The rules below are **non-negotiable**. Violating them bloats the context window, wastes budget, and re-derives facts already known. There are no exceptions.

### 1. Session Start Protocol (REQUIRED)
Every new session MUST begin with:
```
session_brief(repo_path="D:/Projects/CCAI", sessions=5)
```
Do NOT start reading files, writing code, or answering questions before this call. It costs ~200 tokens and replaces thousands of tokens of re-discovery.

### 2. Tool Selection — Ordered Hierarchy (Follow Strictly)

| Task | Correct Tool | WRONG (Never Use) |
|------|-------------|-------------------|
| Understand repo structure | `get_repository_summary` | `list_dir` |
| Find a class/function/provider | `find_symbol(name=X)` | `grep_search`, `view_file` |
| Read a symbol's implementation | `read_symbol(name=X)` | `view_file` on the whole file |
| Who calls function X? | `find_callers(name=X)` | manual grep, reading callers file |
| What does X depend on? | `find_references(name=X)` | tracing imports manually |
| "Where is the auth logic?" | `search_code(query=...)` | `grep_search` or `list_dir` exploration |
| Park >500 token output | `stash_context(content=...)` | inline in response |
| Retrieve part of a stash | `recall(source=handle, query=...)` | re-running the original tool |
| Remember a discovered fact | `remember(key=..., fact=...)` | repeating it next turn from memory |
| Retrieve a remembered fact | `recall(query=...)` | re-deriving from scratch |

### 3. Anti-Pattern Blacklist (These Are Bugs, Not Style Choices)

- ❌ **Cold `view_file`**: Opening a file without first running `find_symbol` or `search_code` to confirm it's the right file.
- ❌ **`list_dir` exploration**: Browsing directories to understand structure. Use `get_repository_summary`.
- ❌ **Inline large outputs**: Pasting full file contents or long tool results into the response. Use `stash_context`.
- ❌ **Re-reading known state**: Calling any tool to re-discover something already `remember`-ed this session.
- ❌ **`grep_search` for discovery**: Use `search_code` instead; it understands semantics, not just regex.
- ❌ **Skipping `session_brief`**: Starting work without checking prior session context.
- ❌ **Budget creep via `size=large`**: Only use `large` when `medium` genuinely can't answer the question.

### 4. Stash/Recall Protocol
When any tool output exceeds ~500 tokens:
1. Call `stash_context(content=<full output>, label="<descriptive label>")` → get a `handle`.
2. Store the handle via `remember(key="stash_<label>", fact=handle)`.
3. Use `recall(source=handle, query="specific question")` for all subsequent references.
4. Never re-run the expensive tool — query the stash.

### 5. remember/recall Protocol
Use `remember` immediately when you discover:
- File paths to key components (e.g., `remember(key="auth_provider_path", fact="lib/core/ai/...")`)
- Architectural decisions made this session
- Bug root causes identified
- Test results and their meaning
- Any fact you'd otherwise re-derive next turn

Use `recall(query=...)` before ANY exploration step to check if the answer is already known.

### 6. Verification (Before Claiming Work Is Done)
After changes, always run the required verification gates. **You MUST run `dart analyze` whenever running `flutter analyze`**:
```
flutter analyze   # Must exit 0 — no issues found
dart analyze      # Must exit 0 — no issues found (ALWAYS run alongside flutter analyze)
flutter test      # Must exit 0 — all unit and widget tests passed
```
### 7. Execution & Communication Policy (Brutal, Honest & Ambitious)
- **Be Brutally Honest & To The Point**: No fluff, no filler text, no corporate politeness, no performative agreement. State facts, root causes, trade-offs, and technical realities directly.
- **Zero BS / No Superficial Fixes**: Never mask bugs, patch symptoms, swallow exceptions, or lower test bars. Fix root causes or explicitly state why something cannot be done.
- **Goal-Oriented & Ambitious Standard**: Aim for state-of-the-art, production-grade architecture. Proactively propose high-value enhancements (DAG graphs, deep research, adaptive grind modes) instead of bare minimum viable products.
- **Empirical Proof Before Claims**: Never claim a feature is complete, fixed, or working without clean evidence from `flutter analyze`, `dart analyze`, and `flutter test`.



