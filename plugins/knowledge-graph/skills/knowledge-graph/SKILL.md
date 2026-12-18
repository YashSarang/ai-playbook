---
name: knowledge-graph
description: Use when the user asks to set up, port, update or health-check a KnowledgeGraph/ folder (a curated context cache for agents) in a repository, or to make sessions in a repo cheaper in tokens. Also use at session start in any repo that already has KnowledgeGraph/KnowledgeGraph.md.
---

# Knowledge graph: a context cache for agents

A `KnowledgeGraph/` folder at the repo root holds small curated files that describe the repo: architecture, active state, decisions, traps, and what each file costs to read. Agents read these instead of re-reading source files every session. Build it once and query it cheaply from then on.

It works with any agent (Claude Code, Codex, Gemini, Cursor). It complements code-graph tools such as codebase-memory-mcp: those index code symbols, while this records decisions, state and gotchas that the code does not show.

## If the repo already has `KnowledgeGraph/`

1. Read `KnowledgeGraph/KnowledgeGraph.md` only. Follow `KnowledgeGraph/TokensInstructions.md`.
2. Load **one** `graph/*.json` file that matches the task (use the routing table in `KnowledgeGraph.md`). Check `graph/token-cost-map.json` before reading any large file.
3. At session end, update **Active State** in `KnowledgeGraph.md` and any graph file the session changed (triggers are in `TokensGraphing.md`).

## Set it up in a new repo

1. Copy `templates/` from this skill into `<repo>/KnowledgeGraph/`.
2. Explore the repo once, cheaply: the directory tree, the README, the build files, and `git log --oneline | head -50`. Use a code-graph tool if one is available. Don't read every source file.
3. Fill in `KnowledgeGraph.md`: identity, architecture map, routing table, key decisions and active state. Keep it under 200 lines.
4. Create `graph/*.json` files by domain. Use only the files this repo needs, for example:
   - `modules.json`: each module, its purpose and its key functions
   - `build-and-config.json`: environments, commands, deploy, servers
   - `decisions-and-gotchas.json`: decisions (one line each, with a pointer) and traps found the hard way
   - `token-cost-map.json`: approximate tokens per large file (`wc -c / 4`), marked safe, only-when-needed or never
   - plus domain files where useful (`experiments.json`, `api.json`, `data.json`)

   Each file has the shape `{"description": "<when to load this file>", "lastUpdated": "YYYY-MM-DD", ...}`.
5. Adapt the examples in `TokensInstructions.md` and `TokensGraphing.md` to this repo, and delete anything that doesn't apply.
6. Make the always-loaded instructions file (`CLAUDE.md`, `AGENTS.md`) point to `KnowledgeGraph/KnowledgeGraph.md`, with one line rather than pasted content.
7. If the repo has no human-facing map, add one to the root `README.md`: what each folder is, and what the owner needs to review.
8. Before you finish, check that every path you wrote exists. Validate each JSON file with `python3 -m json.tool`.

## Rules

- **A stale graph is worse than none.** If a path in the graph doesn't exist or the state is old, fix it before doing other work.
- Don't store code, full file contents, or numbers that a results file already holds. Link the file instead.
- **Golden rule:** if you had to explain something to the agent that it didn't already know, add it to the graph.
- Never put secrets, credentials or personal data in the graph.

Created by Yash Sarang and a friend, first for a research repo, then generalised.
