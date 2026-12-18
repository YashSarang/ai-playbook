# Token efficiency rules

> Agent-agnostic: these apply to Claude Code, Codex, Gemini, Cursor and any other assistant. **Follow them in every session in this repository.**

## 1. Keep the base context small
Every tool schema, MCP server and always-loaded file costs tokens before your first prompt.
- **Turn off integrations this repo doesn't need** (design, calendar, mail, social). In Claude Code: `/mcp` › disable.
- Keep always-loaded files (`CLAUDE.md`, `AGENTS.md`, the memory index) as pointers, not content. Aim for 200 lines or fewer in total.
- Link large references; don't paste them.

## 2. Use the knowledge graph (the biggest saving)
At session start, read `KnowledgeGraph/KnowledgeGraph.md` only, then load just the one `graph/*.json` the task needs. **Never read source files speculatively** to "understand the codebase".

## 3. Watch cache expiry (the biggest hidden cost)
Conversation caches expire after inactivity, often in about 5 minutes and on some plans up to an hour. On a miss, the whole context is billed again at full price, which is often 5–15× a normal turn.
- After a long break, **compact** (`/compact`) or **clear** and re-prompt with a pointer.
- Don't leave a big session idle overnight and then continue it.

## 4. One task per session
Every turn re-bills all prior context, so one long session costs far more than several short ones.
- Start a new session at each task boundary: code → analysis → writing, a job submitted, a feature merged.
- Resume by pointer, not by re-explaining: *"Continuing <task>; see KnowledgeGraph.md Active state."*

## 5. Don't read a file twice
A file you've read sits in context until the session ends. Refer back to it; re-read only if it changed.
- Never dump large result files, logs or datasets. Ask for targeted extracts with `grep`, `head`, `tail`, `jq` or a one-line script.

## 6. Cut tool-output noise
- Read only the lines that matter: `tail -n 20 <log>`, `grep -E "error|Traceback|passed" <log>`.
- Run tests quietly (`pytest -q`) and read the summary unless something fails.
- Filter known-noisy warnings.

## 7. The 80/20
1. Read `KnowledgeGraph.md` first, then one graph file per task.
2. Compact after idle periods.
3. One task per session.

```
Cost per turn  ≈  all prior context × price per token
Cache miss     →  ≈ 10× a normal turn
Long session   →  context grows linearly, total cost quadratically
```

This file holds working rules only. Facts about the repo go in `KnowledgeGraph.md` and `graph/*.json`.
