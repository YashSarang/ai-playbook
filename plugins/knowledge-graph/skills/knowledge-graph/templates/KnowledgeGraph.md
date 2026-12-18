# <Project> — Knowledge Graph
*Last updated: YYYY-MM-DD | <one line: what this repo is and its current milestone>*

## Session start protocol
1. Read this file. Follow `TokensInstructions.md` (lazy loading, one task per session, compact after idle).
2. Load **one** `graph/*.json` for the task. Check `graph/token-cost-map.json` before reading any large file.
3. Never dump logs, result files or data files; extract only the lines or numbers you need.
4. At session end, update **Active state** below, and any graph file the session changed.

| Task | Load |
|------|------|
| <code area> | `graph/modules.json` |
| Environments, commands, deploy | `graph/build-and-config.json` |
| Decisions, traps, superseded material | `graph/decisions-and-gotchas.json` |
| Is a file worth reading? | `graph/token-cost-map.json` |

## Project identity
- What it is, who it's for, the current goal and deadline.

## Architecture map
```
<top-level folders, one line each; mark superseded ones>
```

## Key decisions (pointers)
- D1: <one line> → `graph/decisions-and-gotchas.json`

## Active state  (update every session)
- Running: …
- Next: …
- Blocked on: …

## Workflow rules
- Where code runs (local vs server), how results come back, branches.
