---
name: hybrid-context-routing
description: Efficient codebase exploration using RepoGraph for macro architecture and CostWise-MCP for micro AST symbol lookups.
---

# Hybrid Context Routing (RepoGraph + CostWise-MCP)

When exploring or modifying a codebase:
1. **Macro Architecture (RepoGraph)**: Query `repograph` to obtain top-level node boundaries, relationships, and invariants (~100 tokens).
   ```bash
   dart run tool/repograph/bin/repograph.dart query --dir app --node <NodeName>
   ```
2. **Micro Symbols (CostWise-MCP)**: Use `find_symbol`, `read_symbol`, or `search_code` to retrieve exact Tree-Sitter AST signatures for target files (~250 tokens).
3. **Avoid Raw File Reads**: Avoid reading full raw files unless line-level modifications require contiguous context edits.
